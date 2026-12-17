//! The document's static pose (`r3d_core::AvatarPose`, joint angles) as a
//! pose of the skeleton (spec 63).
//!
//! Rotations are written in the rest pose's axes (X to the body's left, Y
//! up, Z forward) and carried by the parent bones. A leg bone hangs down,
//! so swinging it forward turns it about -X; a bone that stands up (the
//! trunk, the neck) turns about +X to bend forward. The hip turns about
//! the thigh's own axis first, then flexes, then abducts (the usual order
//! of clinical joint angles).

use glam::Vec3;
use r3d_core::{AvatarPose, PoseAngle};

use crate::motion::{Builder, SIDES};
use crate::skeleton::{Pose, Skeleton};

/// The bones that share the trunk's bending, twisting and leaning.
const SPINE: [&str; 5] = ["spine1", "spine2", "spine3", "chest", "upper_chest"];

/// The skeleton's pose for the joint angles `angles` (bones a skeleton
/// does not have are left at rest).
pub fn pose_of(skeleton: &Skeleton, angles: &AvatarPose) -> Pose {
    let mut b = Builder {
        skeleton,
        pose: Pose::rest(skeleton.bones.len()),
    };
    let deg = |a: PoseAngle| angles.get(a).to_degrees() as f32;
    for (side, sign) in SIDES {
        let l = side == "l";
        let pick = |left: PoseAngle, right: PoseAngle| deg(if l { left } else { right });
        let thigh = format!("thigh_{side}");
        b.turn(
            &thigh,
            Vec3::Y,
            sign * pick(PoseAngle::HipRotateL, PoseAngle::HipRotateR),
        );
        b.turn(
            &thigh,
            Vec3::X,
            -pick(PoseAngle::HipFlexL, PoseAngle::HipFlexR),
        );
        b.turn(
            &thigh,
            Vec3::Z,
            sign * pick(PoseAngle::HipAbductL, PoseAngle::HipAbductR),
        );
        b.turn(
            &format!("shin_{side}"),
            Vec3::X,
            pick(PoseAngle::KneeFlexL, PoseAngle::KneeFlexR),
        );
        b.turn(
            &format!("foot_{side}"),
            Vec3::X,
            -pick(PoseAngle::AnkleFlexL, PoseAngle::AnkleFlexR),
        );
        let arm = format!("upper_arm_{side}");
        b.turn(
            &arm,
            Vec3::Z,
            sign * pick(PoseAngle::ShoulderRaiseL, PoseAngle::ShoulderRaiseR),
        );
        b.turn(
            &arm,
            Vec3::X,
            -pick(PoseAngle::ShoulderForwardL, PoseAngle::ShoulderForwardR),
        );
        b.elbow(side, pick(PoseAngle::ElbowFlexL, PoseAngle::ElbowFlexR));
    }
    let share = 1.0 / SPINE.len() as f32;
    for bone in SPINE {
        b.turn(bone, Vec3::X, share * deg(PoseAngle::SpineBend));
        b.turn(bone, Vec3::NEG_Z, share * deg(PoseAngle::SpineSide));
        b.turn(bone, Vec3::Y, share * deg(PoseAngle::SpineTwist));
    }
    for bone in ["neck", "head"] {
        b.turn(bone, Vec3::X, 0.5 * deg(PoseAngle::NeckFlex));
    }
    b.pose
}

#[cfg(test)]
mod tests {
    #![allow(clippy::unwrap_used)]
    use super::*;
    use crate::model::{BodyModel, BodyShape};
    use crate::skeleton::skin;
    use r3d_core::PosePreset;

    fn rig() -> (BodyModel, Vec<Vec3>, Skeleton) {
        let model = BodyModel::builtin().unwrap();
        let body = model.shaped(&BodyShape::default());
        let skeleton = Skeleton::new(&model, &body);
        (model, body.positions, skeleton)
    }

    #[test]
    fn the_rest_pose_moves_nothing() {
        let (_, _, skeleton) = rig();
        let pose = pose_of(&skeleton, &AvatarPose::default());
        assert_eq!(pose, Pose::rest(skeleton.bones.len()));
    }

    #[test]
    fn a_fully_bent_knee_folds_the_shin_back_and_the_skin_stays_finite() {
        let (model, rest, skeleton) = rig();
        let pose = pose_of(&skeleton, &PosePreset::KneeBentLeft.pose());
        let t = skeleton.transforms(&pose);
        let posed = skin(&rest, model.weights(), &t);
        assert!(posed.iter().all(|p| p.is_finite()));
        let shin = skeleton.find("shin_l").unwrap();
        let bone = &skeleton.bones[shin];
        // The ankle (the shin's tail) comes up behind the knee: 2.4 rad is
        // about 137 degrees, the heel nearly at the thigh.
        let ankle = t[shin].apply(bone.tail);
        let knee = t[shin].apply(bone.head);
        let length = bone.head.distance(bone.tail);
        assert!(ankle.y > knee.y - 0.5 * length, "{ankle} {knee}");
        assert!(ankle.z < knee.z - 0.5 * length, "{ankle} {knee}");
        // The right leg did not move beyond the floor correction.
        let right = skeleton.find("shin_r").unwrap();
        let moved = t[right].apply(skeleton.bones[right].tail) - skeleton.bones[right].tail;
        assert!(moved.x.abs() < 1e-5 && moved.z.abs() < 1e-5);
        // The left foot is off the floor, the right on it.
        let lowest = |side: &str| {
            let foot = skeleton.find(&format!("foot_{side}")).unwrap();
            skeleton
                .sole(foot)
                .map(|p| t[foot].apply(p).y)
                .fold(f32::MAX, f32::min)
        };
        assert!(lowest("r").abs() < 1e-4);
        assert!(lowest("l") > 0.15);
    }

    #[test]
    fn every_angle_at_its_limits_gives_a_finite_skin() {
        let (model, rest, skeleton) = rig();
        for angle in PoseAngle::ALL {
            let (lo, hi) = angle.range();
            for v in [lo, hi] {
                let mut angles = AvatarPose::default();
                angles.set(angle, v);
                let t = skeleton.transforms(&pose_of(&skeleton, &angles));
                let posed = skin(&rest, model.weights(), &t);
                assert!(posed.iter().all(|p| p.is_finite()), "{angle:?} {v}");
            }
        }
    }

    #[test]
    fn angles_move_the_limbs_the_way_their_names_say() {
        let (_, _, skeleton) = rig();
        let at = |angle: PoseAngle, v: f64, bone: &str| {
            let mut angles = AvatarPose::default();
            angles.set(angle, v);
            let t = skeleton.forward(&pose_of(&skeleton, &angles));
            let i = skeleton.find(bone).unwrap();
            let rest = skeleton.bones[i].tail;
            t[i].apply(rest) - rest
        };
        // Hip flexion swings the knee forward, abduction the left knee out.
        assert!(at(PoseAngle::HipFlexL, 1.0, "thigh_l").z > 0.2);
        assert!(at(PoseAngle::HipAbductL, 0.5, "thigh_l").x > 0.1);
        assert!(at(PoseAngle::HipAbductR, 0.5, "thigh_r").x < -0.1);
        // The elbow closes the angle between the arm and the forearm by
        // the angle given (more than at rest), shoulder_forward swings the arm.
        let elbow = |v: f64| {
            let mut angles = AvatarPose::default();
            angles.set(PoseAngle::ElbowFlexL, v);
            let t = skeleton.forward(&pose_of(&skeleton, &angles));
            let dir = |bone: &str| {
                let i = skeleton.find(bone).unwrap();
                let b = &skeleton.bones[i];
                (t[i].apply(b.tail) - t[i].apply(b.head)).normalize()
            };
            dir("upper_arm_l").angle_between(dir("forearm_l"))
        };
        assert!(
            (elbow(1.0) - elbow(0.0) - 1.0).abs() < 0.2,
            "{} {}",
            elbow(1.0),
            elbow(0.0)
        );
        assert!(at(PoseAngle::ShoulderForwardL, 1.0, "upper_arm_l").z > 0.1);
        assert!(at(PoseAngle::ShoulderRaiseL, 1.0, "upper_arm_l").y > 0.1);
        // Spine bend brings the head forward, the neck the top of the head.
        assert!(at(PoseAngle::SpineBend, 0.8, "head").z > 0.05);
        assert!(at(PoseAngle::NeckFlex, 0.6, "head").z > 0.02);
        assert!(at(PoseAngle::SpineSide, 0.4, "head").x > 0.02);
        assert!(at(PoseAngle::SpineTwist, 0.4, "chest").x.abs() < 1.0);
    }
}
