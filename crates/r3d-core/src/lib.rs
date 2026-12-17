//! Document model for Rustle3D.
//!
//! Projects, garments, panels, points and edges, with stable typed IDs and
//! versioned JSON serialization (schema version + migrations). No GUI, no
//! GPU, no simulation.
//!
//! The document can only be modified through an [`edit::Transaction`], which
//! records every entity change so that undo/redo is generic and cannot drift
//! from what a command actually did. See `docs/architecture.md` §3–4.

pub mod body;
pub mod constraints;
pub mod detail;
pub mod edit;
pub mod face;
pub mod file;
pub mod formula;
pub mod grading;
pub mod hair;
pub mod id;
pub mod imported;
pub mod integrity;
pub mod measure;
pub mod measured;
pub mod message;
pub mod model;
pub mod object;
pub mod photo;
pub mod pose;
pub mod print;
pub mod project_dir;
pub mod relief;
pub mod remap;
pub mod seam;
pub mod skin;
pub mod trim;
pub mod underwear;

pub use body::{Measure, MeasureGroup, MeasureValue, Measures};
pub use detail::{
    Detail, Elastic, Interfacing, InterfacingArea, InterfacingFabric, InterfacingWeight,
    QuiltPattern, Quilting, Thread, Topstitch,
};
pub use edit::{ChangeSet, Transaction};
pub use face::Face;
pub use hair::{Hair, HairColour, HairGroup, Hairstyle};
pub use id::DetailId;
pub use id::{
    AnyId, ButtonId, ConstraintId, EdgeId, GarmentId, GuideId, InternalLineId, NotchId, PanelId,
    PinId, PointId, SeamId, ZipperId,
};
pub use imported::{AvatarMesh, BodyPoint, UpAxis};
pub use measured::{
    Cantilever, FabricFit, FabricMeasurements, Load, MeasuredFabric, StripTest, Weighed,
};
pub use message::{Localizable, Message};
pub use model::{
    Along, Around, Avatar, Body, Constraint, DisplayUnit, Edge, EdgeCurve, EdgeEnd, Fabric,
    FabricDetails, FabricLook, Garment, Grading, Guide, InternalLine, MirrorLink, Notch, Panel,
    PathSegment, PatternSource, Pin, Placement, Point, Project, Seam, SeamSide, Size, SourcePiece,
    Symmetry, TemplateRef,
};
pub use object::ObjectSetup;
pub use photo::{PhotoCamera, PhotoLight, PhotoSetup};
pub use pose::{AvatarPose, PoseAngle, PosePreset};
pub use print::{BuiltinPrint, Print, PrintPlacement, PrintSource, Texture, UvFrame};
pub use relief::{Relief, ReliefImages, ReliefSource, Weave};
pub use remap::Remap;
pub use skin::Skin;
pub use trim::{Button, Buttonhole, Zipper};
pub use underwear::{Underwear, UnderwearBottom, UnderwearColour, UnderwearTop};
