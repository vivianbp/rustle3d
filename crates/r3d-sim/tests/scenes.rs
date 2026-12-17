#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)] // test code
//! The reference scenes (docs/physics.md §8) on the CPU backend, which is
//! also checked for determinism.

mod reference;

use glam::{Vec2, Vec3};
use r3d_sim::{CpuSolver, SimScene, Solver};
use reference::*;

fn cpu(scene: SimScene) -> Box<dyn Solver> {
    Box::new(CpuSolver::new(scene))
}

#[test]
fn hanging_cloth_sags_and_settles() {
    reference::hanging_cloth_sags_and_settles(&cpu);
}

#[test]
fn cloth_lands_on_the_ground() {
    reference::cloth_lands_on_the_ground(&cpu);
}

#[test]
fn cloth_under_the_floor_comes_up_without_flying() {
    reference::cloth_under_the_floor_comes_up_without_flying(&cpu);
}

#[test]
fn cloth_drapes_over_a_sphere_without_going_through() {
    reference::cloth_drapes_over_a_sphere_without_going_through(&cpu);
}

#[test]
fn a_moving_body_carries_the_cloth() {
    reference::a_moving_body_carries_the_cloth(&cpu);
}

#[test]
fn two_panels_sewn_into_a_tube_close_their_seams() {
    reference::two_panels_sewn_into_a_tube_close_their_seams(&cpu);
}

#[test]
fn buttons_hold_two_bands_together() {
    reference::buttons_hold_two_bands_together(&cpu);
}

#[test]
fn stacked_bands_come_back_in_order() {
    reference::stacked_bands_come_back_in_order(&cpu);
}

#[test]
fn jersey_stretches_more_along_the_weft() {
    reference::jersey_stretches_more_along_the_weft(&cpu);
}

#[test]
fn stacked_sheets_do_not_pass_through_each_other() {
    reference::stacked_sheets_do_not_pass_through_each_other(&cpu);
}

#[test]
fn a_sheet_caught_through_another_comes_apart() {
    reference::a_sheet_caught_through_another_comes_apart(&cpu);
}

#[test]
fn grabbed_cloth_follows_the_hand_and_falls_when_released() {
    reference::grabbed_cloth_follows_the_hand_and_falls_when_released(&cpu);
}

#[test]
fn strain_stiffening_limits_the_stretch() {
    reference::strain_stiffening_limits_the_stretch(&cpu);
}

#[test]
fn plastic_cloth_keeps_a_stretch() {
    reference::plastic_cloth_keeps_a_stretch(&cpu);
}

#[test]
fn simulation_is_deterministic() {
    let make = || {
        let mut scene = sheet(0.3, 0.3, 11, Vec2::Y, |r| Vec3::new(r.x, 0.4, r.y));
        scene.ground = true;
        scene
    };
    let a = run(&cpu, make(), 0.5);
    let b = run(&cpu, make(), 0.5);
    assert_eq!(a.positions(), b.positions());
}

#[test]
fn results_do_not_depend_on_the_thread_count() {
    let make = || {
        let mut scene = sheet(0.4, 0.4, 25, Vec2::Y, |r| Vec3::new(r.x, 0.6, r.y));
        scene.collider = Some(sphere(Vec3::new(0.2, 0.4, 0.2), 0.15));
        scene.ground = true;
        scene
    };
    let one = rayon::ThreadPoolBuilder::new()
        .num_threads(1)
        .build()
        .unwrap()
        .install(|| run(&cpu, make(), 0.5));
    let many = run(&cpu, make(), 0.5);
    assert_eq!(one.positions(), many.positions());
}

#[test]
fn an_elastic_gathers_the_edge_it_is_sewn_on() {
    reference::an_elastic_gathers_the_edge_it_is_sewn_on(&cpu);
}

#[test]
fn an_interfaced_band_stands_where_a_bare_one_falls() {
    reference::an_interfaced_band_stands_where_a_bare_one_falls(&cpu);
}

#[test]
fn an_elastic_holds_the_cloth_up_on_the_body() {
    reference::an_elastic_holds_the_cloth_up_on_the_body(&cpu);
}

#[test]
fn a_stuffed_cushion_swells_smooth_and_stays_put() {
    reference::a_stuffed_cushion_swells_smooth_and_stays_put(&cpu);
}

#[test]
fn an_open_bag_is_not_stuffed() {
    reference::an_open_bag_is_not_stuffed(&cpu);
}

/// Cloth through itself is counted (M59): a sheet standing through a
/// lying one of the same garment crosses it, the same sheet lifted above
/// it does not.
#[test]
fn crossings_count_cloth_through_itself() {
    let count = |lift: f32| {
        let mut scene = sheet(0.3, 0.3, 13, Vec2::X, |r| Vec3::new(r.x, 0.0, r.y));
        let standing = sheet(0.1, 0.1, 5, Vec2::X, |r| {
            Vec3::new(0.1 + r.x, r.y - 0.03 + lift, 0.15)
        });
        let first = scene.particles.len() as u32;
        scene.particles.extend(standing.particles);
        scene
            .triangles
            .extend(standing.triangles.into_iter().map(|mut t| {
                t.vertices = t.vertices.map(|v| v + first);
                t
            }));
        let x: Vec<Vec3> = scene.particles.iter().map(|p| p.position).collect();
        r3d_sim::untangle::crossings(&r3d_sim::Model::new(scene), &x)
    };
    assert!(count(0.0) > 0);
    assert_eq!(count(0.1), 0);
}
