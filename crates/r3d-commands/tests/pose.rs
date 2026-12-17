#![allow(clippy::unwrap_used)] // test code
//! The avatar's static pose: commands and the drape on a posed body
//! (spec 63).

mod common;

use r3d_commands::drape::{Latest, simulate};
use r3d_commands::{Progress, Session, Step};
use r3d_core::{PoseAngle, Project};
use r3d_sim::motion::{Posed, touch};
use serde_json::json;

fn run(s: &mut Session, v: serde_json::Value) -> Result<(), r3d_commands::CommandError> {
    s.run_step(&Step::from_value(v).unwrap()).map(|_| ())
}

#[test]
fn a_pose_is_set_merged_refused_out_of_range_and_reset() {
    let mut s = Session::new(Project::new("pose"));
    // No avatar yet.
    assert!(
        run(
            &mut s,
            json!({"type": "avatar.set_pose", "preset": "sitting"})
        )
        .is_err()
    );
    common::women_m(&mut s);
    run(
        &mut s,
        json!({"type": "avatar.set_pose", "preset": "knee_bent_left"}),
    )
    .unwrap();
    let pose = |s: &Session| s.project().avatar().unwrap().pose.clone();
    assert_eq!(pose(&s).get(PoseAngle::KneeFlexL), 2.4);
    // Angles merge into the current pose.
    run(
        &mut s,
        json!({"type": "avatar.set_pose", "angles": {"neck_flex": 0.3}}),
    )
    .unwrap();
    assert_eq!(pose(&s).get(PoseAngle::KneeFlexL), 2.4);
    assert_eq!(pose(&s).get(PoseAngle::NeckFlex), 0.3);
    // A preset replaces it.
    run(
        &mut s,
        json!({"type": "avatar.set_pose", "preset": "arms_down"}),
    )
    .unwrap();
    assert_eq!(pose(&s).get(PoseAngle::KneeFlexL), 0.0);
    // Out of range and empty: refused, nothing changes.
    let before = pose(&s);
    assert!(
        run(
            &mut s,
            json!({"type": "avatar.set_pose", "angles": {"knee_flex_l": 2.5}})
        )
        .is_err()
    );
    assert!(
        run(
            &mut s,
            json!({"type": "avatar.set_pose", "angles": {"knee_flex_l": -0.1}})
        )
        .is_err()
    );
    assert!(run(&mut s, json!({"type": "avatar.set_pose"})).is_err());
    assert!(Step::from_value(json!({"type": "avatar.set_pose", "angles": {"knee": 1}})).is_err());
    assert_eq!(pose(&s), before);
    // New measurements keep the pose; reset clears it.
    let body =
        json!({"masculinity": 0, "height_cm": 170, "bust_cm": 90, "waist_cm": 73, "hips_cm": 98});
    run(&mut s, json!({"type": "avatar.set", "body": body})).unwrap();
    assert_eq!(pose(&s), before);
    run(&mut s, json!({"type": "avatar.reset_pose"})).unwrap();
    assert!(pose(&s).is_empty());
    // Undo brings it back, redo clears it again.
    s.undo().unwrap();
    assert_eq!(pose(&s), before);
    s.redo().unwrap();
    assert!(pose(&s).is_empty());
}

/// Leggings draped while the left knee bends to `knee` rad: finite, out
/// of the posed body, seams closed. Returns the drape and the number of
/// places where the cloth goes through itself.
fn leggings_on_a_bent_knee(knee: f64, frames: u32) -> (r3d_commands::drape::Simulated, usize) {
    let mut s = Session::new(Project::new("pose"));
    common::women_m(&mut s);
    run(
        &mut s,
        json!({"type": "template.apply", "template": "leggings"}),
    )
    .unwrap();
    run(
        &mut s,
        json!({"type": "avatar.set_pose", "angles": {"knee_flex_l": knee}}),
    )
    .unwrap();
    // 1.5 s on the rest body, 2 s into the pose, then settling.
    let out = simulate(s.project(), frames, None, &Progress::default()).unwrap();
    assert!(out.positions.iter().all(|p| p.is_finite()));
    assert_eq!(out.animation.as_ref().unwrap().motion.name(), "pose");
    let scene = &out.drape.scene;
    let (body, moving) = (
        scene.collider.as_ref().unwrap(),
        scene.motion.as_ref().unwrap(),
    );
    let t = frames as f32 / 60.0;
    let posed = Posed::new(moving.at(t - 1.0 / 1800.0), moving.at(t));
    let inside = out
        .positions
        .iter()
        .filter_map(|p| touch(body, Some(&posed), *p))
        .map(|(c, _)| -c.distance)
        .fold(0.0f32, f32::max);
    assert!(inside < 0.005, "{inside} m inside the posed body");
    assert!(out.stats.max_seam_gap < 0.015, "{:?}", out.stats);
    let top = out.positions.iter().map(|p| p.y).fold(f32::MIN, f32::max);
    assert!(top > 0.9, "the leggings slid down: {top}");
    let crossings =
        r3d_sim::untangle::crossings(&r3d_sim::Model::new(scene.clone()), &out.positions);
    (out, crossings)
}

#[test]
fn leggings_follow_a_bent_knee() {
    let (out, crossings) = leggings_on_a_bent_knee(1.2, 420);
    assert_eq!(crossings, 0);
    assert!(out.stats.max_speed < 0.5, "{:?}", out.stats);
    // The shin's cloth is behind the thigh's.
    let behind = out
        .positions
        .iter()
        .filter(|p| p.y < 0.5 && p.z < -0.1)
        .count();
    assert!(behind > 20, "{behind}");
}

#[test]
fn leggings_on_a_fully_bent_knee_stay_on_the_body_but_crumple_at_the_knee() {
    // Known limit (spec 63): the front of a fully bent knee stretches the
    // cloth past what it gives, and the shin's cloth bunches up. The drape
    // stays finite, out of the body and sewn.
    let (_, crossings) = leggings_on_a_bent_knee(2.4, 360);
    eprintln!("fully bent knee: {crossings} crossings");
}

#[test]
fn a_posed_avatar_shows_posed_before_and_after_simulating() {
    let mut s = Session::new(Project::new("pose"));
    common::women_m(&mut s);
    run(
        &mut s,
        json!({"type": "template.apply", "template": "leggings"}),
    )
    .unwrap();
    let dir = tempfile::tempdir().unwrap();
    let rest = Latest::load(dir.path(), s.project()).unwrap().body.unwrap();
    run(
        &mut s,
        json!({"type": "avatar.set_pose", "preset": "knee_bent_left"}),
    )
    .unwrap();
    let posed = Latest::load(dir.path(), s.project()).unwrap().body.unwrap();
    let moved = rest
        .iter()
        .zip(&posed)
        .map(|(a, b)| a.distance(*b))
        .fold(0.0, f32::max);
    assert!(moved > 0.2, "{moved}");
    assert!(posed.iter().all(|p| p.is_finite()));
}
