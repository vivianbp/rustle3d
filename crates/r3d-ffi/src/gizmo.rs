//! The move / turn gizmo of the 3D view (spec 03): three arrows or three
//! rings at the middle of the selected piece, along the world's axes. The
//! maths of drawing and dragging them; the engine holds the state and
//! issues `panel.transform`.

use glam::{DQuat, DVec3, Vec2, Vec3};

/// Points of each ring.
pub(crate) const RING_POINTS: usize = 64;
/// Length of an arrow, and radius of a ring, on screen (pixels).
pub(crate) const SIZE_PX: f32 = 96.0;
/// A press within this many pixels of a handle takes it.
pub(crate) const GRAB_PX: f32 = 10.0;

/// What a drag turns or slides.
#[derive(Clone, Copy, Debug, PartialEq)]
pub(crate) enum Handle {
    /// Slide along axis 0, 1, 2 (x, y, z).
    Arrow(usize),
    /// Turn about axis 0, 1, 2.
    Ring(usize),
}

pub(crate) fn axis(i: usize) -> Vec3 {
    match i {
        0 => Vec3::X,
        1 => Vec3::Y,
        _ => Vec3::Z,
    }
}

/// Two unit vectors that, with `axis`, make a right-handed frame
/// (`u × v = axis`).
fn plane_basis(axis: Vec3) -> (Vec3, Vec3) {
    let helper = if axis.x.abs() < 0.9 { Vec3::X } else { Vec3::Y };
    let u = axis.cross(helper).normalize_or_zero();
    (u, axis.cross(u))
}

/// The world length that shows as `SIZE_PX` pixels at `centre`: judged by
/// the axis that shows longest, so a view along one axis stays sane.
pub(crate) fn world_size(project: &dyn Fn(Vec3) -> Option<Vec2>, centre: Vec3) -> Option<f32> {
    let from = project(centre)?;
    let unit = 0.1;
    let longest = (0..3)
        .filter_map(|i| project(centre + axis(i) * unit))
        .map(|p| p.distance(from))
        .fold(0.0, f32::max);
    (longest > 1e-3).then(|| unit * SIZE_PX / longest)
}

/// The points of the ring about axis `i`, `radius` from `centre`.
pub(crate) fn ring(centre: Vec3, i: usize, radius: f32) -> Vec<Vec3> {
    let (u, v) = plane_basis(axis(i));
    (0..=RING_POINTS)
        .map(|k| {
            let a = std::f32::consts::TAU * k as f32 / RING_POINTS as f32;
            centre + (u * a.cos() + v * a.sin()) * radius
        })
        .collect()
}

/// Where along the line `centre + t · axis` the ray (`origin`, `dir`)
/// passes nearest: `t`. `None` when the ray runs along the axis.
pub(crate) fn along_axis(origin: Vec3, dir: Vec3, centre: Vec3, axis: Vec3) -> Option<f32> {
    let w = origin - centre;
    let (a, b, c) = (dir.dot(dir), dir.dot(axis), axis.dot(axis));
    let (d, e) = (dir.dot(w), axis.dot(w));
    let denom = a * c - b * b;
    (denom.abs() > 1e-6).then(|| (a * e - b * d) / denom)
}

/// The angle (radians, positive turning about `axis`) at which the ray
/// meets the plane through `centre` that `axis` stands on. `None` when
/// the ray runs along the plane.
pub(crate) fn around_axis(origin: Vec3, dir: Vec3, centre: Vec3, axis: Vec3) -> Option<f32> {
    let facing = dir.dot(axis);
    if facing.abs() < 1e-4 {
        return None;
    }
    let hit = origin + dir * ((centre - origin).dot(axis) / facing);
    let (u, v) = plane_basis(axis);
    let w = hit - centre;
    Some(w.dot(v).atan2(w.dot(u)))
}

/// Distance (pixels) from `p` to the segment `a`–`b`.
pub(crate) fn distance_to_segment(p: Vec2, a: Vec2, b: Vec2) -> f32 {
    let ab = b - a;
    let len2 = ab.length_squared();
    let t = if len2 < 1e-9 {
        0.0
    } else {
        ((p - a).dot(ab) / len2).clamp(0.0, 1.0)
    };
    p.distance(a + ab * t)
}

/// A turn of `angle` radians about world axis `i`, put before `start`:
/// the piece turns about its centre, which stays.
pub(crate) fn turned(start: DQuat, i: usize, angle: f64) -> DQuat {
    DQuat::from_axis_angle(axis(i).as_dvec3(), angle) * start
}

/// The shift `by` metres along axis `i` as millimetres.
pub(crate) fn shift_mm(i: usize, by: f32) -> DVec3 {
    axis(i).as_dvec3() * f64::from(by) * 1000.0
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_ray_finds_its_place_on_an_axis() {
        // Looking down -z at x = 0.3: the nearest point of the x axis.
        let t = along_axis(Vec3::new(0.3, 0.5, 2.0), -Vec3::Z, Vec3::ZERO, Vec3::X);
        assert!((t.unwrap_or(f32::NAN) - 0.3).abs() < 1e-6);
        // Along the axis: no answer.
        assert!(along_axis(Vec3::new(0.0, 0.0, 2.0), -Vec3::X, Vec3::ZERO, Vec3::X).is_none());
    }

    #[test]
    fn the_ray_finds_its_angle_on_a_ring() {
        // Axis y, seen from above: the point at +z is a quarter turn from
        // +x about +y, the right-handed way being x → -z, so −90°.
        let at = |p: Vec3| around_axis(p + Vec3::Y * 2.0, -Vec3::Y, Vec3::ZERO, Vec3::Y);
        let a = at(Vec3::new(1.0, 0.0, 0.0)).unwrap_or(f32::NAN);
        let b = at(Vec3::new(0.0, 0.0, 1.0)).unwrap_or(f32::NAN);
        let swept = (b - a).rem_euclid(std::f32::consts::TAU);
        let want = (turned(DQuat::IDENTITY, 1, f64::from(swept)) * DVec3::X).as_vec3();
        assert!((want - Vec3::Z).length() < 1e-5, "{want:?}");
    }

    #[test]
    fn rings_are_closed_circles_in_their_plane() {
        for i in 0..3 {
            let r = ring(Vec3::ONE, i, 0.5);
            assert_eq!(r.len(), RING_POINTS + 1);
            assert!((r[0] - r[RING_POINTS]).length() < 1e-5);
            for p in &r {
                assert!(((*p - Vec3::ONE).length() - 0.5).abs() < 1e-5);
                assert!((*p - Vec3::ONE).dot(axis(i)).abs() < 1e-5);
            }
        }
    }

    #[test]
    fn segments_measure_pixels() {
        let (a, b) = (Vec2::ZERO, Vec2::new(10.0, 0.0));
        assert!((distance_to_segment(Vec2::new(5.0, 3.0), a, b) - 3.0).abs() < 1e-6);
        assert!((distance_to_segment(Vec2::new(13.0, 4.0), a, b) - 5.0).abs() < 1e-6);
    }
}
