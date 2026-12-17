//! Versioned JSON serialization of a project.
//!
//! File layout:
//! ```json
//! { "format": "rustle3d.project", "schema_version": 1, "project": { ... } }
//! ```
//! Loading migrates older versions step by step on the raw JSON value
//! (`MIGRATIONS[v - 1]` turns version `v` into `v + 1`), then deserializes
//! into the typed model and checks integrity. Newer files are refused.

use std::path::PathBuf;

use serde::Serialize;
use serde_json::Value;

use crate::integrity::IntegrityError;
use crate::message::{Localizable, Message};
use crate::model::Project;

/// Identifies a Rustle3D project file.
pub const FORMAT: &str = "rustle3d.project";
/// Version written by this build.
pub const SCHEMA_VERSION: u32 = 40;

type Migration = fn(Value) -> Result<Value, FileError>;

/// `MIGRATIONS[i]` migrates schema version `i + 1` to `i + 2`.
const MIGRATIONS: &[Migration] = &[
    migrate_v1_to_v2,
    migrate_v2_to_v3,
    migrate_v3_to_v4,
    migrate_v4_to_v5,
    migrate_v5_to_v6,
    migrate_v6_to_v7,
    migrate_v7_to_v8,
    migrate_v8_to_v9,
    migrate_v9_to_v10,
    migrate_v10_to_v11,
    migrate_v11_to_v12,
    migrate_v12_to_v13,
    migrate_v13_to_v14,
    migrate_v14_to_v15,
    migrate_v15_to_v16,
    migrate_v16_to_v17,
    migrate_v17_to_v18,
    migrate_v18_to_v19,
    migrate_v19_to_v20,
    migrate_v20_to_v21,
    migrate_v21_to_v22,
    migrate_v22_to_v23,
    migrate_v23_to_v24,
    migrate_v24_to_v25,
    migrate_v25_to_v26,
    migrate_v26_to_v27,
    migrate_v27_to_v28,
    migrate_v28_to_v29,
    migrate_v29_to_v30,
    migrate_v30_to_v31,
    migrate_v31_to_v32,
    migrate_v32_to_v33,
    migrate_v33_to_v34,
    migrate_v34_to_v35,
    migrate_v35_to_v36,
    migrate_v36_to_v37,
    migrate_v37_to_v38,
    migrate_v38_to_v39,
    migrate_v39_to_v40,
];

fn object<'a>(
    value: &'a mut Value,
    what: &str,
) -> Result<&'a mut serde_json::Map<String, Value>, FileError> {
    value.as_object_mut().ok_or_else(|| FileError::Json {
        detail: format!("{what} is not an object"),
    })
}

/// v40 adds the imported body's simplification (`simplify_to`, absent:
/// none, the body as the file has it). Nothing to convert.
fn migrate_v39_to_v40(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v39 adds the avatar's face (`face`, absent: 1, the body's own).
/// Nothing to convert.
fn migrate_v38_to_v39(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v38 adds the sheer fabrics (`tulle`, `organza`). Nothing to convert.
fn migrate_v37_to_v38(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v37 adds the avatar's underwear (`underwear`, absent: chosen by the
/// body, charcoal, shown). Nothing to convert.
fn migrate_v36_to_v37(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v36 adds the avatar's hair (`hair`, absent: none, dark brown
/// eyebrows). Nothing to convert.
fn migrate_v35_to_v36(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v35 adds the avatar's skin (`skin`, absent: the dress form). Nothing
/// to convert.
fn migrate_v34_to_v35(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v34 adds the underbust to the body's measurements (spec 29), and so a
/// new name in formulas: a variable named `underbust` is renamed.
fn migrate_v33_to_v34(project: Value) -> Result<Value, FileError> {
    rename_measure_variables(project)
}

/// v33 adds a garment's measured fabric (`measured`, absent: its
/// preset). Nothing to convert.
fn migrate_v32_to_v33(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v32 ranks a template's pieces (`template_piece`, absent: matched in
/// order, as before). Nothing to convert.
fn migrate_v31_to_v32(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v31 adds a garment's own relief (`relief`, absent: its fabric's).
/// Nothing to convert.
fn migrate_v30_to_v31(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v30 marks a project that makes an object rather than a garment worn
/// (`object`, absent: a garment). Nothing to convert.
fn migrate_v29_to_v30(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v29 marks an elastic as a shirring row (`shirring`, absent: not
/// one). Nothing to convert: rows shirred before stay plain elastics on
/// their lines.
fn migrate_v28_to_v29(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v28 adds how the project's photos are taken (`photo`, absent: not
/// set). Nothing to convert.
fn migrate_v27_to_v28(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v27 adds a child's age to the avatar's body and to each size of a
/// range (`age_years`, absent: an adult, no difference). Nothing to
/// convert.
fn migrate_v26_to_v27(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v26 lets a garment be taken out of the drape (`draped`, true when
/// absent). Nothing to convert.
fn migrate_v25_to_v26(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v25 adds quilting to the construction details. Nothing to convert.
fn migrate_v24_to_v25(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v24 adds interfacing to the construction details. Nothing to
/// convert.
fn migrate_v23_to_v24(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v23 adds topstitching to the construction details. Nothing to
/// convert.
fn migrate_v22_to_v23(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v22 adds construction details: elastics (`details`, absent: none).
/// Nothing to convert.
fn migrate_v21_to_v22(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v21 adds constraints on notches and construction lines, and a
/// dimension's name and label place (absent: none, where it is drawn by
/// default). Nothing to convert.
fn migrate_v20_to_v21(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v20 adds the avatar's other measurements (`measures`, absent: all
/// estimated) and with them new names in formulas (`neck`, `arm_length`…,
/// spec 29).
fn migrate_v19_to_v20(project: Value) -> Result<Value, FileError> {
    rename_measure_variables(project)
}

/// A variable named like a body measurement is renamed `my_<name>`
/// (`my_my_<name>`… if that is taken too), and every formula naming it
/// follows.
fn rename_measure_variables(mut project: Value) -> Result<Value, FileError> {
    let p = object(&mut project, "project")?;
    let Some(Value::Object(vars)) = p.get("variables") else {
        return Ok(project);
    };
    let mut renames = Vec::new();
    for name in vars.keys() {
        if crate::Measure::from_name(name).is_some() {
            let mut to = format!("my_{name}");
            while vars.contains_key(&to) || crate::Measure::from_name(&to).is_some() {
                to = format!("my_{to}");
            }
            renames.push((name.clone(), to));
        }
    }
    if renames.is_empty() {
        return Ok(project);
    }
    let rename = |text: &str| {
        renames.iter().fold(text.to_owned(), |t, (from, to)| {
            crate::formula::rename(&t, from, to)
        })
    };
    if let Some(Value::Object(vars)) = p.get_mut("variables") {
        let old = std::mem::take(vars);
        for (name, formula) in old {
            let name = renames
                .iter()
                .find(|(from, _)| *from == name)
                .map_or(name, |(_, to)| to.clone());
            let formula = match formula {
                Value::String(f) => Value::String(rename(&f)),
                other => other,
            };
            vars.insert(name, formula);
        }
    }
    if let Some(Value::Object(constraints)) = p.get_mut("constraints") {
        for c in constraints.values_mut() {
            rename_formulas(c, &rename);
        }
    }
    Ok(project)
}

/// Rename in every `formula` string under `value`.
fn rename_formulas(value: &mut Value, rename: &dyn Fn(&str) -> String) {
    match value {
        Value::Object(map) => {
            for (k, v) in map.iter_mut() {
                match v {
                    Value::String(f) if k == "formula" => *f = rename(f),
                    _ => rename_formulas(v, rename),
                }
            }
        }
        Value::Array(items) => items.iter_mut().for_each(|v| rename_formulas(v, rename)),
        _ => {}
    }
}

/// v19 adds a garment's parametric source pattern (absent: none).
/// Nothing to convert.
fn migrate_v18_to_v19(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v18 adds the avatar's imported body (absent: the built-in one).
/// Nothing to convert.
fn migrate_v17_to_v18(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v17 adds buttons and zippers (absent: none). Nothing to convert.
fn migrate_v16_to_v17(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v16 adds a garment's print and a piece's placement of it (absent: a
/// plain fabric, the print as laid). Nothing to convert.
fn migrate_v15_to_v16(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v15 adds a garment's notes (free text for the tech pack; absent:
/// none). Nothing to convert.
fn migrate_v14_to_v15(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v14 adds a garment's fabric details (weight, width, price; absent:
/// the fabric's usual weight, no width, no price). Nothing to convert.
fn migrate_v13_to_v14(project: Value) -> Result<Value, FileError> {
    Ok(project)
}

/// v13 makes a seam side a path (`edges`, or an internal `line`, maybe
/// only part of it) instead of one whole `edge`, and adds holes to pieces
/// (absent: none) and ease to seams (absent: none).
fn migrate_v12_to_v13(mut project: Value) -> Result<Value, FileError> {
    if let Some(seams) = object(&mut project, "project")?.get_mut("seams") {
        for seam in object(seams, "seams")?.values_mut() {
            for side in ["a", "b"] {
                if let Some(side) = object(seam, "seam")?.get_mut(side) {
                    let side = object(side, "seam side")?;
                    if let Some(edge) = side.remove("edge") {
                        side.insert("edges".into(), Value::Array(vec![edge]));
                    }
                }
            }
        }
    }
    Ok(project)
}

/// v12 adds named variables for formulas (dimensions' formulas are
/// optional fields).
fn migrate_v11_to_v12(mut project: Value) -> Result<Value, FileError> {
    object(&mut project, "project")?.insert("variables".into(), Value::Object(Default::default()));
    Ok(project)
}

/// v11 adds constraints and dimensions, construction lines, and symmetric
/// pieces (absent: drawn whole).
fn migrate_v10_to_v11(mut project: Value) -> Result<Value, FileError> {
    let p = object(&mut project, "project")?;
    p.insert("constraints".into(), Value::Object(Default::default()));
    p.insert("guides".into(), Value::Object(Default::default()));
    Ok(project)
}

/// v10 adds a size range (until then, one size) and points' grades
/// (absent: the same in every size).
fn migrate_v9_to_v10(mut project: Value) -> Result<Value, FileError> {
    object(&mut project, "project")?.insert("grading".into(), Value::Null);
    Ok(project)
}

/// v9 orders the garments in layers (until then, by id: in practice one
/// garment).
fn migrate_v8_to_v9(mut project: Value) -> Result<Value, FileError> {
    if let Some(garments) = object(&mut project, "project")?.get_mut("garments") {
        let garments = object(garments, "garments")?;
        let number = |key: &str| {
            key.rsplit(':')
                .next()
                .and_then(|n| n.parse::<u64>().ok())
                .unwrap_or(u64::MAX)
        };
        let mut keys: Vec<String> = garments.keys().cloned().collect();
        keys.sort_by_key(|k| number(k));
        for (layer, key) in keys.iter().enumerate() {
            if let Some(garment) = garments.get_mut(key) {
                object(garment, "garment")?.insert("layer".into(), Value::from(layer));
            }
        }
    }
    Ok(project)
}

/// v8 lets a placement say which pattern abscissa goes to its angle
/// (until then, the panel's centre).
fn migrate_v7_to_v8(mut project: Value) -> Result<Value, FileError> {
    if let Some(panels) = object(&mut project, "project")?.get_mut("panels") {
        for panel in object(panels, "panels")?.values_mut() {
            if let Some(place) = object(panel, "panel")?.get_mut("placement")
                && let Some(place) = place.as_object_mut()
            {
                place.insert("centre_x_mm".into(), Value::Null);
            }
        }
    }
    Ok(project)
}

/// v7 lets a seam be gathered (until then, none was).
fn migrate_v6_to_v7(mut project: Value) -> Result<Value, FileError> {
    if let Some(seams) = object(&mut project, "project")?.get_mut("seams") {
        for seam in object(seams, "seams")?.values_mut() {
            object(seam, "seam")?.insert("gathered".into(), Value::from(false));
        }
    }
    Ok(project)
}

/// v6 says what each placed panel is wrapped around (until then, the
/// body).
fn migrate_v5_to_v6(mut project: Value) -> Result<Value, FileError> {
    if let Some(panels) = object(&mut project, "project")?.get_mut("panels") {
        for panel in object(panels, "panels")?.values_mut() {
            if let Some(place) = object(panel, "panel")?.get_mut("placement")
                && let Some(place) = place.as_object_mut()
            {
                place.insert("around".into(), Value::from("body"));
            }
        }
    }
    Ok(project)
}

/// v5 adds pins.
fn migrate_v4_to_v5(mut project: Value) -> Result<Value, FileError> {
    object(&mut project, "project")?.insert("pins".into(), Value::Object(Default::default()));
    Ok(project)
}

/// v4 adds seams, panel placements and the garment's fabric.
fn migrate_v3_to_v4(mut project: Value) -> Result<Value, FileError> {
    let root = object(&mut project, "project")?;
    root.insert("seams".into(), Value::Object(Default::default()));
    for (key, field, value) in [
        ("panels", "placement", Value::Null),
        ("garments", "fabric", Value::from("cotton")),
        ("garments", "color", Value::Null),
    ] {
        if let Some(map) = root.get_mut(key) {
            for item in object(map, key)?.values_mut() {
                object(item, key)?.insert(field.into(), value.clone());
            }
        }
    }
    Ok(project)
}

/// v3 adds the project's avatar (body measurements).
fn migrate_v2_to_v3(mut project: Value) -> Result<Value, FileError> {
    object(&mut project, "project")?.insert("avatar".into(), Value::Null);
    Ok(project)
}

/// v2 adds notches, internal lines, seam allowances and mirror links.
fn migrate_v1_to_v2(mut project: Value) -> Result<Value, FileError> {
    let root = object(&mut project, "project")?;
    root.insert("notches".into(), Value::Object(Default::default()));
    root.insert("internal_lines".into(), Value::Object(Default::default()));
    if let Some(panels) = root.get_mut("panels") {
        for panel in object(panels, "panels")?.values_mut() {
            let panel = object(panel, "panel")?;
            panel.insert("seam_allowance_mm".into(), Value::from(0.0));
            panel.insert("mirror_of".into(), Value::Null);
        }
    }
    Ok(project)
}

// Every version below the current one must have a migration.
const _: () = assert!(MIGRATIONS.len() as u32 + 1 == SCHEMA_VERSION);

/// Errors while reading or writing project files.
#[derive(Debug, thiserror::Error)]
pub enum FileError {
    #[error("cannot access {path}: {source}")]
    Io {
        path: PathBuf,
        #[source]
        source: std::io::Error,
    },
    #[error("invalid project JSON: {detail}")]
    Json { detail: String },
    #[error("not a Rustle3D project file")]
    NotAProject,
    #[error("unsupported project schema version {found}")]
    UnsupportedVersion { found: u64 },
    #[error(
        "project schema version {found} is newer than this build supports ({supported}); please update Rustle3D"
    )]
    TooNew { found: u64, supported: u32 },
    #[error("corrupted project: {0}")]
    Corrupted(#[from] IntegrityError),
    #[error("{path} already exists and is not empty")]
    AlreadyExists { path: PathBuf },
}

impl FileError {
    pub(crate) fn io(path: impl Into<PathBuf>, source: std::io::Error) -> Self {
        FileError::Io {
            path: path.into(),
            source,
        }
    }
}

impl Localizable for FileError {
    fn message(&self) -> Message {
        let text = self.to_string();
        match self {
            Self::Io { path, source } => Message::new("file.io", text)
                .arg("path", path.display())
                .arg("detail", source),
            Self::Json { detail } => Message::new("file.json", text).arg("detail", detail),
            Self::NotAProject => Message::new("file.not_a_project", text),
            Self::UnsupportedVersion { found } => {
                Message::new("file.unsupported_version", text).arg("found", found)
            }
            Self::TooNew { found, supported } => Message::new("file.too_new", text)
                .arg("found", found)
                .arg("supported", supported),
            Self::Corrupted(e) => {
                let inner = e.message();
                let mut m = Message::new("file.corrupted", text).arg("reason", inner.code);
                m.args.extend(inner.args);
                m
            }
            Self::AlreadyExists { path } => {
                Message::new("file.already_exists", text).arg("path", path.display())
            }
        }
    }
}

/// A loaded project, with the version it was migrated from (if any).
#[derive(Debug)]
pub struct LoadedProject {
    pub project: Project,
    pub migrated_from: Option<u32>,
}

#[derive(Serialize)]
struct Envelope<'a> {
    format: &'static str,
    schema_version: u32,
    project: &'a Project,
}

/// Serialize to pretty JSON with a stable key order and a trailing newline.
pub fn to_json(project: &Project) -> Result<String, FileError> {
    let envelope = Envelope {
        format: FORMAT,
        schema_version: SCHEMA_VERSION,
        project,
    };
    let mut s = serde_json::to_string_pretty(&envelope).map_err(|e| FileError::Json {
        detail: e.to_string(),
    })?;
    s.push('\n');
    Ok(s)
}

/// Parse, migrate and validate a project file.
pub fn from_json(text: &str) -> Result<LoadedProject, FileError> {
    from_value(serde_json::from_str(text).map_err(|e| FileError::Json {
        detail: e.to_string(),
    })?)
}

/// Migrate and validate a project file already parsed.
pub fn from_value(mut root: Value) -> Result<LoadedProject, FileError> {
    let json_err = |e: serde_json::Error| FileError::Json {
        detail: e.to_string(),
    };
    let obj = root.as_object_mut().ok_or(FileError::NotAProject)?;
    if obj.get("format").and_then(Value::as_str) != Some(FORMAT) {
        return Err(FileError::NotAProject);
    }
    let found = obj
        .get("schema_version")
        .and_then(Value::as_u64)
        .ok_or(FileError::NotAProject)?;
    if found > u64::from(SCHEMA_VERSION) {
        return Err(FileError::TooNew {
            found,
            supported: SCHEMA_VERSION,
        });
    }
    if found == 0 {
        return Err(FileError::UnsupportedVersion { found });
    }
    let mut project = obj.remove("project").ok_or(FileError::NotAProject)?;
    let mut version = found as u32;
    while version < SCHEMA_VERSION {
        let migrate = MIGRATIONS
            .get(version as usize - 1)
            .ok_or(FileError::UnsupportedVersion { found })?;
        project = migrate(project)?;
        version += 1;
    }
    let project: Project = serde_json::from_value(project).map_err(json_err)?;
    project.check_integrity()?;
    Ok(LoadedProject {
        project,
        migrated_from: (found < u64::from(SCHEMA_VERSION)).then_some(found as u32),
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn v20_renames_variables_named_like_a_measurement() {
        let v19 = serde_json::json!({
            "variables": {
                "neck": "38 cm",
                "my_neck": "1 cm",
                "collar": "neck / 2 + my_neck",
            },
            "constraints": { "constraint:1": {
                "kind": "distance", "mm": 190.0, "formula": "neck/2 - 5 mm"
            } },
        });
        let p = &migrate_v19_to_v20(v19).unwrap();
        assert_eq!(p["variables"]["my_my_neck"], "38 cm");
        assert_eq!(p["variables"]["my_neck"], "1 cm");
        assert_eq!(p["variables"]["collar"], "my_my_neck / 2 + my_neck");
        assert!(p["variables"].get("neck").is_none());
        assert_eq!(
            p["constraints"]["constraint:1"]["formula"],
            "my_my_neck/2 - 5 mm"
        );
    }

    #[test]
    fn v34_renames_a_variable_named_underbust() {
        let v33 = serde_json::json!({
            "variables": { "underbust": "75 cm", "band": "underbust + 2 cm" },
        });
        let p = &migrate_v33_to_v34(v33).unwrap();
        assert_eq!(p["variables"]["my_underbust"], "75 cm");
        assert_eq!(p["variables"]["band"], "my_underbust + 2 cm");
    }

    #[test]
    fn round_trip_new_project() {
        let p = Project::new("Skirt");
        let json = to_json(&p).unwrap();
        let back = from_json(&json).unwrap();
        assert_eq!(back.project, p);
        assert_eq!(back.migrated_from, None);
        assert_eq!(to_json(&back.project).unwrap(), json);
    }

    #[test]
    fn refuses_foreign_and_future_files() {
        assert!(matches!(from_json("{}"), Err(FileError::NotAProject)));
        assert!(matches!(from_json("[1,2]"), Err(FileError::NotAProject)));
        assert!(matches!(from_json("not json"), Err(FileError::Json { .. })));
        let future = r#"{"format":"rustle3d.project","schema_version":999,"project":{}}"#;
        assert!(matches!(
            from_json(future),
            Err(FileError::TooNew { found: 999, .. })
        ));
        let zero = r#"{"format":"rustle3d.project","schema_version":0,"project":{}}"#;
        assert!(matches!(
            from_json(zero),
            Err(FileError::UnsupportedVersion { .. })
        ));
    }

    #[test]
    fn refuses_corrupted_project() {
        let p = Project::new("x");
        let json = to_json(&p)
            .unwrap()
            .replace("\"next_id\": 2", "\"next_id\": 1");
        assert!(matches!(from_json(&json), Err(FileError::Corrupted(_))));
    }

    #[test]
    fn error_messages_are_structured() {
        let m = FileError::TooNew {
            found: 9,
            supported: 1,
        }
        .message();
        assert_eq!(m.code, "file.too_new");
        assert_eq!(m.args.get("found").map(String::as_str), Some("9"));
    }
}
