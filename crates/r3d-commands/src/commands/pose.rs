//! A free move and turn of a placed piece in 3D (spec 03): the gizmo of
//! the 3D view, and agents that put a piece anywhere around the avatar.

use glam::{DQuat, DVec3};
use r3d_core::{PanelId, Placement, Pose, Transaction};
use schemars::JsonSchema;
use serde::{Deserialize, Serialize};

use super::get_panel;
use crate::error::{CommandError, Invalid, finite};
use crate::spec::{CommandOutput, CommandSpec, Described};

/// Largest shift of a piece from where its placement starts it (mm, per
/// axis).
pub const MAX_SHIFT_MM: f64 = 5000.0;
/// Largest turn one command asks for (degrees).
pub const MAX_TURN_DEG: f64 = 3600.0;

fn up() -> [f64; 3] {
    [0.0, 1.0, 0.0]
}

/// The turn of `angle_deg` about `axis`; the identity at angle 0.
fn turn(axis: [f64; 3], angle_deg: f64) -> Result<DQuat, CommandError> {
    finite("axis", &axis)?;
    finite("angle_deg", &[angle_deg])?;
    if angle_deg.abs() > MAX_TURN_DEG {
        return Err(CommandError::invalid(
            "angle_deg",
            Invalid::Range(-MAX_TURN_DEG, MAX_TURN_DEG),
        ));
    }
    let axis = DVec3::from(axis);
    if angle_deg == 0.0 {
        return Ok(DQuat::IDENTITY);
    }
    if axis.length_squared() < 1e-18 {
        return Err(CommandError::invalid("axis", Invalid::ZeroVector));
    }
    Ok(DQuat::from_axis_angle(
        axis.normalize(),
        angle_deg.to_radians(),
    ))
}

fn shifted(shift_mm: [f64; 3]) -> Result<DVec3, CommandError> {
    finite("shift_mm", &shift_mm)?;
    Ok(DVec3::from(shift_mm))
}

fn check_range(pose: &Pose) -> Result<(), CommandError> {
    if pose.shift_mm.iter().any(|c| c.abs() > MAX_SHIFT_MM) {
        return Err(CommandError::invalid(
            "shift_mm",
            Invalid::Range(-MAX_SHIFT_MM, MAX_SHIFT_MM),
        ));
    }
    Ok(())
}

/// Set a placed piece's pose; the identity clears it.
fn put_pose(tx: &mut Transaction<'_>, id: PanelId, pose: Pose) -> Result<(), CommandError> {
    check_range(&pose)?;
    let mut panel = get_panel(tx.project(), id)?;
    let Some(place) = panel.placement else {
        return Err(CommandError::invalid("panel", Invalid::NotPlaced));
    };
    panel.placement = Some(Placement {
        pose: (!pose.is_identity()).then_some(pose),
        ..place
    });
    tx.put_panel(id, panel);
    Ok(())
}

/// Move and turn a placed piece freely in 3D, as an absolute pose.
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize, JsonSchema)]
#[serde(deny_unknown_fields)]
pub struct PanelTransform {
    pub panel: PanelId,
    /// How far the piece is shifted from where its placement starts it,
    /// `[x, y, z]` in mm (Y up, +x the body's left, +z the front).
    #[serde(default)]
    pub shift_mm: [f64; 3],
    /// Axis of the turn about the piece's own centre, `[x, y, z]`
    /// (default up).
    #[serde(default = "up")]
    pub axis: [f64; 3],
    /// The turn about `axis` (degrees, default 0).
    #[serde(default)]
    pub angle_deg: f64,
}

impl Described for PanelTransform {
    const SUMMARY: &'static str = "Put a placed piece anywhere in 3D before the simulation: it starts where its placement (panel.place, garment.arrange) puts it, turned about its own centre by angle_deg around axis, then shifted by shift_mm [x, y, z] (Y up, +x the body's left, +z the front; at most 5 m per axis). Absolute: a shift of 0 and an angle of 0 clears it. A piece not placed yet is refused (`invalid.not_placed`).";
}

impl CommandSpec for PanelTransform {
    fn apply(&self, tx: &mut Transaction<'_>) -> Result<CommandOutput, CommandError> {
        let pose = Pose::new(shifted(self.shift_mm)?, turn(self.axis, self.angle_deg)?);
        put_pose(tx, self.panel, pose)?;
        Ok(CommandOutput::default())
    }

    fn merge_key(&self) -> Option<String> {
        Some(format!("panel.transform:{}", self.panel))
    }
}

/// Move and turn placed pieces by a change, from where they are.
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize, JsonSchema)]
#[serde(deny_unknown_fields)]
pub struct PanelNudge {
    /// The pieces to move, all by the same change.
    pub panels: Vec<PanelId>,
    /// Shift each piece by `[x, y, z]` mm.
    #[serde(default)]
    pub shift_mm: [f64; 3],
    /// Axis (world, `[x, y, z]`) of a turn about each piece's own centre
    /// (default up).
    #[serde(default = "up")]
    pub axis: [f64; 3],
    /// The turn about `axis` (degrees, default 0).
    #[serde(default)]
    pub angle_deg: f64,
}

impl Described for PanelNudge {
    const SUMMARY: &'static str = "Move several placed pieces at once, from where they are: each is shifted by shift_mm [x, y, z] and turned by angle_deg about axis through its own centre (see panel.transform for the axes and limits). A piece not placed yet is refused (`invalid.not_placed`) and nothing changes.";
}

impl CommandSpec for PanelNudge {
    fn apply(&self, tx: &mut Transaction<'_>) -> Result<CommandOutput, CommandError> {
        if self.panels.is_empty() {
            return Err(CommandError::invalid("panels", Invalid::Empty));
        }
        let shift = shifted(self.shift_mm)?;
        let by = turn(self.axis, self.angle_deg)?;
        for id in &self.panels {
            let now = get_panel(tx.project(), *id)?
                .placement
                .and_then(|p| p.pose)
                .unwrap_or(Pose::IDENTITY);
            // A turn about the centre keeps the shift: the centre went with it.
            put_pose(tx, *id, Pose::new(now.shift() + shift, by * now.turn()))?;
        }
        Ok(CommandOutput::default())
    }
}
