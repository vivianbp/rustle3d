#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)] // test code
//! A piece's free pose (`panel.transform`, `panel.nudge`, spec 03): the
//! drape starts from the moved piece.

mod common;

use glam::Vec3;
use r3d_commands::drape::{Form, prepare};
use r3d_commands::{Session, Step};
use r3d_core::Project;
use serde_json::{Value, json};

fn run(s: &mut Session, v: Value) -> Value {
    s.run_step(&Step::from_value(v).unwrap()).unwrap()
}

/// A skirt's front piece, placed, and where its particles start.
fn skirt() -> (Session, Value) {
    let mut s = Session::new(Project::new("t"));
    common::women_m(&mut s);
    let front = common::a_line_skirt(&mut s).panel;
    run(
        &mut s,
        json!({"type": "panel.place", "panel": front, "angle_deg": 0, "top_cm": 100}),
    );
    (s, front)
}

fn starts(s: &Session) -> Vec<Vec3> {
    let form = Form::of_project(s.project()).unwrap();
    let drape = prepare(s.project(), form.as_ref()).unwrap();
    // The piece placed: its particles are the first of the scene's.
    let n = drape.pieces[0].particles.clone();
    drape.scene.particles[n]
        .iter()
        .map(|p| p.position)
        .collect()
}

fn centre(p: &[Vec3]) -> Vec3 {
    p.iter().sum::<Vec3>() / p.len() as f32
}

#[test]
fn a_piece_moved_20_cm_in_x_starts_20_cm_away() {
    let (mut s, front) = skirt();
    let before = starts(&s);
    run(
        &mut s,
        json!({"type": "panel.transform", "panel": front, "shift_mm": [200, 0, 0]}),
    );
    let after = starts(&s);
    assert_eq!(before.len(), after.len());
    for (a, b) in before.iter().zip(&after) {
        assert!((*b - *a - Vec3::new(0.2, 0.0, 0.0)).length() < 1e-5);
    }
}

#[test]
fn a_90_degree_turn_is_about_the_pieces_centre() {
    let (mut s, front) = skirt();
    let before = starts(&s);
    let c = centre(&before);
    run(
        &mut s,
        json!({"type": "panel.transform", "panel": front, "axis": [0, 1, 0], "angle_deg": 90}),
    );
    let after = starts(&s);
    assert!((centre(&after) - c).length() < 1e-4, "the centre stays");
    for (a, b) in before.iter().zip(&after) {
        let d = *a - c;
        // A quarter turn about +y takes (x, y, z) to (z, y, -x).
        let want = c + Vec3::new(d.z, d.y, -d.x);
        assert!((*b - want).length() < 1e-4);
    }
}

#[test]
fn nudges_add_up_and_a_zero_pose_clears_the_pose() {
    let (mut s, front) = skirt();
    let place = |s: &Session| {
        let id = s.project().panels().keys().next().copied().unwrap();
        s.project().panel(id).unwrap().placement.unwrap()
    };
    for _ in 0..2 {
        run(
            &mut s,
            json!({"type": "panel.nudge", "panels": [front], "shift_mm": [10, 0, 0],
                "angle_deg": 45}),
        );
    }
    let pose = place(&s).pose.unwrap();
    assert!((pose.shift_mm[0] - 20.0).abs() < 1e-9);
    assert!((pose.turn().to_axis_angle().1.to_degrees() - 90.0).abs() < 1e-6);
    run(&mut s, json!({"type": "panel.transform", "panel": front}));
    assert!(place(&s).pose.is_none());
    // Placing again keeps a pose.
    run(
        &mut s,
        json!({"type": "panel.transform", "panel": front, "shift_mm": [0, 30, 0]}),
    );
    run(
        &mut s,
        json!({"type": "panel.place", "panel": front, "angle_deg": 10, "top_cm": 100}),
    );
    assert_eq!(place(&s).pose.unwrap().shift_mm, [0.0, 30.0, 0.0]);
}

#[test]
fn bad_poses_are_refused_and_change_nothing() {
    let (mut s, front) = skirt();
    let before = s.project().clone();
    for bad in [
        json!({"type": "panel.transform", "panel": front, "shift_mm": [1e9, 0, 0]}),
        json!({"type": "panel.transform", "panel": front, "angle_deg": 1e9}),
        json!({"type": "panel.transform", "panel": front, "axis": [0, 0, 0], "angle_deg": 10}),
        json!({"type": "panel.nudge", "panels": [], "angle_deg": 10}),
    ] {
        assert!(s.run_step(&Step::from_value(bad).unwrap()).is_err());
    }
    // JSON cannot hold NaN: a null is refused when reading the step.
    assert!(
        Step::from_value(json!({"type": "panel.transform", "panel": front,
            "shift_mm": [null, 0, 0]}))
        .is_err()
    );
    assert_eq!(s.project(), &before);

    // Not placed yet.
    let other = run(
        &mut s,
        json!({"type": "panel.create_rect", "name": "Free", "width": 100, "height": 100,
            "origin": [0, 0]}),
    );
    let free = other["created"][0].clone();
    let err = s
        .run_step(
            &Step::from_value(json!({"type": "panel.transform", "panel": free,
                "shift_mm": [1, 0, 0]}))
            .unwrap(),
        )
        .unwrap_err();
    assert!(err.to_string().contains("not placed"), "{err}");
}
