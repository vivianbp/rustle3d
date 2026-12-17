//! The avatar's static pose (spec 63): joint angles stored in the
//! document, each with the range a body can reach. The built-in body's
//! skeleton (`r3d-avatar`) turns them into bone rotations; the angles are
//! named after what a person would say (flexion, abduction), not after the
//! skeleton's axes, so a document does not depend on its rig.
//!
//! Ranges are rounded general anatomy (the usual active ranges of motion
//! of a healthy adult, a little generous), in radians.

use std::collections::BTreeMap;

use schemars::JsonSchema;
use serde::{Deserialize, Serialize};

/// One joint angle of the pose. `_l` is the body's left. Every angle is
/// zero at the rest pose (the avatar standing, arms in its A pose).
#[derive(
    Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord, Hash, Serialize, Deserialize, JsonSchema,
)]
#[serde(rename_all = "snake_case")]
pub enum PoseAngle {
    /// Thigh swung forward (negative: back), at the hip.
    HipFlexL,
    HipFlexR,
    /// Leg swung out to the side (negative: across the other leg).
    HipAbductL,
    HipAbductR,
    /// Leg turned about its own axis, toes outward when positive.
    HipRotateL,
    HipRotateR,
    /// Shin bent back at the knee: 0 straight, about 2.4 fully bent.
    KneeFlexL,
    KneeFlexR,
    /// Toes up (dorsiflexion) when positive, down when negative.
    AnkleFlexL,
    AnkleFlexR,
    /// The trunk bent forward (negative: back), shared by the spine.
    SpineBend,
    /// The trunk bent to the left when positive.
    SpineSide,
    /// The trunk turned to the left when positive.
    SpineTwist,
    /// Arm raised out to the side, from its rest (A pose) direction
    /// (negative: lowered against the body).
    ShoulderRaiseL,
    ShoulderRaiseR,
    /// Arm swung forward (negative: back).
    ShoulderForwardL,
    ShoulderForwardR,
    /// Forearm bent forward at the elbow, more than at rest (the A pose
    /// holds the forearms a little forward).
    ElbowFlexL,
    ElbowFlexR,
    /// Head bent forward (negative: back).
    NeckFlex,
}

impl PoseAngle {
    /// Every angle, in the order the schema lists them.
    pub const ALL: [PoseAngle; 20] = [
        Self::HipFlexL,
        Self::HipFlexR,
        Self::HipAbductL,
        Self::HipAbductR,
        Self::HipRotateL,
        Self::HipRotateR,
        Self::KneeFlexL,
        Self::KneeFlexR,
        Self::AnkleFlexL,
        Self::AnkleFlexR,
        Self::SpineBend,
        Self::SpineSide,
        Self::SpineTwist,
        Self::ShoulderRaiseL,
        Self::ShoulderRaiseR,
        Self::ShoulderForwardL,
        Self::ShoulderForwardR,
        Self::ElbowFlexL,
        Self::ElbowFlexR,
        Self::NeckFlex,
    ];

    /// The name used in commands and files.
    pub fn name(self) -> &'static str {
        match self {
            Self::HipFlexL => "hip_flex_l",
            Self::HipFlexR => "hip_flex_r",
            Self::HipAbductL => "hip_abduct_l",
            Self::HipAbductR => "hip_abduct_r",
            Self::HipRotateL => "hip_rotate_l",
            Self::HipRotateR => "hip_rotate_r",
            Self::KneeFlexL => "knee_flex_l",
            Self::KneeFlexR => "knee_flex_r",
            Self::AnkleFlexL => "ankle_flex_l",
            Self::AnkleFlexR => "ankle_flex_r",
            Self::SpineBend => "spine_bend",
            Self::SpineSide => "spine_side",
            Self::SpineTwist => "spine_twist",
            Self::ShoulderRaiseL => "shoulder_raise_l",
            Self::ShoulderRaiseR => "shoulder_raise_r",
            Self::ShoulderForwardL => "shoulder_forward_l",
            Self::ShoulderForwardR => "shoulder_forward_r",
            Self::ElbowFlexL => "elbow_flex_l",
            Self::ElbowFlexR => "elbow_flex_r",
            Self::NeckFlex => "neck_flex",
        }
    }

    /// The smallest and largest angle accepted (radians).
    pub fn range(self) -> (f64, f64) {
        match self {
            Self::HipFlexL | Self::HipFlexR => (-0.5, 2.2),
            Self::HipAbductL | Self::HipAbductR => (-0.5, 0.8),
            Self::HipRotateL | Self::HipRotateR => (-0.7, 0.7),
            Self::KneeFlexL | Self::KneeFlexR => (0.0, 2.4),
            Self::AnkleFlexL | Self::AnkleFlexR => (-0.8, 0.4),
            Self::SpineBend => (-0.4, 1.2),
            Self::SpineSide | Self::SpineTwist => (-0.5, 0.5),
            Self::ShoulderRaiseL | Self::ShoulderRaiseR => (-0.5, 2.4),
            Self::ShoulderForwardL | Self::ShoulderForwardR => (-1.0, 2.4),
            Self::ElbowFlexL | Self::ElbowFlexR => (0.0, 2.5),
            Self::NeckFlex => (-0.6, 0.7),
        }
    }
}

/// The pose: the angles (radians) that are not zero. An empty pose is the
/// rest pose.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize, JsonSchema)]
#[serde(transparent)]
pub struct AvatarPose(pub BTreeMap<PoseAngle, f64>);

impl AvatarPose {
    pub fn is_empty(&self) -> bool {
        self.0.is_empty()
    }

    /// An angle (0 when not set).
    pub fn get(&self, angle: PoseAngle) -> f64 {
        self.0.get(&angle).copied().unwrap_or(0.0)
    }

    /// Whether every angle is a number inside its range.
    pub fn valid(&self) -> bool {
        self.0.iter().all(|(a, v)| {
            let (lo, hi) = a.range();
            v.is_finite() && (lo..=hi).contains(v)
        })
    }

    /// Set an angle; zero takes it out.
    pub fn set(&mut self, angle: PoseAngle, radians: f64) {
        if radians == 0.0 {
            self.0.remove(&angle);
        } else {
            self.0.insert(angle, radians);
        }
    }
}

/// A named pose to start from.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize, JsonSchema)]
#[serde(rename_all = "snake_case")]
pub enum PosePreset {
    /// The rest pose.
    Standing,
    /// Both arms lowered against the body.
    ArmsDown,
    /// The left knee fully bent, the foot lifted behind.
    KneeBentLeft,
    /// The right knee fully bent, the foot lifted behind.
    KneeBentRight,
    /// Thighs forward and knees bent a right angle, as on a chair (the
    /// chair itself is not there).
    Sitting,
}

impl PosePreset {
    pub const ALL: [PosePreset; 5] = [
        Self::Standing,
        Self::ArmsDown,
        Self::KneeBentLeft,
        Self::KneeBentRight,
        Self::Sitting,
    ];

    pub fn pose(self) -> AvatarPose {
        let angles: &[(PoseAngle, f64)] = match self {
            Self::Standing => &[],
            Self::ArmsDown => &[
                (PoseAngle::ShoulderRaiseL, -0.5),
                (PoseAngle::ShoulderRaiseR, -0.5),
            ],
            Self::KneeBentLeft => &[(PoseAngle::KneeFlexL, 2.4)],
            Self::KneeBentRight => &[(PoseAngle::KneeFlexR, 2.4)],
            Self::Sitting => &[
                (PoseAngle::HipFlexL, 1.5),
                (PoseAngle::HipFlexR, 1.5),
                (PoseAngle::KneeFlexL, 1.5),
                (PoseAngle::KneeFlexR, 1.5),
            ],
        };
        AvatarPose(angles.iter().copied().collect())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn angles_are_named_and_zero_is_not_stored() {
        let mut pose = AvatarPose::default();
        pose.set(PoseAngle::KneeFlexL, 2.4);
        pose.set(PoseAngle::NeckFlex, 0.0);
        let json = serde_json::to_string(&pose).unwrap();
        assert_eq!(json, r#"{"knee_flex_l":2.4}"#);
        assert_eq!(serde_json::from_str::<AvatarPose>(&json).unwrap(), pose);
        pose.set(PoseAngle::KneeFlexL, 0.0);
        assert!(pose.is_empty());
        assert!(serde_json::from_str::<AvatarPose>(r#"{"knee":1}"#).is_err());
    }

    #[test]
    fn every_angle_has_a_range_holding_rest_and_a_distinct_name() {
        let mut names: Vec<_> = PoseAngle::ALL.iter().map(|a| a.name()).collect();
        for a in PoseAngle::ALL {
            let (lo, hi) = a.range();
            assert!(lo <= 0.0 && hi > 0.0 || lo < 0.0 && hi >= 0.0, "{a:?}");
            let json = serde_json::to_string(&a).unwrap();
            assert_eq!(json, format!("\"{}\"", a.name()));
        }
        names.sort_unstable();
        names.dedup();
        assert_eq!(names.len(), PoseAngle::ALL.len());
        for p in PosePreset::ALL {
            for (a, v) in &p.pose().0 {
                let (lo, hi) = a.range();
                assert!((lo..=hi).contains(v));
            }
        }
    }
}
