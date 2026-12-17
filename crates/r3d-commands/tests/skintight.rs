#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)] // test code
//! A pattern cut from the body (docs/specs/64).

mod common;

use r3d_commands::drape::{DEFAULT_SPACING_MM, Form, build};
use r3d_commands::{Session, Step};
use r3d_core::Project;
use r3d_sim::{CpuSolver, Solver};
use serde_json::{Value, json};

fn run(s: &mut Session, v: Value) -> Value {
    s.run_step(&Step::from_value(v).unwrap()).unwrap()
}

fn body() -> Session {
    let mut s = Session::new(Project::new("Untitled"));
    common::women_m(&mut s);
    s
}

fn preview(s: &mut Session, extra: Value) -> Value {
    let mut v = json!({"type": "pattern.from_body_preview"});
    for (k, x) in extra.as_object().unwrap() {
        v[k] = x.clone();
    }
    run(s, v)
}

fn piece<'a>(p: &'a Value, name: &str) -> &'a Value {
    p["pieces"]
        .as_array()
        .unwrap()
        .iter()
        .find(|x| x["name"] == name)
        .unwrap()
}

#[test]
fn every_region_flattens_without_flips_and_within_bounds() {
    let mut s = body();
    let p = preview(&mut s, json!({}));
    assert_eq!(p["pieces"].as_array().unwrap().len(), 6);
    for piece in p["pieces"].as_array().unwrap() {
        let name = piece["name"].as_str().unwrap();
        assert_eq!(piece["flipped"], 0, "{name} has flipped triangles");
        let (area, stretch) = (&piece["area_ratio"], &piece["stretch"]);
        // Bounds measured on Women M (docs/specs/64): legs and trunk p95
        // stretch 1.43, worst 4.7 in the top ring; sleeves p95 1.96.
        assert!(area["p95"].as_f64().unwrap() < 2.2, "{name} {area}");
        assert!(area["min"].as_f64().unwrap() > 0.2, "{name} {area}");
        assert!(stretch["p95"].as_f64().unwrap() < 2.2, "{name} {stretch}");
        assert!(stretch["max"].as_f64().unwrap() < 5.0, "{name} {stretch}");
        assert!(piece["points"].as_u64().unwrap() < 200, "{name}");
    }
}

#[test]
fn seams_match_to_a_millimetre() {
    let mut s = body();
    let p = preview(&mut s, json!({}));
    assert_eq!(p["seams"].as_array().unwrap().len(), 8);
    for seam in p["seams"].as_array().unwrap() {
        assert!(seam["mismatch_mm"].as_f64().unwrap() < 1.0, "{seam}");
    }
    // And with unequal reductions, which scale the two directions apart.
    let p = preview(
        &mut s,
        json!({"reduction_circumference_pct": 5, "reduction_length_pct": 20}),
    );
    for seam in p["seams"].as_array().unwrap() {
        assert!(seam["mismatch_mm"].as_f64().unwrap() < 1.0, "{seam}");
    }
}

#[test]
fn the_reduction_scales_the_pieces() {
    let mut s = body();
    let size = |s: &mut Session, c: f64, l: f64| {
        let p = preview(
            s,
            json!({"regions": ["legs"], "reduction_circumference_pct": c, "reduction_length_pct": l}),
        );
        let b = piece(&p, "Back left");
        (
            b["width_mm"].as_f64().unwrap(),
            b["height_mm"].as_f64().unwrap(),
        )
    };
    let (w0, h0) = size(&mut s, 0.0, 0.0);
    let (w1, h1) = size(&mut s, 20.0, 0.0);
    let (w2, h2) = size(&mut s, 0.0, 20.0);
    // Widths are the widest ring's: 20 % less around, to a millimetre or two.
    assert!((w1 / w0 - 0.8).abs() < 0.01, "{w0} {w1}");
    assert!((h1 / h0 - 1.0).abs() < 0.01, "{h0} {h1}");
    assert!((h2 / h0 - 0.8).abs() < 0.02, "{h0} {h2}");
    assert!((w2 / w0 - 1.0).abs() < 0.02, "{w0} {w2}");
}

#[test]
fn it_sews_places_and_grades_like_any_garment() {
    let mut s = body();
    run(&mut s, json!({"type": "pattern.from_body"}));
    let p = s.project();
    assert_eq!(p.panels().len(), 6);
    assert!(p.panels().values().all(|pn| pn.placement.is_some()));
    for seam in run(&mut s, json!({"type": "seam.list"}))
        .as_array()
        .unwrap()
    {
        assert!(seam["mismatch_mm"].as_f64().unwrap() < 1.0, "{seam}");
    }
    s.project().check_integrity().unwrap();
    // Undo takes all of it back at once.
    s.undo().unwrap();
    assert!(s.project().panels().is_empty());
    s.redo().unwrap();
    assert_eq!(s.project().panels().len(), 6);
}

#[test]
fn a_project_without_a_body_is_refused() {
    let mut s = Session::new(Project::new("t"));
    let r = s.run_step(&Step::from_value(json!({"type": "pattern.from_body"})).unwrap());
    assert!(r.is_err());
}

/// Drape for `frames` frames; the cloth is finite, outside the body, and
/// its seams are closed.
fn drape(s: &Session, frames: u32) -> r3d_sim::StepStats {
    let form = Form::of_project(s.project()).unwrap().unwrap();
    let drape = build(s.project(), Some(&form), DEFAULT_SPACING_MM).unwrap();
    let collider = drape.scene.collider.clone().unwrap();
    let mut solver = CpuSolver::new(drape.scene);
    for _ in 0..frames {
        solver.step(1.0 / 60.0).unwrap();
    }
    let p = solver.positions();
    assert!(p.iter().all(|v| v.is_finite()), "NaN");
    let inside = p
        .iter()
        .filter(|q| collider.sample(**q).is_some_and(|c| c.distance < -0.003))
        .count();
    assert_eq!(inside, 0, "particles more than 3 mm inside the body");
    solver.stats()
}

#[test]
fn the_leggings_drape_on_the_body() {
    let mut s = body();
    run(
        &mut s,
        json!({"type": "pattern.from_body", "regions": ["legs"]}),
    );
    let stats = drape(&s, 240);
    assert!(stats.max_seam_gap < 0.01, "seams open: {stats:?}");
}

#[test]
fn the_bodysuit_drapes_on_the_body() {
    let mut s = body();
    run(
        &mut s,
        json!({"type": "pattern.from_body", "regions": ["legs", "torso"]}),
    );
    let stats = drape(&s, 240);
    assert!(stats.max_seam_gap < 0.01, "seams open: {stats:?}");
}

/// A knee bent to 2.4 rad, flattened from the posed body: the front of
/// the left leg is cut longer than at rest, nothing is turned over, the seams still match (the drape on the bent leg is run
/// with the CLI, see docs/specs/64).
#[test]
fn a_bent_knee_is_flattened_from_the_posed_body() {
    let mut s = body();
    let rest = preview(&mut s, json!({"regions": ["legs"]}));
    run(
        &mut s,
        json!({"type": "avatar.set_pose", "angles": {"knee_flex_l": 2.4}}),
    );
    let straight = preview(&mut s, json!({"regions": ["legs"]}));
    assert_eq!(
        rest["pieces"], straight["pieces"],
        "a pose changes nothing unasked"
    );
    let bent = preview(&mut s, json!({"regions": ["legs"], "from_pose": true}));
    let w = |p: &Value, n: &str| piece(p, n)["width_mm"].as_f64().unwrap();
    let h = |p: &Value, n: &str| piece(p, n)["height_mm"].as_f64().unwrap();
    // The bent leg's pieces are taller (the surface over the knee is longer
    // than at rest), the straight leg's as before.
    assert!(h(&bent, "Front left") > h(&rest, "Front left") + 20.0);
    assert!((h(&bent, "Front right") - h(&rest, "Front right")).abs() < 20.0);
    assert!((w(&bent, "Front right") - w(&rest, "Front right")).abs() < 1.0);
    for pc in bent["pieces"].as_array().unwrap() {
        assert_eq!(pc["flipped"], 0, "{}", pc["name"]);
    }
    for seam in bent["seams"].as_array().unwrap() {
        assert!(seam["mismatch_mm"].as_f64().unwrap() < 1.0, "{seam}");
    }
}
