#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)] // test code
//! The reference scenes (docs/physics.md §8) on the GPU backend: the same
//! checks as on the CPU. Machines without any GPU adapter skip them.

#[path = "../../r3d-sim/tests/reference/mod.rs"]
mod reference;

mod gpu;

use r3d_sim::{SimScene, Solver};
use r3d_sim_gpu::GpuSolver;

fn on_gpu(check: fn(reference::Make)) {
    let Some(gpu) = gpu::context() else {
        return;
    };
    let make =
        |scene: SimScene| -> Box<dyn Solver> { Box::new(GpuSolver::new(gpu, scene).unwrap()) };
    check(&make);
}

#[test]
fn hanging_cloth_sags_and_settles() {
    on_gpu(reference::hanging_cloth_sags_and_settles);
}

#[test]
fn cloth_lands_on_the_ground() {
    on_gpu(reference::cloth_lands_on_the_ground);
}

#[test]
fn cloth_under_the_floor_comes_up_without_flying() {
    on_gpu(reference::cloth_under_the_floor_comes_up_without_flying);
}

#[test]
fn cloth_drapes_over_a_sphere_without_going_through() {
    on_gpu(reference::cloth_drapes_over_a_sphere_without_going_through);
}

#[test]
fn a_moving_body_carries_the_cloth() {
    on_gpu(reference::a_moving_body_carries_the_cloth);
}

#[test]
fn two_panels_sewn_into_a_tube_close_their_seams() {
    on_gpu(reference::two_panels_sewn_into_a_tube_close_their_seams);
}

#[test]
fn buttons_hold_two_bands_together() {
    on_gpu(reference::buttons_hold_two_bands_together);
}

#[test]
fn stacked_bands_come_back_in_order() {
    on_gpu(reference::stacked_bands_come_back_in_order);
}

#[test]
fn jersey_stretches_more_along_the_weft() {
    on_gpu(reference::jersey_stretches_more_along_the_weft);
}

#[test]
fn strain_stiffening_limits_the_stretch() {
    on_gpu(reference::strain_stiffening_limits_the_stretch);
}

#[test]
fn plastic_cloth_keeps_a_stretch() {
    on_gpu(reference::plastic_cloth_keeps_a_stretch);
}

#[test]
fn a_sheet_caught_through_another_comes_apart() {
    on_gpu(reference::a_sheet_caught_through_another_comes_apart);
}

#[test]
fn stacked_sheets_do_not_pass_through_each_other() {
    on_gpu(reference::stacked_sheets_do_not_pass_through_each_other);
}

#[test]
fn grabbed_cloth_follows_the_hand_and_falls_when_released() {
    on_gpu(reference::grabbed_cloth_follows_the_hand_and_falls_when_released);
}

#[test]
fn simulation_is_deterministic() {
    let Some(gpu) = gpu::context() else {
        return;
    };
    let run = || {
        let mut scene = reference::sheet(0.4, 0.4, 25, glam::Vec2::Y, |r| {
            glam::Vec3::new(r.x, 0.6, r.y)
        });
        scene.collider = Some(reference::sphere(glam::Vec3::new(0.2, 0.4, 0.2), 0.15));
        scene.ground = true;
        let make =
            |scene: SimScene| -> Box<dyn Solver> { Box::new(GpuSolver::new(gpu, scene).unwrap()) };
        reference::run(&make, scene, 0.5).positions().to_vec()
    };
    assert_eq!(run(), run());
}

#[test]
fn an_elastic_gathers_the_edge_it_is_sewn_on() {
    on_gpu(reference::an_elastic_gathers_the_edge_it_is_sewn_on);
}

#[test]
fn an_interfaced_band_stands_where_a_bare_one_falls() {
    on_gpu(reference::an_interfaced_band_stands_where_a_bare_one_falls);
}

#[test]
fn an_elastic_holds_the_cloth_up_on_the_body() {
    on_gpu(reference::an_elastic_holds_the_cloth_up_on_the_body);
}

#[test]
fn a_stuffed_cushion_swells_smooth_and_stays_put() {
    on_gpu(reference::a_stuffed_cushion_swells_smooth_and_stays_put);
}

#[test]
fn an_open_bag_is_not_stuffed() {
    on_gpu(reference::an_open_bag_is_not_stuffed);
}
