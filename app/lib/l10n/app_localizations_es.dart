// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class LEs extends L {
  LEs([String locale = 'es']) : super(locale);

  @override
  String get languageTooltip => 'Idioma';

  @override
  String get themeLight => 'Tema claro';

  @override
  String get themeDark => 'Tema oscuro';

  @override
  String get cancel => 'Cancelar';

  @override
  String get create => 'Crear';

  @override
  String get save => 'Guardar';

  @override
  String get apply => 'Aplicar';

  @override
  String get delete => 'Eliminar';

  @override
  String get next => 'Siguiente';

  @override
  String get skip => 'Omitir';

  @override
  String get start => 'Empezar';

  @override
  String get gotIt => 'Entendido';

  @override
  String get cm => 'cm';

  @override
  String get keyCtrl => 'Ctrl';

  @override
  String get keyAlt => 'Alt';

  @override
  String get keyShift => 'Mayús';

  @override
  String get keyDelete => 'Supr';

  @override
  String get startTitle => '¿Qué vas a crear?';

  @override
  String get templateTShirt => 'Camiseta';

  @override
  String get templateTShirtBlurb =>
      'Delantero, espalda y mangas cortas, en punto.';

  @override
  String get templateShirt => 'Camisa';

  @override
  String get templateShirtBlurb => 'Mangas largas con puños y cuello mao.';

  @override
  String get templateTrousers => 'Pantalón';

  @override
  String get templateTrousersBlurb =>
      'Perneras rectas de la cintura al tobillo.';

  @override
  String get templateHoodie => 'Sudadera con capucha';

  @override
  String get templateHoodieBlurb =>
      'Punto, mangas largas, capucha, fruncida en puños y bajo.';

  @override
  String get templateJoggers => 'Jogger';

  @override
  String get templateJoggersBlurb =>
      'Punto, sin cierre: cintura y tobillos elásticos.';

  @override
  String get templateLeggings => 'Leggings';

  @override
  String get templateLeggingsBlurb =>
      'De punto, ajustados: se estiran sobre las piernas, hasta los tobillos.';

  @override
  String get templateDress => 'Vestido';

  @override
  String get templateDressBlurb =>
      'Sin mangas, ligeramente entallado, hasta la rodilla.';

  @override
  String get templateStraightSkirt => 'Falda recta';

  @override
  String get templateStraightSkirtBlurb =>
      'Ceñida a la cadera, de la cintura a la rodilla.';

  @override
  String get templateALineSkirt => 'Falda en A';

  @override
  String get templateALineSkirtBlurb =>
      'Se abre suavemente de la cadera al bajo.';

  @override
  String get templateCircleSkirt => 'Falda de vuelo';

  @override
  String get templateCircleSkirtBlurb =>
      'Dos semicírculos en una cinturilla: cae en pliegues.';

  @override
  String get templateToteBag => 'Bolsa tote';

  @override
  String get templateToteBagBlurb =>
      'Dos piezas y cuatro costuras: el comienzo más fácil.';

  @override
  String get sectionNew => 'Nuevo';

  @override
  String get openFromDisk => 'Abrir…';

  @override
  String get open => 'Abrir';

  @override
  String allProjectsCount(int count) {
    return 'Todos los proyectos ($count)';
  }

  @override
  String get projectsFolder => 'Carpeta de proyectos';

  @override
  String get importProject => 'Importar proyecto…';

  @override
  String get importProjectTip =>
      'Añade un proyecto que te enviaron como archivo de proyecto Rustle3D (.r3dz)';

  @override
  String get projectFiles => 'Proyectos Rustle3D (.r3dz)';

  @override
  String get projectOptions => 'Opciones del proyecto';

  @override
  String get renameProject => 'Renombrar…';

  @override
  String get exportProject => 'Exportar como .r3dz…';

  @override
  String get deleteProject => 'Eliminar…';

  @override
  String get renameProjectTitle => 'Renombrar el proyecto';

  @override
  String get rename => 'Renombrar';

  @override
  String deleteProjectTitle(String name) {
    return '¿Eliminar “$name”?';
  }

  @override
  String get deleteProjectBody =>
      'La carpeta del proyecto y todo su contenido (patrón, cuerpo, exportaciones) se eliminarán de este equipo. No se puede deshacer.';

  @override
  String get deleteProjectConfirm =>
      'Entiendo que este proyecto se eliminará para siempre';

  @override
  String projectDeleted(String name) {
    return '“$name” eliminado.';
  }

  @override
  String projectExported(String name, String file) {
    return '“$name” exportado a $file.';
  }

  @override
  String appVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get updatesLink => 'Actualizaciones y novedades en app.rustle3d.com';

  @override
  String get supportLink => 'Apoyar Rustle3D';

  @override
  String get supportTitle => 'Rustle3D es libre y de código abierto';

  @override
  String get supportText =>
      'Si te resulta útil, una donación ayuda a cubrir sus costes: alojamiento, equipos de prueba y tiempo de desarrollo. Con o sin donación, todo sigue siendo gratuito.';

  @override
  String get supportDonate => 'Donar';

  @override
  String get supportLater => 'Ahora no';

  @override
  String get supportTurnOff => 'No volver a mostrar';

  @override
  String updateTitle(String version) {
    return 'Rustle3D $version está disponible';
  }

  @override
  String get updateText =>
      'Descárgalo de app.rustle3d.com e instálalo sobre esta versión: tus proyectos se conservan.';

  @override
  String get updateDownload => 'Descargar';

  @override
  String get updateSkip => 'Omitir esta versión';

  @override
  String get updatesTitle => 'Actualizaciones';

  @override
  String get updateAuto => 'Buscar actualizaciones una vez al día';

  @override
  String get updateAutoHint =>
      'La app pide a app.rustle3d.com el número de la última versión, enviando solo su propia versión y su sistema. Nunca descarga ni instala nada por sí misma.';

  @override
  String get updateCheckNow => 'Buscar ahora';

  @override
  String get updateLatest => 'Tienes la última versión.';

  @override
  String get updateFailed =>
      'No se pudo conectar con app.rustle3d.com. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get updateCheck => 'Buscar actualizaciones';

  @override
  String cannotOpen(String target) {
    return 'No se pudo abrir $target.';
  }

  @override
  String get blankProject => 'Proyecto en blanco';

  @override
  String get blankProjectBlurb => 'Dibuja tus propias piezas.';

  @override
  String get untitled => 'Sin título';

  @override
  String get recent => 'Recientes';

  @override
  String get recentEmpty =>
      'Tus proyectos aparecerán aquí. Se guardan mientras trabajas, en Documentos › Rustle3D.';

  @override
  String get agoJustNow => 'ahora mismo';

  @override
  String agoMinutes(int count) {
    return 'hace $count min';
  }

  @override
  String agoHours(int count) {
    return 'hace $count h';
  }

  @override
  String get agoYesterday => 'ayer';

  @override
  String agoDays(int count) {
    return 'hace $count días';
  }

  @override
  String newGarmentTitle(String garment) {
    return 'Nuevo: $garment';
  }

  @override
  String get fieldName => 'Nombre';

  @override
  String get fieldBody => 'Cuerpo';

  @override
  String sizeMustBeNumber(String size, String unit) {
    return '$size debe ser un número de $unit.';
  }

  @override
  String sizeMustBePositive(String size, String unit) {
    return '$size debe ser un número positivo de $unit.';
  }

  @override
  String get sizeChest => 'Pecho';

  @override
  String get sizeChestHint => 'Por la parte más ancha del pecho';

  @override
  String get sizeWaist => 'Cintura';

  @override
  String get sizeWaistHint => 'Por la parte más estrecha';

  @override
  String get sizeHips => 'Cadera';

  @override
  String get sizeHipsHint => 'Por la parte más ancha';

  @override
  String get sizeLength => 'Largo';

  @override
  String get sizeLengthHint =>
      'Del cuello al bajo en partes de arriba, de la cintura al bajo en faldas, alto de una bolsa';

  @override
  String get sizeSleeve => 'Manga';

  @override
  String get sizeSleeveHint => 'Desde lo alto del hombro';

  @override
  String get sizeWidth => 'Ancho';

  @override
  String get sizeWidthHint => 'De lado a lado de la bolsa';

  @override
  String get sizeEase => 'Holgura';

  @override
  String get sizeEaseHint =>
      'Espacio añadido al cuerpo; por debajo de 0, cortado más pequeño que el cuerpo para estirarse sobre él';

  @override
  String get pieceFront => 'Delantero';

  @override
  String get pieceBack => 'Espalda';

  @override
  String get pieceBackLeft => 'Espalda izquierda';

  @override
  String get pieceBackRight => 'Espalda derecha';

  @override
  String get pieceSleeveLeft => 'Manga izquierda';

  @override
  String get pieceSleeveRight => 'Manga derecha';

  @override
  String pieceNew(int number) {
    return 'Pieza $number';
  }

  @override
  String pieceMirror(String name) {
    return '$name (reflejo)';
  }

  @override
  String get body => 'Cuerpo';

  @override
  String get bodySubtitle =>
      'El cuerpo 3D se ajusta a estas medidas. Empieza por una talla y luego ajusta.';

  @override
  String get bodyPreset => 'Predefinido';

  @override
  String presetWomen(String size) {
    return 'Mujer $size';
  }

  @override
  String presetMen(String size) {
    return 'Hombre $size';
  }

  @override
  String get bodyFeminine => 'Cuerpo femenino';

  @override
  String get bodyMasculine => 'Cuerpo masculino';

  @override
  String get measHeight => 'Estatura';

  @override
  String get measBust => 'Busto / pecho';

  @override
  String measBetween(String measure, String min, String max, String unit) {
    return '$measure debe estar entre $min y $max $unit.';
  }

  @override
  String get presetName => 'Nombre';

  @override
  String get saveAsPreset => 'Guardar como predefinido';

  @override
  String get deletePreset => 'Eliminar predefinido';

  @override
  String fittedBody(String height, String bust, String waist, String hips) {
    return 'Cuerpo ajustado: estatura $height · busto $bust · cintura $waist · cadera $hips';
  }

  @override
  String get bodyMore => 'Más medidas';

  @override
  String get bodyMoreHint =>
      'Estimadas a partir de las cuatro de arriba hasta que escribas las tuyas.';

  @override
  String get bodyTorso => 'Torso';

  @override
  String get bodyArms => 'Brazos';

  @override
  String get bodyLegs => 'Piernas';

  @override
  String get measEstimated => 'estimada';

  @override
  String get measReset => 'Volver a la estimación';

  @override
  String get measNeck => 'Cuello';

  @override
  String get measNeckHint => 'Alrededor de la base del cuello';

  @override
  String get measShoulderWidth => 'Ancho de hombros';

  @override
  String get measShoulderWidthHint =>
      'En recto por la espalda, de punta a punta de hombro';

  @override
  String get measShoulderLength => 'Largo de hombro';

  @override
  String get measShoulderLengthHint =>
      'Del lado del cuello a la punta del hombro';

  @override
  String get measUnderbust => 'Contorno bajo pecho';

  @override
  String get measUnderbustHint => 'Alrededor del tórax, justo debajo del pecho';

  @override
  String get measBackWaistLength => 'Talle espalda';

  @override
  String get measBackWaistLengthHint =>
      'De la nuca por la columna hasta la cintura';

  @override
  String get measFrontWaistLength => 'Talle delantero';

  @override
  String get measFrontWaistLengthHint =>
      'Del lado del cuello, sobre el busto, hasta la cintura';

  @override
  String get measWaistHeight => 'Altura de cintura';

  @override
  String get measWaistHeightHint => 'De la cintura al suelo';

  @override
  String get measHipHeight => 'Altura de cadera';

  @override
  String get measHipHeightHint => 'De la parte más ancha de la cadera al suelo';

  @override
  String get measCrotchDepth => 'Altura de tiro';

  @override
  String get measCrotchDepthHint =>
      'De la cintura a la entrepierna (sentado: hasta la silla)';

  @override
  String get measArmLength => 'Largo de brazo';

  @override
  String get measArmLengthHint =>
      'De la punta del hombro, por el codo doblado, al hueso de la muñeca';

  @override
  String get measUpperArm => 'Contorno de brazo';

  @override
  String get measUpperArmHint => 'Alrededor del brazo por su parte más ancha';

  @override
  String get measWrist => 'Muñeca';

  @override
  String get measWristHint => 'Alrededor de la muñeca';

  @override
  String get measInsideLeg => 'Entrepierna';

  @override
  String get measInsideLegHint =>
      'De la entrepierna al suelo por el interior de la pierna';

  @override
  String get measThigh => 'Muslo';

  @override
  String get measThighHint =>
      'Alrededor del muslo por su parte más ancha, justo bajo la entrepierna';

  @override
  String get measKnee => 'Rodilla';

  @override
  String get measKneeHint => 'Alrededor de la rodilla';

  @override
  String get measAnkle => 'Tobillo';

  @override
  String get measAnkleHint => 'Justo encima del hueso del tobillo';

  @override
  String measAvatarReaches(String value) {
    return 'El avatar mide $value: su cuerpo no puede ir más allá.';
  }

  @override
  String get bodyAppearance => 'Apariencia';

  @override
  String get bodyAppearanceHint =>
      'Elige un tono de piel para dar al cuerpo pelo y ropa interior: el maniquí gris no tiene.';

  @override
  String get bodySkin => 'Piel';

  @override
  String get skinMannequin => 'Maniquí';

  @override
  String get skinLight => 'Clara';

  @override
  String get skinMedium => 'Media';

  @override
  String get skinTan => 'Trigueña';

  @override
  String get skinBrown => 'Morena';

  @override
  String get skinDark => 'Oscura';

  @override
  String get bodyHair => 'Pelo';

  @override
  String get bodyFace => 'Cara';

  @override
  String faceName(int n) {
    return 'Cara $n';
  }

  @override
  String get hairNone => 'Ninguno';

  @override
  String hairBob(int n) {
    return 'Bob $n';
  }

  @override
  String hairLong(int n) {
    return 'Largo $n';
  }

  @override
  String hairShort(int n) {
    return 'Corto $n';
  }

  @override
  String hairTied(int n) {
    return 'Recogido $n';
  }

  @override
  String get hairGroupShort => 'Cortos';

  @override
  String get hairGroupBob => 'Bob';

  @override
  String get hairGroupLong => 'Largos';

  @override
  String get hairGroupTied => 'Recogidos';

  @override
  String get hairBlack => 'Negro';

  @override
  String get hairDarkBrown => 'Castaño oscuro';

  @override
  String get hairBrown => 'Castaño';

  @override
  String get hairAuburn => 'Caoba';

  @override
  String get hairBlonde => 'Rubio';

  @override
  String get hairGrey => 'Gris';

  @override
  String get bodyUnderwear => 'Ropa interior';

  @override
  String get underwearTop => 'Arriba';

  @override
  String get underwearBottom => 'Abajo';

  @override
  String get underwearAuto => 'Según el cuerpo';

  @override
  String get underwearNone => 'Ninguno';

  @override
  String get underwearBra => 'Sujetador';

  @override
  String get underwearBriefs => 'Braga';

  @override
  String get underwearBoxers => 'Bóxer';

  @override
  String get underwearCharcoal => 'Antracita';

  @override
  String get underwearBlack => 'Negro';

  @override
  String get underwearWhite => 'Blanco';

  @override
  String get underwearBeige => 'Beige';

  @override
  String get underwearNavy => 'Marino';

  @override
  String get underwearRose => 'Rosa';

  @override
  String get underwearShow => 'Mostrar la ropa interior';

  @override
  String get underwearHide => 'Ocultar la ropa interior';

  @override
  String get bodyCup => 'Copa';

  @override
  String bodyCupHint(String length) {
    return 'Pecho − bajo pecho: $length';
  }

  @override
  String get allProjects => 'Todos los proyectos';

  @override
  String get export => 'Exportar';

  @override
  String get importPattern => 'Importar';

  @override
  String get importTip =>
      'Importa un patrón dibujado en otro programa (DXF-AAMA, DXF, SVG, PDF, Seamly2D, Valentina o GarmentCode), o un archivo de medidas de Seamly2D o Valentina';

  @override
  String importUnsupported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tipos de paso de trazado aún no son compatibles: las piezas que los usan se omitieron.',
      one: '1 tipo de paso de trazado aún no es compatible: las piezas que lo usan se omitieron.',
    );
    return '$_temp0';
  }

  @override
  String get measurementsImported => 'El avatar toma las medidas del archivo.';

  @override
  String garmentSource(String file) {
    return 'Trazado desde $file';
  }

  @override
  String get garmentRedraft => 'Volver a trazar para el avatar';

  @override
  String get garmentRedraftTip =>
      'Ejecuta el patrón de nuevo con las medidas del avatar; tus cambios en las piezas se conservan';

  @override
  String get busyRedraft => 'Volviendo a trazar el patrón';

  @override
  String get importFiles => 'Patrones';

  @override
  String imported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piezas importadas',
      one: '1 pieza importada',
    );
    return '$_temp0.';
  }

  @override
  String importIgnored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count formas no formaban parte de ninguna pieza.',
      one: '1 forma no formaba parte de ninguna pieza.',
    );
    return '$_temp0';
  }

  @override
  String get importUnitsTitle => '¿En qué unidad se dibujó?';

  @override
  String get importUnitsBody =>
      'El archivo no indica su escala, así que las piezas pueden tener un tamaño incorrecto. Elige la unidad en que se dibujó, o déjalas como están.';

  @override
  String get importKeep => 'Dejar como está';

  @override
  String get unitMm => 'Milímetros';

  @override
  String get unitCm => 'Centímetros';

  @override
  String get unitIn => 'Pulgadas';

  @override
  String get unitPt => 'Puntos (1/72 pulgada)';

  @override
  String get unitPx => 'Píxeles (1/96 pulgada)';

  @override
  String get agents => 'Agentes';

  @override
  String get agentsWaiting => 'Agentes: esperando';

  @override
  String get agentConnected => 'Agente conectado';

  @override
  String get agentsTip =>
      'Agentes de IA: deja que uno edite este proyecto en directo';

  @override
  String get allowAgents => 'Permitir agentes de IA';

  @override
  String get agentsTitle => 'Conectar un agente de IA';

  @override
  String get agentsIntro =>
      'Un agente de IA (un asistente que ejecuta herramientas) puede editar este proyecto en directo: trazar piezas, coser, drapear, ver el resultado. Se comunica con Rustle3D por MCP; los pasos de abajo llevan un minuto, una sola vez.';

  @override
  String get agentsStepAllow => 'Permitir agentes';

  @override
  String get agentsStepAdd => 'Añadir Rustle3D a tu agente';

  @override
  String get agentsAddHint =>
      'Añade este servidor a los servidores MCP de tu agente y reinicia el agente. Ejecuta r3d, la herramienta de línea de comandos instalada con la app.';

  @override
  String get agentsJsonHint =>
      'La mayoría de los asistentes de escritorio leen esto en su archivo de configuración MCP; combínalo con el \"mcpServers\" del archivo.';

  @override
  String get agentsExtensionHint =>
      'Un archivo de extensión para Claude Desktop y otros asistentes que instalan paquetes MCP (.mcpb): guárdalo y ábrelo, o suéltalo en Ajustes > Extensiones del asistente. Ejecuta r3d desde donde está instalada la app, así que sigue funcionando tras una actualización; si mueves la app, guárdalo de nuevo.';

  @override
  String get agentsSaveExtension => 'Guardar rustle3d.mcpb…';

  @override
  String agentsExtensionSaved(String path) {
    return 'Guardado: $path. Ábrelo para instalarlo en tu asistente.';
  }

  @override
  String get agentsCopy => 'Copiar';

  @override
  String get agentsNoR3d =>
      'No se encontró r3d junto a la app (¿una compilación desde el código fuente?): compílalo con cargo build -p r3d-cli y pon su ruta completa en lugar de r3d.';

  @override
  String get agentsStepAsk => 'Pídeselo a tu agente';

  @override
  String get agentsAskHint =>
      'Por ejemplo: \"Mira mi proyecto en Rustle3D y alarga las mangas 3 cm.\" Cada cambio aparece aquí al instante y se puede deshacer.';

  @override
  String get agentsStateOff => 'Los agentes no están permitidos';

  @override
  String get agentsStateWaiting => 'Esperando a un agente…';

  @override
  String get agentSimulating => 'El agente está simulando la prenda';

  @override
  String get agentPhoto => 'El agente está haciendo una foto';

  @override
  String get agentLooking => 'El agente está mirando la prenda';

  @override
  String get agentExporting => 'El agente está exportando';

  @override
  String get agentWorking => 'El agente está trabajando';

  @override
  String get disconnectAgent => 'Desconectar el agente';

  @override
  String get exportSvg => 'SVG a 1:1';

  @override
  String get exportSectionShare => 'COMPARTIR EL PATRÓN';

  @override
  String get exportSectionPattern => 'IMPRIMIR O CORTAR';

  @override
  String get exportSection3d => 'PRENDA EN 3D';

  @override
  String get exportSectionProduction => 'PRODUCCIÓN';

  @override
  String get exportPatternFile => 'Patrón Rustle3D (.r3dp)…';

  @override
  String get exportPatternFileTitle => 'Exportar como patrón Rustle3D';

  @override
  String get exportPatternFileGarment => 'Prenda';

  @override
  String get exportPdfA4 => 'PDF en páginas A4';

  @override
  String get exportPdfSingle => 'PDF en una página';

  @override
  String get exportDxf => 'DXF-AAMA (software de patronaje)';

  @override
  String exported(String file) {
    return '$file exportado.';
  }

  @override
  String get learn => 'Aprender';

  @override
  String get undoTip => 'Deshacer  ⌘Z';

  @override
  String get redoTip => 'Rehacer  ⇧⌘Z';

  @override
  String get tourPatternTitle => 'Tu patrón';

  @override
  String get tourPatternText =>
      'Las piezas planas, a tamaño real. Arrastra una esquina o un borde para cambiar su forma; **R** añade una pieza.';

  @override
  String get tourGarmentTitle => 'La prenda sobre el cuerpo';

  @override
  String get tourGarmentText =>
      '**Simular** la drapea. Arrastra para girar; **⇧-arrastra** un bajo o una costura para cambiar el patrón desde aquí.';

  @override
  String get tourHelpTitle => 'La ayuda siempre está aquí';

  @override
  String get tourHelpText =>
      '**Aprender** tiene guías breves y muestra dónde está cada cosa; **Cuerpo** cambia las medidas. **⌘Z** deshace cualquier cosa.';

  @override
  String get toolSelect => 'Seleccionar';

  @override
  String get toolSelectHint =>
      'Haz clic en una pieza; arrástrala para moverla, las esquinas de su marco para escalarla, el tirador redondo de encima para girarla (⇧: pasos de 15°, o escalar en ambos sentidos a la vez); arrastra una esquina o un borde para cambiar su forma';

  @override
  String get toolRectangle => 'Rectángulo';

  @override
  String get toolRectangleHint => 'Añadir una pieza rectangular';

  @override
  String get toolLine => 'Línea';

  @override
  String get toolLineHint =>
      'Dibuja una pieza de bordes rectos: haz clic en las esquinas, arrastra desde la última para un arco';

  @override
  String get toolCurve => 'Curva';

  @override
  String get toolCurveHint =>
      'Dibuja una pieza: clic para una esquina, arrastra para un punto suave';

  @override
  String get toolEditCurve => 'Editar curvas';

  @override
  String get toolEditCurveHint =>
      'Curva un borde, enderézalo o añádele un punto';

  @override
  String get toolBend => 'Curvar';

  @override
  String get toolBendHint =>
      'Haz clic en un borde y arrastra sus tiradores para curvarlo';

  @override
  String get toolStraighten => 'Enderezar';

  @override
  String get toolStraightenHint =>
      'Haz clic en un borde curvo para hacerlo recto';

  @override
  String get toolAddPoint => 'Añadir punto';

  @override
  String get toolAddPointHint => 'Haz clic en el borde donde va el nuevo punto';

  @override
  String get toolCut => 'Cortar';

  @override
  String get toolCutHint =>
      'Traza una línea a través de una pieza: se convierte en dos piezas cosidas entre sí';

  @override
  String get toolDraw => 'Dibujar';

  @override
  String get toolDrawHint =>
      'Arrastra sobre una pieza, en el patrón o en la prenda 3D: la línea va al patrón';

  @override
  String get toolNotch => 'Piquete';

  @override
  String get toolNotchHint => 'Haz clic en el borde donde va el piquete';

  @override
  String get toolSew => 'Coser';

  @override
  String get toolSewHint =>
      'Haz clic en dos bordes o líneas del patrón; arrastra a lo largo de uno para coser solo una parte';

  @override
  String get viewPattern => 'Patrón';

  @override
  String get view3d => '3D';

  @override
  String get hintLine =>
      'Línea: clic en las esquinas, arrastra desde la última para un arco · Tab: longitud exacta · Retroceso: un punto menos · primer punto o Intro: cerrar';

  @override
  String get hintCurve =>
      'Curva: clic para una esquina, arrastra para un punto suave · Tab: longitud exacta · Retroceso: un punto menos · primer punto o Intro: cerrar';

  @override
  String get snapClose => 'Cerrar';

  @override
  String get nextPointLength => 'Longitud';

  @override
  String get nextPointAngle => 'Ángulo';

  @override
  String get hintBend =>
      'Curvar: haz clic en un borde y arrastra sus tiradores · V para terminar';

  @override
  String get hintStraighten =>
      'Enderezar: haz clic en un borde curvo · V para terminar';

  @override
  String get hintAddPoint =>
      'Añadir punto: haz clic en el borde donde va el punto · V para terminar';

  @override
  String get hintCut =>
      'Cortar: haz clic a través de una pieza, arrastra para una curva, de fuera a fuera; Intro corta · Esc cancela · V para terminar';

  @override
  String get hintNotch =>
      'Piquete: haz clic en el borde donde va el piquete · V para terminar';

  @override
  String get toastPieceAdded => 'Pieza añadida.';

  @override
  String get toastNotchAdded => 'Piquete añadido.';

  @override
  String get toastCut => 'Cortada en dos piezas, cosidas entre sí.';

  @override
  String get toastPointAdded => 'Punto añadido.';

  @override
  String get distance => 'Distancia';

  @override
  String get pointPicked =>
      'Esquina elegida. ⌘-clic en otra esquina para medir la distancia entre ambas.';

  @override
  String get pointsPicked =>
      'Entre las dos esquinas. La segunda se mueve a lo largo de la línea.';

  @override
  String get straighten => 'Enderezar';

  @override
  String get hintSewFirst =>
      'Coser: haz clic en un borde o una línea, o arrastra a lo largo para coser una parte · ⌘-clic en bordes consecutivos para coserlos como un solo lado · V para terminar';

  @override
  String get hintSewSecond =>
      'Coser: ahora el lado al que coserlo: haz clic, arrastra a lo largo de una parte o ⌘-clic en varios bordes · Esc vuelve a empezar';

  @override
  String get hintSewRun =>
      'Coser: ⌘-clic en los bordes siguientes y luego clic en el último o Intro · Esc vuelve a empezar';

  @override
  String get hintDraw =>
      'Dibujar: arrastra sobre la prenda 3D; la línea va al patrón · V para terminar';

  @override
  String get hintIdle =>
      'Patrón: arrastra una esquina o un borde, clic en un borde para ver su largo · 3D: arrastra para tirar de la tela · ⇧-arrastra un bajo o una costura · ⌘-arrastra para mover una pieza · ⌥-clic para fijar';

  @override
  String get hintSelection =>
      'Ajusta la selección en el inspector · ⌫ elimina · ⌘Z deshace';

  @override
  String statsSim(int points, String backend, String stepMs, String time) {
    return 'Tela $points puntos · $backend paso $stepMs ms · $time s · ';
  }

  @override
  String statsRender(String boardMs, String garmentMs, String fps) {
    return 'Render Rust · patrón $boardMs ms · 3D $garmentMs ms · $fps fps';
  }

  @override
  String get toastSewn =>
      'Cosido. Inviértelo en el inspector si parece torcido.';

  @override
  String get toastPinned => 'Fijado. Quítalo en el inspector.';

  @override
  String get toastLineAdded => 'Línea añadida al patrón.';

  @override
  String deleteTitle(String name) {
    return '¿Eliminar “$name”?';
  }

  @override
  String get deleteUndo => 'Puedes deshacerlo con ⌘Z.';

  @override
  String get camFront => 'Frente';

  @override
  String get camSide => 'Perfil';

  @override
  String get camBack => 'Espalda';

  @override
  String get camFrontTip => 'Vista de frente  1';

  @override
  String get camSideTip => 'Vista de perfil  2';

  @override
  String get camBackTip => 'Vista de espalda  3';

  @override
  String get camThreeQuarterTip => 'Vista de tres cuartos  4';

  @override
  String get simulate => 'Simular';

  @override
  String get pause => 'Pausa';

  @override
  String get simulateTip => 'Drapear la prenda  Espacio';

  @override
  String get pauseTip => 'Pausa  Espacio';

  @override
  String get restartTip => 'Empezar de nuevo desde el patrón';

  @override
  String get untangleTip => 'Desenredar: liberar la tela atrapada en sí misma';

  @override
  String get motionTip => 'Hacer que el avatar se mueva';

  @override
  String get motionStill => 'Quieto';

  @override
  String get motionWalk => 'Caminar';

  @override
  String get motionIdle => 'De pie, relajado';

  @override
  String get motionTurn => 'Girar';

  @override
  String get motionRaiseArms => 'Levantar brazos';

  @override
  String get maximizeViewTip => 'Usar el espacio de ambas vistas  M';

  @override
  String get restoreViewsTip => 'Volver a mostrar ambas vistas  M';

  @override
  String get frameBodyTip => 'Volver a encuadrar el cuerpo';

  @override
  String get fitBoardTip => 'Mostrar todas las piezas';

  @override
  String get arrangeBoardTip => 'Ordenar las piezas';

  @override
  String get showSeamNumbersTip => 'Mostrar los números de las costuras';

  @override
  String get hideSeamNumbersTip => 'Ocultar los números de las costuras';

  @override
  String get garmentFold => 'Plegar';

  @override
  String get garmentUnfold => 'Desplegar';

  @override
  String get arrangeSquare => 'En un cuadrado';

  @override
  String get arrangeWindow => 'Con la forma de la ventana';

  @override
  String get arrangeA4Portrait => 'Con forma de página A4, vertical';

  @override
  String get arrangeA4Landscape => 'Con forma de página A4, horizontal';

  @override
  String get inspector => 'Inspector';

  @override
  String get selectPanel => 'Selecciona una pieza';

  @override
  String selectPanelHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piezas',
      one: '1 pieza',
    );
    return 'Haz clic en una pieza del patrón o de la prenda para ajustarla aquí. $_temp0 en este proyecto.';
  }

  @override
  String get arrange => 'Colocar alrededor del cuerpo';

  @override
  String get arrangeHint =>
      'Coloca todas las piezas alrededor del cuerpo en el orden de las costuras, a la altura de la cintura.';

  @override
  String get pins => 'Alfileres';

  @override
  String get pinsEmpty => '⌥-clic en la tela en 3D para fijarla en su sitio.';

  @override
  String get pinsAdd => '⌥-clic en la tela en 3D para añadir uno.';

  @override
  String get removePin => 'Quitar este alfiler';

  @override
  String get wholeGarment => 'Toda la prenda';

  @override
  String piecesSelected(int count) {
    return '$count piezas seleccionadas. Haz clic en una pieza del patrón para editarla.';
  }

  @override
  String get piece => 'Pieza';

  @override
  String get renamePiece => 'Renombrar la pieza (o doble clic en su nombre)';

  @override
  String get renamePieceOk => 'Renombrar (Intro)';

  @override
  String get mirrorCopy => 'Copia reflejada — sigue a su original';

  @override
  String get unlink => 'Desvincular';

  @override
  String get area => 'Área';

  @override
  String get perimeter => 'Perímetro';

  @override
  String get seamAllowance => 'Margen de costura';

  @override
  String get grainline => 'Hilo';

  @override
  String get mirror => 'Reflejar';

  @override
  String get onTheBody => 'En el cuerpo';

  @override
  String get notSimulated => 'Aún sin simular: colócala para verla en 3D.';

  @override
  String get placeOnBody => 'Colocar en el cuerpo';

  @override
  String get aroundBody => 'Cuerpo';

  @override
  String get aroundLeftArm => 'Brazo izquierdo';

  @override
  String get aroundRightArm => 'Brazo derecho';

  @override
  String get aroundLeftLeg => 'Pierna izquierda';

  @override
  String get aroundRightLeg => 'Pierna derecha';

  @override
  String get aroundFlat => 'Plana';

  @override
  String get aroundAngle => 'Alrededor (0 = frente)';

  @override
  String get aroundArmAngle => 'Alrededor del brazo (0 = fuera)';

  @override
  String get topHeight => 'Altura superior';

  @override
  String get fabric => 'Tela';

  @override
  String get garments => 'Prendas';

  @override
  String get garmentsHint =>
      'Del cuerpo hacia fuera: una prenda se drapea sobre las que están encima en la lista.';

  @override
  String get garmentNextToBody => 'Junto al cuerpo';

  @override
  String get garmentOver => 'Sobre la de arriba';

  @override
  String get garmentMoveIn => 'Ponerla debajo';

  @override
  String get garmentMoveOut => 'Ponerla encima';

  @override
  String get garmentTakeOut => 'Sacarla del drapeado';

  @override
  String get garmentPutBack => 'Devolverla al drapeado';

  @override
  String get garmentHide3d => 'Ocultarla en la vista 3D';

  @override
  String get garmentShow3d => 'Mostrarla en la vista 3D';

  @override
  String get garmentOutOfDrape => 'Fuera del drapeado';

  @override
  String get garmentRemove => 'Eliminar la prenda y sus piezas';

  @override
  String get addGarment => 'Añadir una prenda';

  @override
  String garmentNewName(int number) {
    return 'Prenda $number';
  }

  @override
  String get pieceGarment => 'Prenda';

  @override
  String get fabricCotton => 'Algodón';

  @override
  String get fabricCottonBlurb => 'Firme y transpirable';

  @override
  String get fabricDenim => 'Denim';

  @override
  String get fabricDenimBlurb => 'Pesado, mantiene su forma';

  @override
  String get fabricJersey => 'Punto';

  @override
  String get fabricJerseyBlurb => 'Tejido elástico';

  @override
  String get fabricSilk => 'Seda';

  @override
  String get fabricSilkBlurb => 'Ligera y fluida';

  @override
  String get fabricWool => 'Lana';

  @override
  String get fabricWoolBlurb => 'Suave, con cuerpo';

  @override
  String get fabricTulle => 'Tul';

  @override
  String get fabricTulleBlurb => 'Una red ligera y transparente';

  @override
  String get fabricOrganza => 'Organza';

  @override
  String get fabricOrganzaBlurb => 'Transparente y con cuerpo';

  @override
  String edgeLength(String length) {
    return 'Borde · $length';
  }

  @override
  String get edgeOpen =>
      'Borde abierto (un bajo o una abertura). En 3D, ⇧-arrástralo para alargar la prenda.';

  @override
  String get edgeLengthLabel => 'Largo';

  @override
  String edgeSewn(String piece, String mismatch) {
    return 'Cosido a $piece · $mismatch de diferencia. Su largo cambia en ambos lados. En 3D, ⇧-arrástralo para estrechar.';
  }

  @override
  String get matchOtherSide => 'Dar este largo al otro lado';

  @override
  String get gathered => 'Fruncido';

  @override
  String gatheredHint(String ratio) {
    return 'El lado más largo se frunce de forma uniforme sobre el más corto ($ratio : 1).';
  }

  @override
  String get flipSeam => 'Invertir costura';

  @override
  String get unpick => 'Descoser';

  @override
  String changeTakenIn(String amount) {
    return 'Estrechado $amount';
  }

  @override
  String changeLetOut(String amount) {
    return 'Ensanchado $amount';
  }

  @override
  String changeLonger(String amount) {
    return 'Más largo $amount';
  }

  @override
  String changeMoved(String amount) {
    return 'Movido $amount';
  }

  @override
  String changeShorter(String amount) {
    return 'Más corto $amount';
  }

  @override
  String get learnIntro =>
      'Guías breves. “Muéstrame” señala dónde ocurre; tu proyecto no cambia.';

  @override
  String get showMe => 'Muéstrame';

  @override
  String get learnDrape => 'Drapear la prenda';

  @override
  String get learnDrapeHow =>
      'Pulsa **Simular** (**Espacio**): las piezas cierran sus costuras y caen sobre el cuerpo.';

  @override
  String get learnFabric => 'Probar otra tela';

  @override
  String get learnFabricHow =>
      'Sin nada seleccionado, elige una muestra en **Tela**. La tela cambia la caída de la prenda.';

  @override
  String get learnLength => 'Cambiar un largo';

  @override
  String get learnLengthHow =>
      'Haz clic en un borde (una costura lateral para alargar, un bajo para ensanchar) y escribe su **Largo** o arrastra el control. O mantén **⇧** y arrastra el bajo en la prenda.';

  @override
  String get learnFit => 'Estrechar una costura';

  @override
  String get learnFitHow =>
      'Mantén **⇧** y arrastra una costura en la prenda: hacia el cuerpo la estrecha, hacia fuera la ensancha.';

  @override
  String get learnSew => 'Coser dos piezas';

  @override
  String get learnSewHow =>
      'Con **Coser** (**S**), haz clic en un borde del patrón y luego en el borde al que coserlo.';

  @override
  String get learnDraw => 'Dibujar una línea de diseño';

  @override
  String get learnDrawHow =>
      'Con **Dibujar** (**D**), arrastra sobre la prenda 3D: la línea aparece en el patrón.';

  @override
  String get learnMove => 'Mover una pieza alrededor del cuerpo';

  @override
  String get learnMoveHow =>
      'Mantén **⌘** y arrastra una pieza en la prenda, o ajústala en el inspector.';

  @override
  String get learnPin => 'Tirar de la tela y fijarla';

  @override
  String get learnPinHow =>
      'Arrastra la tela en 3D para tirar de ella. **⌥-clic** la fija donde está.';

  @override
  String get learnLook => 'Mirar alrededor';

  @override
  String get learnLookHow =>
      'Arrastra para girar alrededor del cuerpo; desplaza o pellizca para hacer zoom. Teclas **1**–**4**: frente, perfil, espalda, tres cuartos.';

  @override
  String get learnBody => 'Vestir otro cuerpo';

  @override
  String get learnBodyHow =>
      'Abre **Cuerpo**: elige una talla o introduce medidas, y la prenda se drapea sobre él.';

  @override
  String get learnDrapeStop => 'Simular';

  @override
  String get learnDrapeStopText =>
      'Pulsa **Simular** (**Espacio**) para drapear la prenda y otra vez para pausar. La flecha de al lado vuelve a empezar desde el patrón.';

  @override
  String get learnFabricStop => 'Tela';

  @override
  String get learnFabricStopText =>
      'Sin nada seleccionado, el panel de la derecha muestra la prenda: elige una muestra en **Tela**. El drapeado se actualiza.';

  @override
  String get learnPickEdge => 'Elige un borde';

  @override
  String get learnPickEdgeText =>
      'Haz clic en un borde del patrón o de la prenda.';

  @override
  String get learnEdgeLength => 'Su largo';

  @override
  String get learnEdgeLengthText =>
      'Escribe el nuevo **Largo** y pulsa **Intro**, o arrastra el control. El otro lado de un borde cosido lo sigue, así las costuras siguen casando.';

  @override
  String get learnDragHem => 'O arrástralo';

  @override
  String get learnDragHemText =>
      'Mantén **⇧** y arrastra el bajo en la prenda: hacia abajo alarga, hacia arriba acorta.';

  @override
  String get learnDragSeam => 'O arrástrala';

  @override
  String get learnDragSeamText =>
      'Mantén **⇧** y arrastra una costura en la prenda: hacia el cuerpo la estrecha, hacia fuera la ensancha. Cerca de un extremo, solo se mueve ese extremo.';

  @override
  String get learnSewTool => 'Herramienta Coser';

  @override
  String get learnSewToolText => 'Elige **Coser** aquí o pulsa **S**.';

  @override
  String get learnTwoEdges => 'Haz clic en dos bordes';

  @override
  String get learnTwoEdgesText =>
      'Haz clic en un borde y luego en el borde al que coserlo. Las flechas emparejadas muestran cómo se unen.';

  @override
  String get learnDrawTool => 'Herramienta Dibujar';

  @override
  String get learnDrawToolText => 'Elige **Dibujar** aquí o pulsa **D**.';

  @override
  String get learnDrawAcross => 'Arrastra sobre la prenda';

  @override
  String get learnDrawAcrossText =>
      'La línea aparece en el patrón, para un canesú o un bolsillo.';

  @override
  String get learnDragPiece => 'Arrastra una pieza';

  @override
  String get learnDragPieceText =>
      'Mantén **⌘** y arrastra una pieza: de lado la gira alrededor del cuerpo, arriba y abajo cambia su altura.';

  @override
  String get learnSetPlacement => 'O ajústala aquí';

  @override
  String get learnSetPlacementText =>
      'Selecciona la pieza: **En el cuerpo** tiene los mismos ajustes, como números que puedes escribir.';

  @override
  String get learnPullPin => 'Tirar y fijar';

  @override
  String get learnPullPinText =>
      'Arrastra la tela para tirar de ella. **⌥-clic** la fija donde está.';

  @override
  String get learnYourPins => 'Tus alfileres';

  @override
  String get learnYourPinsText =>
      'Sin nada seleccionado, los alfileres aparecen en **Alfileres**; **×** quita uno.';

  @override
  String get learnViews => 'Vistas';

  @override
  String get learnViewsText =>
      '**Frente**, **Perfil**, **Espalda** y **¾**, o las teclas **1**–**4**.';

  @override
  String get learnTurnZoom => 'Girar y hacer zoom';

  @override
  String get learnTurnZoomText =>
      'Arrastra alrededor del cuerpo para girar; desplaza, o pellizca en un trackpad, para hacer zoom.';

  @override
  String get learnBodyStop => 'Cuerpo';

  @override
  String get learnBodyStopText =>
      'Elige una talla o introduce medidas: el cuerpo se reajusta y la prenda se drapea sobre él.';

  @override
  String errNotFound(String id) {
    return '$id no existe.';
  }

  @override
  String errLinkedMirror(String panel) {
    return '$panel es una copia reflejada vinculada: edita su original, o desvincúlala antes.';
  }

  @override
  String get errSewn =>
      'Este borde está cosido o con cremallera: descose la costura o quita la cremallera antes.';

  @override
  String get errNothingToUndo => 'Nada que deshacer.';

  @override
  String get errNothingToRedo => 'Nada que rehacer.';

  @override
  String get errNothingToSimulate =>
      'Nada que simular: coloca al menos una pieza en el cuerpo.';

  @override
  String get errInverted => 'Eso daría la vuelta a una pieza.';

  @override
  String errRange(String min, String max) {
    return 'El valor debe estar entre $min y $max.';
  }

  @override
  String get errNotPositive => 'El valor debe ser mayor que cero.';

  @override
  String get errNegative => 'El valor no puede ser negativo.';

  @override
  String get errEmpty => 'El nombre no puede estar vacío.';

  @override
  String get errNotSimple => 'El contorno no puede cruzarse consigo mismo.';

  @override
  String get errNotAcross =>
      'El corte debe atravesar una pieza de lado a lado: empieza y termina fuera de ella.';

  @override
  String get errMirrored =>
      'Esta pieza tiene una copia reflejada vinculada: desvincula la copia antes.';

  @override
  String get errLastGarment => 'Un proyecto debe tener al menos una prenda.';

  @override
  String get errFileIo =>
      'No se pudieron leer ni escribir los archivos del proyecto.';

  @override
  String errImportMalformed(String format) {
    return 'Este archivo no se puede leer como $format.';
  }

  @override
  String get errImportBinaryDxf =>
      'Los archivos DXF binarios no se pueden leer: guarda el archivo como DXF ASCII.';

  @override
  String get errImportNoPieces =>
      'No se encontró ninguna pieza de patrón: el dibujo no tiene contornos cerrados.';

  @override
  String get errImportPagesDiffer =>
      'Las páginas de este PDF no repiten un mismo dibujo, así que no se pueden volver a unir.';

  @override
  String get errImportEncrypted =>
      'Este PDF está protegido y no se puede leer.';

  @override
  String get errReadFile => 'No se pudo leer este archivo.';

  @override
  String get errNotAProject => 'Esta carpeta no es un proyecto de Rustle3D.';

  @override
  String get errTooNew =>
      'Este proyecto se creó con una versión más reciente de Rustle3D.';

  @override
  String get errCorrupted => 'Este archivo de proyecto está dañado.';

  @override
  String get errAlreadyExists => 'Ya existe un proyecto ahí.';

  @override
  String get errArchiveInvalid =>
      'Este archivo está dañado o no es un archivo de Rustle3D.';

  @override
  String get errArchiveNoProject =>
      'Este archivo comprimido no contiene ningún proyecto de Rustle3D.';

  @override
  String get errPatternFileInvalid =>
      'Este archivo no es un patrón de Rustle3D (.r3dp), o está dañado.';

  @override
  String get errPatternFileNewer =>
      'Este patrón se creó con un Rustle3D más reciente: actualiza la app para abrirlo.';

  @override
  String get errOnlineUnreachable =>
      'No se puede acceder a la biblioteca en línea. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get errOnlineInvalid =>
      'La biblioteca en línea envió un archivo que no es el esperado. Inténtalo más tarde.';

  @override
  String get errOnlineNewer =>
      'La biblioteca en línea requiere un Rustle3D más reciente: actualiza la app.';

  @override
  String get errOnlineMissing =>
      'Este patrón ya no está en la biblioteca en línea.';

  @override
  String get errPreviewNoPieces =>
      'Este patrón no tiene ninguna pieza que dibujar.';

  @override
  String errArchiveTooLarge(String limit) {
    return 'Este archivo comprimido es demasiado grande para importarlo (más de $limit MB descomprimido).';
  }

  @override
  String get photo => 'Foto';

  @override
  String get photoTip => 'Prepara una foto de la prenda y renderízala';

  @override
  String get photoTitle => 'Escena de foto';

  @override
  String get photoIntro =>
      'La vista 3D muestra la foto tal como será. Arrastra en ella para girar alrededor del modelo y desplaza para acercarte.';

  @override
  String get photoFocal => 'Objetivo';

  @override
  String get photoPlaceSize => 'Tamaño del lugar';

  @override
  String get photoSceneHint =>
      'Un objetivo corto muestra más del lugar alrededor, uno largo menos, con un aspecto más plano. Con un lugar, su tamaño es la distancia de sus paredes al modelo: unos 3 m para una habitación, más en exteriores.';

  @override
  String get photoDefaults => 'Ajustes por defecto';

  @override
  String get photoDefaultsTip =>
      'Devuelve el giro, el brillo, el tamaño del lugar y el objetivo a sus valores iniciales';

  @override
  String get photoSceneCloseTip =>
      'Cerrar la escena (se guarda con el proyecto)';

  @override
  String get photoQuality => 'Calidad';

  @override
  String get photoQuick => 'Rápida';

  @override
  String get photoQuickHint => 'Un primer vistazo en segundos';

  @override
  String get photoGood => 'Buena';

  @override
  String get photoGoodHint => 'Lo bastante limpia para mostrar';

  @override
  String get photoBest => 'Máxima';

  @override
  String get photoBestHint => 'Para imprimir y primeros planos';

  @override
  String get photoLighting => 'Iluminación';

  @override
  String get lightStudio => 'Estudio';

  @override
  String get lightStudioHint =>
      'Luz principal, de relleno y de contorno sobre un fondo gris claro';

  @override
  String get lightSoft => 'Suave';

  @override
  String get lightSoftHint => 'Grandes luces suaves sobre un fondo blanco';

  @override
  String get lightDramatic => 'Dramática';

  @override
  String get lightDramaticHint => 'Una luz dura sobre un fondo oscuro';

  @override
  String get lightEnvironment => 'Lugar';

  @override
  String get lightEnvironmentHint =>
      'Un lugar real (una imagen HDR) ilumina la prenda y se ve detrás, con su sombra en el suelo';

  @override
  String get photoEnvironmentAdd => 'Añadir .hdr…';

  @override
  String get photoEnvironmentFiles => 'Imágenes HDR';

  @override
  String get photoTurn => 'Giro';

  @override
  String get photoBrightness => 'Brillo';

  @override
  String get photoSize => 'Tamaño';

  @override
  String get photoSizeView => 'Como la vista 3D';

  @override
  String get photoAdvanced => 'Avanzado';

  @override
  String get photoSamples => 'Muestras por píxel';

  @override
  String get photoBounces => 'Rebotes de luz';

  @override
  String get photoDenoise => 'Quitar ruido';

  @override
  String get photoRender => 'Renderizar';

  @override
  String photoRendering(int done, int total, String seconds) {
    return 'Renderizando… $done / $total muestras · $seconds s';
  }

  @override
  String photoDone(String seconds) {
    return 'Hecho en $seconds s';
  }

  @override
  String photoStopped(int done) {
    return 'Detenido en $done muestras';
  }

  @override
  String photoFailed(String reason) {
    return 'No se pudo renderizar la foto: $reason';
  }

  @override
  String get photoStop => 'Detener';

  @override
  String get photoStopTip =>
      'Dejar de refinar y conservar la imagen tal como está';

  @override
  String get photoSave => 'Guardar imagen…';

  @override
  String get photoClose => 'Cerrar';

  @override
  String get photoCloseTip => 'Cerrar la foto';

  @override
  String photoSaved(String file) {
    return '$file guardado.';
  }

  @override
  String get errPhotoTooLarge =>
      'Esta imagen es demasiado grande. Elige un tamaño menor (como máximo 3840 × 2160).';

  @override
  String get errNoPhoto => 'No hay ninguna foto que guardar.';

  @override
  String get learnPhoto => 'Hacer una foto';

  @override
  String get learnPhotoHow =>
      'Una imagen fotorrealista de la prenda, para mostrarla a un cliente o publicarla.';

  @override
  String get learnPhotoStop => 'Foto';

  @override
  String get learnPhotoStopText =>
      'Gira la vista 3D al ángulo que te guste, haz clic en el botón de la **cámara**, elige la calidad y la iluminación y luego **Renderizar**. La imagen se va limpiando en la vista 3D; **Guardar imagen…** la guarda como archivo PNG.';

  @override
  String get sizes => 'Tallas';

  @override
  String get sizesHint =>
      'Escala el patrón a un rango de tallas. Sigue dibujado en la talla base; los contornos de las demás tallas se anidan alrededor de cada pieza.';

  @override
  String get addSizes => 'Añadir un rango de tallas';

  @override
  String get sizeChart => 'Tabla de tallas';

  @override
  String get chartWomen => 'Mujer';

  @override
  String get chartMen => 'Hombre';

  @override
  String get sizeFrom => 'Desde';

  @override
  String get sizeTo => 'Hasta';

  @override
  String get sizeBase => 'Talla base';

  @override
  String get sizesDialogHint =>
      'Las piezas añadidas después desde una plantilla se escalan a todas las tallas. Cada talla se drapea sobre un cuerpo con sus medidas.';

  @override
  String get sizeShown => 'Mostrada en 3D';

  @override
  String get sizesChange => 'Cambiar';

  @override
  String get sizesRemove => 'Quitar las tallas';

  @override
  String get sizeBaseTag => 'base';

  @override
  String get gradeStep => 'Escalado por talla';

  @override
  String get gradeStepHint =>
      'Cuánto se mueve este punto de una talla a la siguiente.';

  @override
  String get gradeCustom =>
      'Definido por talla (por una plantilla o un agente). Un paso escrito aquí lo sustituye.';

  @override
  String get errNoSizes => 'Añade antes un rango de tallas.';

  @override
  String get errUnknownSize => 'Esa talla no está en el rango.';

  @override
  String get errTooFewSizes =>
      'Un rango de tallas necesita al menos dos tallas.';

  @override
  String get errDuplicateName => 'Dos tallas tienen el mismo nombre.';

  @override
  String get errBodyOutOfRange =>
      'Una talla de este rango daría al avatar medidas fuera de las que acepta.';

  @override
  String get errBaseOffset =>
      'La talla base no se puede mover: es el patrón tal como está dibujado.';

  @override
  String get sizesOnBoard => 'Mostrar las tallas en el tablero';

  @override
  String stepName(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'pattern_add': 'Añadir patrón',
      'project_rename': 'Renombrar proyecto',
      'project_set_display_unit': 'Cambiar unidades',
      'avatar_set': 'Cambiar cuerpo',
      'avatar_set_skin': 'Cambiar la piel',
      'avatar_set_hair': 'Cambiar el pelo',
      'avatar_set_underwear': 'Cambiar la ropa interior',
      'avatar_remove': 'Quitar cuerpo',
      'panel_create_rect': 'Añadir rectángulo',
      'panel_create_polygon': 'Añadir polígono',
      'panel_create_path': 'Añadir pieza curva',
      'panel_rename': 'Renombrar pieza',
      'panel_translate': 'Mover pieza',
      'panel_rotate': 'Girar pieza',
      'panel_scale': 'Escalar pieza',
      'panel_set_grain': 'Definir hilo',
      'panel_set_seam_allowance': 'Definir margen de costura',
      'panel_mirror': 'Reflejar pieza',
      'panel_unlink': 'Desvincular copia',
      'panel_place': 'Colocar pieza',
      'panel_delete': 'Eliminar pieza',
      'panel_cut': 'Cortar pieza',
      'panel_paste': 'Pegar',
      'point_move': 'Mover punto',
      'point_set_distance': 'Definir distancia',
      'point_remove': 'Quitar punto',
      'edge_set_curve': 'Curvar borde',
      'edge_split': 'Añadir punto',
      'edge_move': 'Mover borde',
      'notch_add': 'Añadir piquete',
      'notch_move': 'Mover piquete',
      'notch_remove': 'Quitar piquete',
      'internal_line_add': 'Dibujar línea',
      'internal_line_remove': 'Quitar línea',
      'seam_add': 'Coser',
      'seam_remove': 'Descoser',
      'seam_flip': 'Invertir costura',
      'seam_set_gathered': 'Fruncir costura',
      'edge_lengthen': 'Alargar',
      'edge_set_length': 'Definir largo',
      'seam_take_in': 'Estrechar',
      'seam_match_length': 'Igualar largos',
      'pin_add': 'Fijar',
      'pin_remove': 'Quitar alfiler',
      'garment_set_fabric': 'Cambiar tela',
      'garment_arrange': 'Colocar piezas',
      'garment_set_color': 'Cambiar color',
      'garment_add': 'Añadir prenda',
      'garment_rename': 'Renombrar prenda',
      'garment_remove': 'Quitar prenda',
      'garment_set_layer': 'Cambiar capa',
      'panel_set_garment': 'Mover a prenda',
      'grading_set_sizes': 'Definir tallas',
      'grading_use_chart': 'Usar tabla de tallas',
      'grading_clear': 'Quitar tallas',
      'grading_show_size': 'Mostrar talla',
      'point_set_grade': 'Escalar punto',
      'template_apply': 'Añadir plantilla',
      'pattern_import': 'Importar patrón',
      'batch': 'Varios cambios',
      'constraint_add': 'Añadir restricción',
      'constraint_remove': 'Quitar restricción',
      'constraint_set_value': 'Cambiar cota',
      'point_set_smooth': 'Suavizar punto',
      'panel_unfold': 'Desplegar pieza',
      'guide_add': 'Añadir línea auxiliar',
      'guide_move': 'Mover línea auxiliar',
      'guide_remove': 'Quitar línea auxiliar',
      'panel_create_ellipse': 'Añadir elipse',
      'panel_create_sector': 'Añadir falda circular',
      'edge_set_arc': 'Hacer arco',
      'constraint_set_formula': 'Definir fórmula',
      'variable_set': 'Definir variable',
      'variable_remove': 'Quitar variable',
      'seam_set_ease': 'Definir holgura',
      'dart_add': 'Añadir pinza',
      'pleat_add': 'Añadir pliegue',
      'panel_add_hole': 'Recortar hueco',
      'panel_remove_hole': 'Rellenar hueco',
      'panel_boolean': 'Unir o recortar piezas',
      'object_set': 'Convertir en objeto',
      'object_clear': 'Llevar en un cuerpo',
      'other': '$step',
    });
    return '$_temp0';
  }

  @override
  String undoStep(String name) {
    return 'Deshacer $name  ⌘Z';
  }

  @override
  String redoStep(String name) {
    return 'Rehacer $name  ⇧⌘Z';
  }

  @override
  String get nothingToUndo => 'Nada que deshacer';

  @override
  String get nothingToRedo => 'Nada que rehacer';

  @override
  String get historyTip => 'Historial: ir atrás o adelante a cualquier paso';

  @override
  String get historyTitle => 'Historial';

  @override
  String get historyStart => 'Abierto';

  @override
  String get historyEmpty => 'Aún no hay cambios.';

  @override
  String copied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piezas copiadas',
      one: '1 pieza copiada',
    );
    return '$_temp0, con las costuras entre ellas. ⌘V las pega, aquí o en otro proyecto.';
  }

  @override
  String pasted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piezas pegadas',
      one: '1 pieza pegada',
    );
    return '$_temp0.';
  }

  @override
  String get nothingToPaste =>
      'Nada que pegar: copia antes algunas piezas (⌘C).';

  @override
  String get selectToCopy => 'Selecciona piezas para copiar.';

  @override
  String get errCancelled => 'Detenido: no se cambió nada.';

  @override
  String get busyStop => 'Detener';

  @override
  String get busyStep => 'Trabajando…';

  @override
  String busySizes(String size, int done, int total) {
    return 'Trazando la talla $size ($done de $total)';
  }

  @override
  String busySizesStart(int total) {
    return 'Trazando todas las tallas ($total)';
  }

  @override
  String get busyBodyFit => 'Ajustando el cuerpo a las medidas…';

  @override
  String get busyDrape => 'Colocando las piezas alrededor del cuerpo…';

  @override
  String get busyExport => 'Exportando…';

  @override
  String get busyMovement => 'Simulando el movimiento…';

  @override
  String get busyImport => 'Leyendo el patrón…';

  @override
  String get busyOpening => 'Abriendo el proyecto';

  @override
  String get busyTemplate => 'Añadiendo la plantilla';

  @override
  String get busySizesTitle => 'Definiendo las tallas';

  @override
  String get busyBodyTitle => 'Cambiando el cuerpo';

  @override
  String get busyDrapeTitle => 'Iniciando el drapeado';

  @override
  String get bodyFitting => 'Ajustando el cuerpo…';

  @override
  String get toolShapes => 'Formas';

  @override
  String get toolEllipse => 'Elipse';

  @override
  String get toolEllipseHint =>
      'Un círculo o una elipse del tamaño que escribas';

  @override
  String get toolSector => 'Falda circular';

  @override
  String get toolSectorHint =>
      'Piezas de anillo a partir de la cintura y el largo de la falda';

  @override
  String get toolArc => 'Arco';

  @override
  String get toolArcHint =>
      'Haz clic en un borde para convertirlo en un arco de círculo';

  @override
  String get toolGuide => 'Línea auxiliar';

  @override
  String get toolGuideHint =>
      'Haz clic en dos puntos: una línea de referencia para trazar, nunca se corta ni se cose';

  @override
  String get hintGuide =>
      'Línea auxiliar: haz clic en dos puntos · Esc cancela · V para terminar';

  @override
  String get toolDimension => 'Cota';

  @override
  String get toolDimensionHint =>
      'Haz clic en un borde, dos esquinas o dos bordes, y luego donde va la cota; escribe su valor o una fórmula';

  @override
  String get hintDimension =>
      'Cota: haz clic en un borde (su largo), una esquina y luego otra (la distancia) o dos bordes (el ángulo) · V para terminar';

  @override
  String get hintDimensionPlace =>
      'Cota: haz clic donde va (entre dos esquinas, llévala encima o al lado para un ancho o un alto) y escribe su valor · Esc cancela';

  @override
  String get hintArc => 'Arco: haz clic en un borde · V para terminar';

  @override
  String get toastGuideAdded => 'Línea auxiliar añadida.';

  @override
  String get symmetricHalf => 'Media pieza';

  @override
  String get symmetricHalfTip =>
      'Dibuja la mitad de una pieza simétrica: el borde de cierre es el eje y la otra mitad lo sigue';

  @override
  String get width => 'Ancho';

  @override
  String get height => 'Alto';

  @override
  String get sectorWaist => 'Cintura';

  @override
  String get sectorLength => 'Largo de falda';

  @override
  String get sectorFull => 'Entera';

  @override
  String get sectorHalf => 'Media';

  @override
  String get sectorQuarter => 'Cuarto';

  @override
  String get sectorHint =>
      'Una falda circular entera son dos medias piezas, cosidas en los costados.';

  @override
  String get arcTitle => 'Arco';

  @override
  String get arcBulge => 'Flecha';

  @override
  String get arcHint =>
      'Distancia del centro del arco a la línea recta; un valor negativo curva hacia dentro.';

  @override
  String get constraints => 'Restricciones';

  @override
  String get constraintsEmpty =>
      'Elige una esquina o un borde en el tablero (⌘-clic en un segundo) para restringirlo.';

  @override
  String constraintsFreedom(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count grados de libertad',
      one: 'Queda 1 grado de libertad',
      zero: 'Totalmente restringido',
    );
    return '$_temp0';
  }

  @override
  String get constraintsRedundant => 'Algunas restricciones repiten otras.';

  @override
  String get constraintBroken => 'No se cumple';

  @override
  String constraintKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'fixed': 'Fija',
      'coincident': 'Unidas',
      'horizontal': 'Horizontal',
      'vertical': 'Vertical',
      'parallel': 'Paralelas',
      'perpendicular': 'En escuadra',
      'tangent': 'Suave',
      'equal_length': 'Mismo largo',
      'on_edge': 'En el borde',
      'distance': 'Distancia',
      'width': 'Ancho',
      'height': 'Alto',
      'length': 'Largo',
      'angle': 'Ángulo',
      'on_guide': 'En la línea',
      'notch_distance': 'Distancia del piquete',
      'guide_distance': 'Distancia a la línea',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get barHint =>
      'Elige esquinas, bordes, piquetes o líneas auxiliares en el tablero (⇧- o ⌘-clic añade uno) para restringirlos.';

  @override
  String barCorners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esquinas',
      one: '1 esquina',
    );
    return '$_temp0';
  }

  @override
  String barEdges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bordes',
      one: '1 borde',
    );
    return '$_temp0';
  }

  @override
  String barNotches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piquetes',
      one: '1 piquete',
    );
    return '$_temp0';
  }

  @override
  String barLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count líneas',
      one: '1 línea',
    );
    return '$_temp0';
  }

  @override
  String get barFixedHint =>
      'La esquina se queda donde está cuando se resuelve el dibujo.';

  @override
  String get barSmoothHint =>
      'Sin esquina: el contorno pasa suavemente por el punto.';

  @override
  String get barCornerHint =>
      'De nuevo una esquina: los dos bordes ya no se alinean.';

  @override
  String get barRemovePointHint =>
      'Quitar la esquina; sus dos bordes se convierten en uno.';

  @override
  String get barWidthHint =>
      'Acota la distancia horizontal entre las dos esquinas y escríbela.';

  @override
  String get barHeightHint =>
      'Acota la distancia vertical entre las dos esquinas y escríbela.';

  @override
  String get barDistanceHint =>
      'Acota la distancia en línea recta entre las dos esquinas y escríbela.';

  @override
  String get barJoinedHint =>
      'Las dos esquinas en el mismo sitio (normalmente en dos piezas).';

  @override
  String get barLengthHint =>
      'Acota el largo del borde a lo largo de su curva y escríbelo.';

  @override
  String get barHorizontalHint => 'Los extremos del borde a la misma altura.';

  @override
  String get barVerticalHint => 'Los extremos del borde uno encima del otro.';

  @override
  String get barAngleHint =>
      'Acota el ángulo entre los dos bordes y escríbelo.';

  @override
  String get barSameLengthHint =>
      'Los bordes tan largos como el primero elegido.';

  @override
  String get barParallelHint => 'Los bordes paralelos al primero elegido.';

  @override
  String get barSquareHint => 'Los dos bordes en ángulo recto.';

  @override
  String get barOnEdgeHint =>
      'La esquina sobre el borde (sobre su prolongación, si es recto).';

  @override
  String get barNotchStart => 'Desde el inicio';

  @override
  String get barNotchStartHint =>
      'Acota la distancia del piquete a lo largo de su borde desde el inicio del borde; la conserva cuando el borde cambia.';

  @override
  String get barNotchEnd => 'Desde el final';

  @override
  String get barNotchEndHint =>
      'Acota la distancia del piquete a lo largo de su borde desde el final del borde; la conserva cuando el borde cambia.';

  @override
  String get barRemoveNotch => 'Quitar piquete';

  @override
  String get barRemoveNotchHint => 'Quitar el piquete.';

  @override
  String get barGuideDistanceHint =>
      'Acota la distancia de la esquina a la línea y escríbela; al mover la línea se mueve la esquina.';

  @override
  String get barOnGuideHint =>
      'La esquina sobre la línea; al mover la línea se mueve la esquina.';

  @override
  String get barLevel => 'Horizontal';

  @override
  String get barLevelHint =>
      'Gira la línea sobre su primer extremo para dejarla horizontal.';

  @override
  String get barUpright => 'Vertical';

  @override
  String get barUprightHint =>
      'Gira la línea sobre su primer extremo para dejarla vertical.';

  @override
  String get barRemoveLine => 'Quitar línea';

  @override
  String get barRemoveLineHint =>
      'Quitar la línea auxiliar (y sus restricciones).';

  @override
  String get barRotateHint =>
      'Gira la pieza el ángulo que escribas. El tirador redondo de su marco la gira a mano.';

  @override
  String get barScaleHint =>
      'Ensancha o alarga la pieza en un porcentaje. Las esquinas de su marco la escalan a mano.';

  @override
  String get barMirrorHint =>
      'Añadir una copia reflejada que sigue a esta pieza.';

  @override
  String get barJoinHint => 'Unir otra pieza a esta: elígela en la lista.';

  @override
  String get barCutOutHint =>
      'Recortar la forma de otra pieza en esta: elígela en la lista.';

  @override
  String get barDeleteHint => 'Eliminar la pieza.';

  @override
  String get barNothing => 'Nada elegido';

  @override
  String get barShortRotate => 'Girar';

  @override
  String get barShortScale => 'Escalar';

  @override
  String get barShortFromStart => 'Desde inicio';

  @override
  String get barShortFromEnd => 'Desde final';

  @override
  String get barDeleteAllHint => 'Eliminar las piezas seleccionadas.';

  @override
  String get dimensionRename => 'Nombre: las fórmulas pueden usar esta cota';

  @override
  String get dimensionNameTitle => 'Nombre de la cota';

  @override
  String get dimensionNameHelp =>
      'Letras, dígitos y _, empezando por una letra. Las fórmulas lo usan como una variable: el largo de una copa de manga puede ser \"armhole + 1.5 cm\". Vacío: sin nombre.';

  @override
  String get constrain => 'Restringir';

  @override
  String get removeConstraint => 'Quitar';

  @override
  String get pointSmooth => 'Suave';

  @override
  String get pointCorner => 'Esquina';

  @override
  String get pointRemove => 'Quitar punto';

  @override
  String get symmetricPiece => 'Pieza simétrica';

  @override
  String get unlinkHalves => 'Separar mitades';

  @override
  String get unfold => 'Desplegar aquí';

  @override
  String get makeArc => 'Arco';

  @override
  String snapKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'perpendicular': 'En escuadra',
      'parallel': 'Paralelo',
      'point': 'Punto',
      'midpoint': 'Centro',
      'crossing': 'Cruce',
      'edge': 'En borde',
      'guide': 'En línea',
      'axis': 'En eje',
      'horizontal': 'Nivelado',
      'vertical': 'Alineado',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get errDerived =>
      'Esta parte sigue a la mitad dibujada o a la pieza original: edita esa.';

  @override
  String get errUnsolvable =>
      'Estas restricciones no pueden cumplirse todas: no se cambió nada.';

  @override
  String get errSymmetric =>
      'Es una pieza simétrica: separa antes sus mitades.';

  @override
  String get errNotStraight => 'Esto necesita un borde recto.';

  @override
  String get errDuplicate => 'Ya está restringido de esta forma.';

  @override
  String get formulaTip =>
      'Fórmula: calcular este valor a partir de las medidas del cuerpo';

  @override
  String get formulaTitle => 'Fórmula';

  @override
  String get formulaHelp =>
      'Medidas: height (estatura), bust (busto), waist (cintura), hips (cadera). Unidades: mm, cm, in. + − × ÷, min, max. También tus variables. Vacío: el valor queda como está.';

  @override
  String get variables => 'Variables';

  @override
  String get variablesHint =>
      'Nombres para fórmulas, como ease = 2 cm. Las piezas con fórmulas se redibujan solas para un nuevo cuerpo y en cada talla.';

  @override
  String get variable => 'Variable';

  @override
  String get variableName => 'Nombre';

  @override
  String get variableAdd => 'Añadir una variable';

  @override
  String get errGradedByFormula =>
      'Este punto se escala con fórmulas: cámbialas.';

  @override
  String errFormulaSyntax(String at) {
    return 'La fórmula no se puede leer en el carácter $at.';
  }

  @override
  String errFormulaUnknown(String name) {
    return '“$name” no es una medida ni una variable.';
  }

  @override
  String errFormulaNoBody(String name) {
    return '“$name” necesita las medidas del cuerpo: defínelas antes.';
  }

  @override
  String errFormulaCycle(String name) {
    return '“$name” se calcula a partir de sí misma.';
  }

  @override
  String get errFormulaUnit =>
      'Las unidades no coinciden (una longitud necesita una unidad, como 10 mm).';

  @override
  String get errFormulaDomain =>
      'La fórmula no tiene valor (¿una división por cero?).';

  @override
  String errFormulaRange(String value) {
    return 'La fórmula da $value: demasiado pequeño para esta cota.';
  }

  @override
  String errFormulaBadName(String name) {
    return '“$name” no sirve como nombre de variable: una letra y luego letras, dígitos o _.';
  }

  @override
  String get toolDetails => 'Pinzas y pliegues';

  @override
  String get toolDart => 'Pinza';

  @override
  String get toolDartHint =>
      'Haz clic en el borde donde va la pinza: se dibuja, se dobla y se cose';

  @override
  String get toolPleat => 'Pliegue';

  @override
  String get toolPleatHint =>
      'Haz clic en el borde donde empieza el pliegue: se dobla y se cose';

  @override
  String get toolHole => 'Hueco';

  @override
  String get toolHoleHint =>
      'Selecciona una pieza y haz clic en las esquinas de un hueco dentro de ella';

  @override
  String get hintDart =>
      'Pinza: haz clic en el borde donde va · V para terminar';

  @override
  String get hintPleat =>
      'Pliegue: haz clic en el borde donde empieza · V para terminar';

  @override
  String get hintHole =>
      'Hueco: haz clic en sus esquinas dentro de la pieza seleccionada, Intro para recortarlo · Esc cancela';

  @override
  String get toastHoleAdded => 'Hueco recortado.';

  @override
  String get holeSelectFirst =>
      'Selecciona antes la pieza en la que recortar el hueco.';

  @override
  String get dartWidth => 'Ancho en el borde';

  @override
  String get dartLength => 'Largo';

  @override
  String get pleatDepth => 'Profundidad';

  @override
  String get pleatStitched => 'Pespunteado';

  @override
  String get pleatKnife => 'De cuchillo';

  @override
  String get pleatBox => 'Encontrado';

  @override
  String get join => 'Unir';

  @override
  String get cutOut => 'Recortar';

  @override
  String get ease => 'Holgura';

  @override
  String get errOverlaps => 'Este tramo ya está cosido.';

  @override
  String get errNotWholeEdges =>
      'Esto funciona en costuras entre dos bordes completos.';

  @override
  String get errApart => 'El resultado serían varias piezas, o nada.';

  @override
  String get errHasHoles => 'Esta pieza tiene huecos: rellénalos antes.';

  @override
  String get rotatePiece => 'Girar';

  @override
  String get rotatePieceHint =>
      'En sentido antihorario; un ángulo negativo gira en el otro sentido.';

  @override
  String get rotateAngle => 'Ángulo';

  @override
  String get scalePiece => 'Escalar';

  @override
  String get scaleAcross => 'A lo ancho';

  @override
  String get scaleUpDown => 'A lo alto';

  @override
  String get errConstrained =>
      'Esta pieza tiene cotas o restricciones que dejarían de cumplirse: quítalas antes.';

  @override
  String get errNotJoined =>
      'Estos bordes no son consecutivos en una misma pieza.';

  @override
  String get close => 'Cerrar';

  @override
  String get marker => 'Marcada';

  @override
  String get exportMarker => 'Marcada: las piezas colocadas sobre la tela…';

  @override
  String get markerHint =>
      'Las piezas, con sus márgenes de costura, colocadas sobre la tela al hilo. Elige las tallas que cortar y el ancho de la tela: obtienes el largo que comprar y su coste.';

  @override
  String get markerGarment => 'Prenda';

  @override
  String get markerSizes => 'Tallas que cortar';

  @override
  String get markerWidth => 'Ancho de tela';

  @override
  String get markerLayOut => 'Colocar';

  @override
  String get markerLength => 'Largo';

  @override
  String get markerEfficiency => 'Tela aprovechada';

  @override
  String get markerYardage => 'A comprar';

  @override
  String get markerCost => 'Coste';

  @override
  String get markerNoPrice =>
      'Pon a la tela un precio por metro (inspector, sin nada seleccionado, bajo la prenda) para ver el coste.';

  @override
  String get markerSaveSvg => 'Guardar SVG';

  @override
  String get markerSavePdf => 'Guardar PDF';

  @override
  String get tpDecimal => ',';

  @override
  String get tpSizes => 'Tallas';

  @override
  String get tpSample => 'muestra';

  @override
  String get tpViews => 'Vistas';

  @override
  String get tpFront => 'Delantero';

  @override
  String get tpBack => 'Espalda';

  @override
  String get tpColourways => 'Variantes de color';

  @override
  String get tpMaterials => 'Lista de materiales';

  @override
  String get tpFabrics => 'Telas';

  @override
  String get tpGarment => 'Prenda';

  @override
  String get tpFabric => 'Tela';

  @override
  String get tpColour => 'Color';

  @override
  String get tpWeight => 'Gramaje (g/m²)';

  @override
  String get tpWidth => 'Ancho (cm)';

  @override
  String get tpPrice => 'Precio por metro';

  @override
  String get tpConsumption => 'Tela por prenda (m)';

  @override
  String get tpCost => 'Coste por prenda';

  @override
  String get tpConsumptionBySize => 'Tela por prenda y talla (m)';

  @override
  String get tpTrims => 'Avíos';

  @override
  String get tpNoTrims => 'Sin avíos.';

  @override
  String get tpMeasurements => 'Medidas';

  @override
  String get tpSizeChart => 'Tabla de tallas (cuerpo, cm)';

  @override
  String get tpSize => 'Talla';

  @override
  String get tpHeight => 'Estatura';

  @override
  String get tpBust => 'Busto';

  @override
  String get tpWaist => 'Cintura';

  @override
  String get tpHips => 'Cadera';

  @override
  String get tpPieces => 'Piezas';

  @override
  String get tpPiece => 'Pieza';

  @override
  String get tpLength => 'Largo (cm)';

  @override
  String get tpPieceWidth => 'Ancho (cm)';

  @override
  String get tpPerimeter => 'Línea de costura (cm)';

  @override
  String get tpArea => 'Área (cm²)';

  @override
  String get tpCutArea => 'Área de corte (cm²)';

  @override
  String get tpAllowance => 'Margen (mm)';

  @override
  String get tpMass => 'Masa (g)';

  @override
  String get tpPiecesBySize => 'Piezas por talla: largo x ancho (cm)';

  @override
  String get tpPattern => 'Patrón';

  @override
  String get tpSewing => 'Notas de confección';

  @override
  String get tpSeams => 'Costuras';

  @override
  String get tpSideA => 'Lado A';

  @override
  String get tpSideB => 'Lado B';

  @override
  String get tpLengthA => 'Largo A (mm)';

  @override
  String get tpLengthB => 'Largo B (mm)';

  @override
  String get tpEase => 'Holgura (mm)';

  @override
  String get tpGathered => 'Fruncido';

  @override
  String get tpYes => 'sí';

  @override
  String get tpNoSeams => 'Aún no hay costuras.';

  @override
  String get tpNotes => 'Notas';

  @override
  String get exportTechpack => 'Ficha técnica (PDF)…';

  @override
  String get exportProjector => 'Proyector: el patrón a 1:1…';

  @override
  String get techpackLetter => 'Páginas Carta';

  @override
  String get garmentNotes => 'Notas';

  @override
  String get garmentNotesHint =>
      'Notas de confección y acabado, impresas en la ficha técnica';

  @override
  String projectorHelp(String step) {
    return 'Arrastra o usa las flechas para llevar el patrón bajo el proyector (Mayús: $step). Inicio: volver al centro. M: reflejar · R: girar · I: contraste · C: calibrar · Esc: cerrar.';
  }

  @override
  String get projectorCalibrate => 'Calibrar';

  @override
  String get projectorMirror => 'Reflejar';

  @override
  String get projectorTurn => 'Girar';

  @override
  String get projectorContrast => 'Contraste';

  @override
  String projectorCalibrateHint(String side) {
    return 'El cuadrado de abajo debería medir $side de lado sobre la mesa. Mide sus lados con una regla y escríbelos.';
  }

  @override
  String get projectorMeasuredWidth => 'Ancho medido';

  @override
  String get projectorMeasuredHeight => 'Alto medido';

  @override
  String get projectorApply => 'Aplicar';

  @override
  String get projectorReset => 'Restablecer';

  @override
  String get projectorNothing => 'Ninguna pieza que proyectar.';

  @override
  String get fabricBought => 'Como se compró';

  @override
  String get fabricWeight => 'Gramaje';

  @override
  String get fabricWidth => 'Ancho';

  @override
  String get fabricPrice => 'Precio / m';

  @override
  String get cutArea => 'Área de corte';

  @override
  String get pieceMass => 'Masa';

  @override
  String get errMarkerTooNarrow =>
      'Una pieza es más ancha que la tela: elige una tela más ancha.';

  @override
  String get errLineOutside =>
      'Una línea dibujada en una pieza ahora se sale de ella: vuelve a meterla en la pieza, o elimínala.';

  @override
  String garmentTotals(int pieces, String area, String mass) {
    String _temp0 = intl.Intl.pluralLogic(
      pieces,
      locale: localeName,
      other: '$pieces piezas',
      one: '1 pieza',
    );
    return '$_temp0 · $area de tela cortada · $mass g';
  }

  @override
  String get fitTip => 'Mostrar dónde aprieta la prenda';

  @override
  String get fitOff => 'Colores de la tela';

  @override
  String get fitStrain => 'Tensión';

  @override
  String get fitGap => 'Distancia al cuerpo';

  @override
  String get fitStrainTitle => 'Tensión: estiramiento respecto al patrón';

  @override
  String get fitGapTitle => 'Distancia al cuerpo';

  @override
  String get fitLoose => 'holgado';

  @override
  String get fitTight => 'ajustado';

  @override
  String fitTightest(String value, String piece) {
    return 'Más ajustado: $value en $piece';
  }

  @override
  String get toolTape => 'Cinta métrica';

  @override
  String get toolTapeHint =>
      'Haz clic en la prenda 3D: su contorno en ese punto, el del cuerpo y la holgura; o un largo entre dos puntos';

  @override
  String get hintTape =>
      'Cinta métrica: haz clic en la prenda 3D para medir su contorno ahí, o en dos puntos para un largo · arrastra para girar la vista · V para terminar';

  @override
  String get tapeHint => 'Haz clic en la prenda drapeada.';

  @override
  String get tapeClose => 'Quitar la cinta';

  @override
  String get tapeHeight => 'Altura';

  @override
  String get tapeGarment => 'Prenda';

  @override
  String get tapeBody => 'Cuerpo';

  @override
  String get tapeEase => 'Holgura';

  @override
  String get tapeGap => 'Distancia aquí';

  @override
  String get tapeOpen =>
      'La prenda no da la vuelta completa aquí: sin holgura.';

  @override
  String get tapeRound => 'Contorno';

  @override
  String get tapeLength => 'Largo';

  @override
  String get tapeFirstPoint =>
      'Haz clic en el primer punto de la prenda drapeada.';

  @override
  String get tapeSecondPoint => 'Haz clic en el segundo punto.';

  @override
  String get tapeAlong => 'Sobre la tela';

  @override
  String get tapeTaut => 'Cinta tensa';

  @override
  String get tapeStraight => 'Recta';

  @override
  String get tapeNotJoined => 'La tela no une estos puntos: solo en recta.';

  @override
  String get printTitle => 'Estampado';

  @override
  String get printHint => 'Sigue el hilo de cada pieza, a tamaño real.';

  @override
  String get printNone => 'Sin estampado';

  @override
  String get printStripes => 'Rayas';

  @override
  String get printGingham => 'Vichy';

  @override
  String get printDots => 'Lunares';

  @override
  String get printTwill => 'Sarga';

  @override
  String get printImage => 'Tu imagen (PNG, JPEG)…';

  @override
  String get printImages => 'Imágenes';

  @override
  String get printMissing =>
      'No se puede leer la imagen: se muestra el color liso.';

  @override
  String get printWidth => 'Ancho del motivo';

  @override
  String get printAngle => 'Ángulo respecto al hilo';

  @override
  String get reliefTitle => 'Relieve';

  @override
  String get reliefHint =>
      'Los relieves de los hilos, vistos de cerca y en las fotos.';

  @override
  String reliefFabric(String weave) {
    return 'De la tela ($weave)';
  }

  @override
  String get reliefPlain => 'Tafetán';

  @override
  String get reliefTwill => 'Sarga';

  @override
  String get reliefSatin => 'Satén';

  @override
  String get reliefKnit => 'Punto';

  @override
  String get reliefNone => 'Liso';

  @override
  String get reliefImages => 'Tus mapas…';

  @override
  String get reliefNormalPick => 'Mapa de normales (PNG, JPEG)';

  @override
  String get reliefRoughnessPick => 'Mapa de rugosidad (opcional)';

  @override
  String get reliefStrength => 'Intensidad';

  @override
  String get piecePrint => 'Estampado en esta pieza';

  @override
  String get piecePrintAcross => 'Mover a lo ancho';

  @override
  String get piecePrintUp => 'Mover arriba';

  @override
  String get piecePrintTurn => 'Girar';

  @override
  String get errTextureFormat => 'Este archivo no es una imagen PNG o JPEG.';

  @override
  String get errTextureBad => 'Esta imagen no se puede leer.';

  @override
  String get errTextureTooLarge =>
      'Esta imagen es demasiado grande (16384 píxeles de lado como máximo).';

  @override
  String get toolTrims => 'Avíos';

  @override
  String get toolButton => 'Botón';

  @override
  String get toolButtonHint =>
      'Haz clic donde va el botón y luego donde se abrocha: el extremo del ojal, en la pieza que monta encima';

  @override
  String get toolZipper => 'Cremallera';

  @override
  String get toolZipperHint =>
      'Haz clic en un borde cerca del extremo inferior de la cremallera y luego en el borde al que se une';

  @override
  String get toastButtonAdded => 'Botón añadido.';

  @override
  String get toastZipperAdded => 'Cremallera añadida.';

  @override
  String get buttonClickPiece => 'Haz clic en una pieza.';

  @override
  String get trimsTitle => 'Botones y cremalleras';

  @override
  String trimButton(String size) {
    return 'Botón · $size';
  }

  @override
  String trimButtonhole(String size, String piece) {
    return 'Ojal · botón de $size en $piece';
  }

  @override
  String get trimButtoned => 'Abrochado';

  @override
  String trimZipper(String length) {
    return 'Cremallera · $length';
  }

  @override
  String get trimOpen => 'Apertura';

  @override
  String get buttonAll => 'Abrochar todo';

  @override
  String get unbuttonAll => 'Desabrochar todo';

  @override
  String get trimRemove => 'Quitar';

  @override
  String get tpTrim => 'Avío';

  @override
  String get tpTrimSize => 'Tamaño';

  @override
  String get tpQuantity => 'Cantidad';

  @override
  String get tpPlacement => 'En';

  @override
  String get tpButton => 'Botón';

  @override
  String get tpZipper => 'Cremallera';

  @override
  String get errOutsidePiece => 'Ponlo dentro de la pieza.';

  @override
  String get bodyMenuMeasurements => 'Ajustes del cuerpo…';

  @override
  String get bodyMenuImport => 'Importar cuerpo…';

  @override
  String get bodyMenuCheck => 'Revisar cuerpo…';

  @override
  String get bodyMenuPoints => 'Mostrar puntos de colocación';

  @override
  String get bodyMenuBuiltin => 'Usar el cuerpo integrado';

  @override
  String get bodyFiles => 'Cuerpos 3D (OBJ, glTF, GLB, PLY, STL)';

  @override
  String get bodyImported => 'Cuerpo importado: revísalo antes de drapear.';

  @override
  String get bodyBuiltinBack => 'De vuelta al cuerpo integrado.';

  @override
  String get bodyCheckTitle => 'Revisar cuerpo';

  @override
  String bodyCheckSummary(String file, String triangles, String height) {
    return '$file · $triangles triángulos · $height m de alto';
  }

  @override
  String get bodyCheckReady => 'Se puede drapear sobre él.';

  @override
  String get bodyCheckNotReady =>
      'Aún no se puede drapear sobre él: mira abajo.';

  @override
  String get bodyCheckAllGood => 'Nada que corregir.';

  @override
  String get bodyReading => 'Cómo se lee el archivo';

  @override
  String get bodyUnits => 'Unidades';

  @override
  String get unitMetres => 'Metros';

  @override
  String get unitCentimetres => 'Centímetros';

  @override
  String get unitMillimetres => 'Milímetros';

  @override
  String get unitInches => 'Pulgadas';

  @override
  String unitOther(String metres) {
    return '$metres m por unidad';
  }

  @override
  String get bodyUp => 'Eje vertical';

  @override
  String get bodyTurn => 'Giro';

  @override
  String get bodyPoints => 'Puntos de colocación';

  @override
  String bodyPointsHint(String unit) {
    return 'Dentro del cuerpo, en $unit: lateral (izquierda +), altura, profundidad (delante +). Arrástralos en la vista 3D con Cuerpo › Mostrar puntos de colocación.';
  }

  @override
  String get bodyGuessAgain => 'Volver a estimar';

  @override
  String get bodyHasWarnings => 'Hay cosas que revisar en el cuerpo.';

  @override
  String get pointChest => 'Pecho';

  @override
  String get pointWaist => 'Cintura';

  @override
  String get pointHips => 'Cadera';

  @override
  String get pointCrotch => 'Entrepierna';

  @override
  String get pointLeftShoulder => 'Hombro izquierdo';

  @override
  String get pointLeftElbow => 'Codo izquierdo';

  @override
  String get pointLeftWrist => 'Muñeca izquierda';

  @override
  String get pointRightShoulder => 'Hombro derecho';

  @override
  String get pointRightElbow => 'Codo derecho';

  @override
  String get pointRightWrist => 'Muñeca derecha';

  @override
  String get pointLeftThigh => 'Muslo izquierdo';

  @override
  String get pointLeftShin => 'Espinilla izquierda';

  @override
  String get pointRightThigh => 'Muslo derecho';

  @override
  String get pointRightShin => 'Espinilla derecha';

  @override
  String checkFileUnavailable(String file) {
    return 'El archivo del cuerpo $file falta o ha cambiado: impórtalo de nuevo.';
  }

  @override
  String checkMeshOpen(int holes, int edges) {
    String _temp0 = intl.Intl.pluralLogic(
      holes,
      locale: localeName,
      other:
          '$holes agujeros en la superficie ($edges aristas abiertas): cerrados',
      one: '1 agujero en la superficie ($edges aristas abiertas): cerrado',
    );
    return '$_temp0 para la tela lo mejor posible.';
  }

  @override
  String checkMeshNonManifold(String edges) {
    return '$edges aristas están compartidas por más de dos triángulos.';
  }

  @override
  String checkMeshPieces(String pieces) {
    return '$pieces partes sueltas además del cuerpo.';
  }

  @override
  String checkMeshHeavy(String triangles) {
    return '$triangles triángulos: las vistas y el drapeado irán más lentos.';
  }

  @override
  String checkMeshCoarse(String triangles) {
    return 'Solo $triangles triángulos: el cuerpo se verá facetado.';
  }

  @override
  String checkMeshReoriented(String triangles) {
    return 'Se giraron $triangles triángulos para que miren hacia fuera como sus vecinos.';
  }

  @override
  String get checkMeshInsideOut =>
      'La superficie miraba hacia dentro: se ha girado.';

  @override
  String checkMeshDegenerate(String triangles) {
    return 'Se ignoran $triangles triángulos planos.';
  }

  @override
  String checkScaleHeight(String height) {
    return '$height m de alto: ¿son correctas las unidades?';
  }

  @override
  String get checkOrientationUp =>
      'El cuerpo es más ancho que alto: ¿es correcto el eje vertical?';

  @override
  String get checkOrientationFacing =>
      'Los pies apuntan hacia atrás: gira el cuerpo 180°.';

  @override
  String checkPointsOutside(String point) {
    return '$point está fuera del cuerpo.';
  }

  @override
  String checkPointsSide(String point) {
    return '$point está en el lado equivocado del cuerpo.';
  }

  @override
  String checkMeasurementsClamped(String measurement) {
    return 'Una medida ($measurement) estaba fuera de rango y se ajustó al rango.';
  }

  @override
  String get checkMotionFileSkeleton =>
      'Se mueve con el esqueleto propio del archivo.';

  @override
  String get checkMotionPoints =>
      'Se mueve con un esqueleto situado por los puntos de colocación: muévelos si una extremidad se dobla donde no debe.';

  @override
  String errModelMalformed(String format, String detail) {
    return 'Este archivo $format no se puede leer: $detail';
  }

  @override
  String get errModelExternalBuffers =>
      'Este glTF guarda sus datos en archivos aparte: guárdalo como un único .glb.';

  @override
  String errModelCompressed(String extension) {
    return 'Este glTF está comprimido ($extension): guárdalo sin compresión.';
  }

  @override
  String get errModelEmpty => 'Este archivo no contiene triángulos.';

  @override
  String errModelTooLarge(String triangles, String limit) {
    return 'Este cuerpo tiene $triangles triángulos, más de $limit: simplifícalo antes.';
  }

  @override
  String errBodyUnavailable(String file) {
    return 'El archivo del cuerpo $file falta o ha cambiado: impórtalo de nuevo.';
  }

  @override
  String get errNoImportedBody => 'El avatar no tiene ningún cuerpo importado.';

  @override
  String get exportModel => 'Para programas 3D…';

  @override
  String get modelTitle => 'Exportar la prenda en 3D';

  @override
  String get modelIntro =>
      'La prenda tal como la muestra la vista 3D, para Blender, Maya, 3ds Max y otros programas 3D.';

  @override
  String get modelGltfHint =>
      'Un solo archivo .glb con las piezas, los colores, el estampado y el relieve de la tela. La mejor opción para Blender.';

  @override
  String get modelUsdHint =>
      'El formato abierto del cine y los estudios 3D, para Maya, 3ds Max, Blender y Unreal. Un solo archivo .usdz con las piezas, los colores, el estampado y el relieve.';

  @override
  String get modelObjHint =>
      'Se lee casi en todas partes. Piezas, colores y estampado; el archivo de material y las imágenes se guardan al lado.';

  @override
  String get modelStlHint =>
      'Solo triángulos, en milímetros, para impresión 3D: sin colores ni pelo. La tela no tiene grosor.';

  @override
  String get modelFbxHint =>
      'Para programas que no leen nada mejor. Lo convierte el Blender instalado en este ordenador, en unos segundos.';

  @override
  String get modelMovement => 'Movimiento';

  @override
  String get modelFps => 'imágenes por segundo';

  @override
  String get modelMovementHint =>
      'La tela se simula mientras el cuerpo se mueve, a partir del drapeado que ves: cuenta alrededor de un minuto para unos segundos de movimiento, y de 10 a 20 MB por segundo.';

  @override
  String get errBlenderMissing =>
      'FBX necesita Blender, que no se ha encontrado en este ordenador. Instálalo gratis desde blender.org o exporta en glTF.';

  @override
  String errBlenderFailed(String detail) {
    return 'Blender no ha podido convertir la prenda: $detail';
  }

  @override
  String get exportGame => 'Para un motor de juegos (glTF)…';

  @override
  String get gameTitle => 'Exportar para un motor de juegos';

  @override
  String get gameIntro =>
      'La prenda tal como la muestra la vista 3D, en un solo archivo GLB: niveles de detalle más ligeros, sus arrugas horneadas en mapas de normales, y moviéndose con el esqueleto del cuerpo.';

  @override
  String get gameEngine => 'Motor';

  @override
  String get gameGeneric => 'Genérico';

  @override
  String get gameLods => 'Niveles de detalle';

  @override
  String get gameLodsHint =>
      'Porcentajes de los triángulos, el primero 100: por ejemplo 100, 50, 20. Los bordes de las piezas nunca se mueven.';

  @override
  String get gameNormalMap => 'Mapa de normales';

  @override
  String get gameNoMap => 'Ninguno';

  @override
  String get gameNormalMapHint =>
      'Las arrugas de la prenda completa, horneadas para cada nivel más ligero.';

  @override
  String get gameSides => 'Caras traseras';

  @override
  String get gameDoubleSided => 'Doble cara';

  @override
  String get gameThickness => 'Grosor';

  @override
  String get gameThicknessMm => 'Grosor';

  @override
  String get gameSkin => 'Vincular al esqueleto del cuerpo';

  @override
  String get gameSkinHint =>
      'La prenda se mueve con el cuerpo, con los movimientos integrados y los movimientos capturados del proyecto como animaciones.';

  @override
  String get gameAvatar => 'Incluir el cuerpo';

  @override
  String get gameExport => 'Exportar…';

  @override
  String get mm => 'mm';

  @override
  String get errLods =>
      'Niveles de detalle: empieza en 100 y baja, cada uno mayor que 0, cinco como máximo.';

  @override
  String get errTextureSize =>
      'Elige sin mapa, o una potencia de dos de 256 a 4096.';

  @override
  String get errNoSkeleton =>
      'No hay avatar al que vincular la prenda: exporta sin vincular.';

  @override
  String get errNoBodyToMove =>
      'Este proyecto no tiene un cuerpo que pueda moverse: exporta la prenda quieta.';

  @override
  String get motionImport => 'Importar un movimiento capturado…';

  @override
  String get motionFiles => 'Capturas de movimiento (BVH)';

  @override
  String errMotionFormat(String detail) {
    return 'Este archivo BVH no se puede leer: $detail';
  }

  @override
  String errMotionSkeleton(String bone) {
    return 'El esqueleto de este movimiento no tiene articulación para: $bone.';
  }

  @override
  String errMotionTooShort(String seconds) {
    return 'Este movimiento es demasiado corto: necesita al menos $seconds s.';
  }

  @override
  String get motionLibrary => 'Biblioteca de movimientos';

  @override
  String get motionLibraryMenu => 'Biblioteca de movimientos…';

  @override
  String get motionLibrarySubtitle =>
      'Movimientos capturados (archivos BVH) que puedes usar en cualquier proyecto.';

  @override
  String get motionLibraryEmpty =>
      'Aún no hay movimientos: añade archivos BVH aquí, o añade un movimiento a la biblioteca al importarlo.';

  @override
  String get motionLibraryAdd => 'Añadir archivos…';

  @override
  String get motionLibraryPlay => 'Reproducir en el avatar';

  @override
  String motionLibraryDeleteConfirm(String name) {
    return '¿Eliminar “$name” de la biblioteca? Los proyectos que lo usan conservan su copia.';
  }

  @override
  String get motionImported => 'Movimiento importado al proyecto.';

  @override
  String get motionAddToLibrary => 'Añadir a biblioteca';

  @override
  String motionAddedToLibrary(String name) {
    return 'Añadido a la biblioteca: $name';
  }

  @override
  String errLibraryName(String name) {
    return '“$name” no sirve como nombre de movimiento: evita / \\ : * ? \" < > | y un punto al principio o al final.';
  }

  @override
  String errLibraryExists(String name) {
    return 'La biblioteca ya tiene un movimiento llamado “$name”.';
  }

  @override
  String errLibraryMissing(String name) {
    return 'La biblioteca ya no tiene ningún movimiento llamado “$name”.';
  }

  @override
  String errLibraryIo(String detail) {
    return 'No se puede leer ni escribir la biblioteca de movimientos: $detail';
  }

  @override
  String get barElastic => 'Elástico';

  @override
  String get barElasticHint =>
      'Cose un elástico a lo largo de este borde: frunce al drapear.';

  @override
  String get barShirring => 'Fruncido elástico';

  @override
  String get barShirringHint =>
      'Filas de elástico a lo ancho de la pieza, paralelas a este borde.';

  @override
  String get elasticTitle => 'Elástico';

  @override
  String get elasticRatio => 'Largo en reposo';

  @override
  String get elasticWidth => 'Ancho';

  @override
  String get shirringTitle => 'Fruncido elástico';

  @override
  String get shirringRows => 'Filas';

  @override
  String get shirringFirst => 'Primera fila desde el borde';

  @override
  String get shirringGap => 'Entre filas';

  @override
  String get detailsTitle => 'Detalles de confección';

  @override
  String detailElastic(String length, String width) {
    return 'Elástico · $length, $width de ancho';
  }

  @override
  String get tpElastic => 'Elástico';

  @override
  String get tpElasticBySize => 'Elástico por prenda y talla (cm)';

  @override
  String get errHasElastic => 'Este tramo ya tiene un elástico.';

  @override
  String get barTopstitch => 'Pespunte';

  @override
  String get barTopstitchHint =>
      'Filas de puntadas a lo largo de este borde, vistas por el derecho.';

  @override
  String get topstitchTitle => 'Pespunte';

  @override
  String get topstitchRows => 'Filas';

  @override
  String get topstitchDistance => 'Desde el borde';

  @override
  String get topstitchGap => 'Entre filas';

  @override
  String get topstitchStitch => 'Largo de puntada';

  @override
  String get threadNormal => 'Hilo de coser';

  @override
  String get threadHeavy => 'Hilo de pespunte';

  @override
  String detailTopstitch(int rows, String distance, String stitch) {
    String _temp0 = intl.Intl.pluralLogic(
      rows,
      locale: localeName,
      other: '$rows filas',
      one: '1 fila',
    );
    return '$_temp0 · $distance desde el borde, puntadas de $stitch';
  }

  @override
  String get errOtherKind => 'Es otro tipo de detalle.';

  @override
  String get tpTopstitching => 'Pespuntes';

  @override
  String get tpRows => 'Filas';

  @override
  String get tpRowDistance => 'Desde el borde (mm)';

  @override
  String get tpRowGap => 'Entre filas (mm)';

  @override
  String get tpStitch => 'Puntada (mm)';

  @override
  String get tpSpi => 'Puntadas por pulgada';

  @override
  String get tpThread => 'Hilo';

  @override
  String get tpThreadNormal => 'normal';

  @override
  String get tpThreadHeavy => 'grueso';

  @override
  String get tpElastics => 'Elásticos';

  @override
  String get tpRatio => 'Largo en reposo (%)';

  @override
  String get tpElasticWidth => 'Ancho (mm)';

  @override
  String get tpRelaxed => 'En reposo (cm)';

  @override
  String get barInterfacing => 'Entretela';

  @override
  String get barInterfacingHint =>
      'Termoadhiere una entretela en toda la pieza: más rígida, mantiene su forma.';

  @override
  String get barInterfacingBandHint =>
      'Termoadhiere una entretela en una banda a lo largo de este borde (una vista, una pretina).';

  @override
  String get interfacingTitle => 'Entretela';

  @override
  String get interfacingWidth => 'Ancho de banda';

  @override
  String get interfacingLight => 'ligera';

  @override
  String get interfacingMedium => 'media';

  @override
  String get interfacingHeavy => 'gruesa';

  @override
  String detailInterfacing(String weight, String area) {
    return 'Entretela $weight · $area';
  }

  @override
  String get errNotClosed => 'Usa una línea cerrada en esta pieza.';

  @override
  String get tpInterfacing => 'Entretela';

  @override
  String get tpInterfacingFabric => 'Tipo';

  @override
  String get tpInterfacingWeight => 'Peso';

  @override
  String get tpInterfacingArea => 'Área (m²)';

  @override
  String get tpWoven => 'tejida';

  @override
  String get tpNonWoven => 'no tejida';

  @override
  String get tpKnit => 'de punto';

  @override
  String get barQuilting => 'Acolchado';

  @override
  String get barQuiltingHint =>
      'Acolcha la pieza sobre una guata: se abomba entre las líneas de pespunte.';

  @override
  String get quiltingTitle => 'Acolchado';

  @override
  String get quiltingSpacing => 'Entre líneas';

  @override
  String get quiltingLoft => 'Guata';

  @override
  String get quiltingDiamonds => 'rombos';

  @override
  String get quiltingChannels => 'canales';

  @override
  String detailQuilting(String pattern, String spacing, String loft) {
    return 'Acolchado en $pattern · cada $spacing, guata de $loft';
  }

  @override
  String get tpPadding => 'Guata';

  @override
  String get tpLoft => 'Grosor (mm)';

  @override
  String get tpPaddingWeight => 'Gramaje (g/m²)';

  @override
  String get tpQuilting => 'Acolchado';

  @override
  String get tpPatternKind => 'Dibujo';

  @override
  String get tpAngle => 'Ángulo (°)';

  @override
  String get tpSpacing => 'Separación (mm)';

  @override
  String get templateJeans => 'Vaqueros';

  @override
  String get templateJeansBlurb =>
      'Denim, cinco bolsillos, canesú trasero, bragueta y trabillas.';

  @override
  String get templateShorts => 'Pantalón corto';

  @override
  String get templateShortsBlurb =>
      'La base del pantalón, hasta un palmo sobre la rodilla.';

  @override
  String get libraryOpen => 'Desde la biblioteca…';

  @override
  String get libraryManage => 'Biblioteca';

  @override
  String get libraryManageSubtitle =>
      'Tus propios patrones: renómbralos, expórtalos o elimínalos, o importa uno. Guarda aquí una prenda desde su tarjeta en un proyecto, y añade desde aquí un patrón a un proyecto.';

  @override
  String get libraryTitle => 'Biblioteca de patrones';

  @override
  String get librarySubtitle =>
      'Haz clic en un patrón para añadirlo a este proyecto, trazado para su cuerpo. Guarda aquí tus propias prendas desde su tarjeta.';

  @override
  String get libraryKindTops => 'Partes de arriba';

  @override
  String get libraryKindBottoms => 'Partes de abajo';

  @override
  String get libraryKindDresses => 'Vestidos y faldas';

  @override
  String get libraryKindAccessories => 'Accesorios';

  @override
  String get libraryMine => 'Mis patrones';

  @override
  String get libraryMineEmpty =>
      'Aún ninguno: guarda una prenda desde su tarjeta (el botón del marcador) para añadirla a otros proyectos.';

  @override
  String get libraryImport => 'Importar…';

  @override
  String get libraryTabMine => 'Biblioteca';

  @override
  String get libraryTabOnline => 'En línea';

  @override
  String get libraryOnlineSubtitle =>
      'Patrones del sitio de Rustle3D, de uso libre. Haz clic en uno para añadirlo: queda en Mis patrones y funciona sin conexión.';

  @override
  String get libraryOnlineManageSubtitle =>
      'Patrones del sitio de Rustle3D, de uso libre. Haz clic en uno para descargarlo en Mis patrones, donde funciona sin conexión.';

  @override
  String get libraryOnlineEmpty => 'Aún no hay patrones en línea.';

  @override
  String get libraryOnlineRetry => 'Reintentar';

  @override
  String get libraryOnlineNewer => 'Requiere un Rustle3D más nuevo';

  @override
  String get libraryOnlineAdded => 'En Mis patrones';

  @override
  String get libraryOnlineUpdate => 'Actualización disponible';

  @override
  String get libraryExport => 'Exportar…';

  @override
  String get libraryPatternFiles => 'Patrones Rustle3D (.r3dp)';

  @override
  String libraryDeleteConfirm(String name) {
    return '¿Eliminar “$name” de la biblioteca? Los proyectos a los que se añadió conservan sus prendas.';
  }

  @override
  String libraryReplaceConfirm(String name) {
    return 'La biblioteca ya tiene un patrón llamado “$name”. ¿Reemplazarlo?';
  }

  @override
  String get libraryReplace => 'Reemplazar';

  @override
  String get librarySave => 'Guardar en biblioteca';

  @override
  String get librarySaveTitle => 'Guardar en la biblioteca de patrones';

  @override
  String get librarySaveName => 'Nombre';

  @override
  String get librarySaveKind => 'Tipo';

  @override
  String librarySaved(String name) {
    return 'Guardado en la biblioteca como “$name”.';
  }

  @override
  String get busyLibraryAdd => 'Añadiendo el patrón';

  @override
  String get errLibraryNone => 'No hay biblioteca de patrones configurada.';

  @override
  String errPatternExists(String name) {
    return 'La biblioteca ya tiene un patrón llamado “$name”.';
  }

  @override
  String errPatternMissing(String name) {
    return 'La biblioteca ya no tiene ningún patrón llamado “$name”.';
  }

  @override
  String get templateSweatshirt => 'Sudadera';

  @override
  String get templateSweatshirtBlurb =>
      'Sudadera sin capucha: cuello redondo, puños y bajo fruncidos.';

  @override
  String get templateBodysuit => 'Body de bebé';

  @override
  String get templateBodysuitBlurb =>
      'Punto, mangas cortas, cerrado bajo la entrepierna.';

  @override
  String get templatePyjama => 'Pijama';

  @override
  String get templatePyjamaBlurb =>
      'Dos prendas de punto: la de arriba sobre el pantalón.';

  @override
  String get templatePyjamaTop => 'Camisa de pijama';

  @override
  String get templatePyjamaTopBlurb =>
      'Holgada, mangas largas fruncidas en las muñecas.';

  @override
  String get templatePyjamaBottoms => 'Pantalón de pijama';

  @override
  String get templatePyjamaBottomsBlurb =>
      'Holgado, sin cierre: cintura elástica, abierto en los tobillos.';

  @override
  String get templateJoggingSuit => 'Chándal';

  @override
  String get templateJoggingSuitBlurb =>
      'Jogger y una sudadera encima: dos prendas.';

  @override
  String get bodyAdult => 'Adulto';

  @override
  String get bodyChild => 'Infantil';

  @override
  String get bodyAge => 'Edad';

  @override
  String get bodyAgeYears => 'años';

  @override
  String get bodyGirl => 'Niña';

  @override
  String get bodyBoy => 'Niño';

  @override
  String get chartGirls => 'Niñas';

  @override
  String get chartBoys => 'Niños';

  @override
  String get chartBabies => 'Bebés';

  @override
  String get libraryKindChildren => 'Bebés y niños';

  @override
  String presetGirls(String size) {
    return 'Niña $size años';
  }

  @override
  String presetBoys(String size) {
    return 'Niño $size años';
  }

  @override
  String presetBaby(String months) {
    return 'Bebé $months meses';
  }

  @override
  String get newProjectTitle => 'Nuevo proyecto';

  @override
  String get kindWorn => 'Prenda';

  @override
  String get kindWornBlurb => 'Se lleva: drapeada sobre un cuerpo';

  @override
  String get kindObject => 'Objeto';

  @override
  String get kindObjectBlurb => 'Sin cuerpo: una bolsa, un cojín, un accesorio';

  @override
  String get garmentSizes => 'Medidas de la prenda';

  @override
  String get templateCushion => 'Cojín';

  @override
  String get templateCushionBlurb =>
      'Dos cuadrados cosidos alrededor, rellenos.';

  @override
  String sizeYears(String age) {
    return '$age años';
  }

  @override
  String sizeMonths(String months) {
    return '$months meses';
  }

  @override
  String get bodySize => 'Talla';

  @override
  String get silhouette => 'Silueta';

  @override
  String get silhouetteBalanced => 'Estándar';

  @override
  String get silhouetteBalancedHint => 'Las proporciones de la tabla de tallas';

  @override
  String get silhouetteHourglass => 'Reloj de arena';

  @override
  String get silhouetteHourglassHint => 'Cintura marcada';

  @override
  String get silhouettePear => 'Pera';

  @override
  String get silhouettePearHint => 'Cadera más ancha que el busto';

  @override
  String get silhouetteStraight => 'Recta';

  @override
  String get silhouetteStraightHint => 'Poca cintura, cadera más estrecha';

  @override
  String get silhouetteRound => 'Redonda';

  @override
  String get silhouetteRoundHint => 'Más ancha en la cintura';

  @override
  String get silhouetteInverted => 'Triángulo invertido';

  @override
  String get silhouetteInvertedHint =>
      'Cadera más estrecha bajo un pecho ancho';

  @override
  String get silhouetteSlim => 'Delgada';

  @override
  String get silhouetteSlimHint => 'Más delgada que la tabla para esta edad';

  @override
  String get silhouetteSturdy => 'Robusta';

  @override
  String get silhouetteSturdyHint => 'Más ancha que la tabla para esta edad';

  @override
  String get myBodies => 'Mis cuerpos';

  @override
  String get myBodiesTip => 'Empezar desde uno de tus cuerpos guardados';

  @override
  String chartMeasurements(String chart) {
    return 'Medidas de la tabla de tallas $chart: cámbialas si quieres.';
  }

  @override
  String get typedMeasurements => 'Tus medidas.';

  @override
  String typedNearestSize(String size) {
    return 'Tus medidas corresponden a una talla $size.';
  }

  @override
  String nearestSizeOn(String size, String chart) {
    return 'Talla más cercana: $size ($chart)';
  }

  @override
  String get stuffing => 'Relleno';

  @override
  String get stuffingNone => 'Ninguno';

  @override
  String get stuffingFirm => 'Firme';

  @override
  String get stuffingHint =>
      'Solo se rellenan las partes cerradas por todo el contorno (un cojín, un juguete); una bolsa abierta mantiene la forma de sus costuras.';

  @override
  String get objectTitle => 'Objeto';

  @override
  String get objectSubtitle =>
      'Sin cuerpo: en 3D el objeto flota sin peso, con la forma que le dan sus costuras.';

  @override
  String get objectWear => 'Llevarlo en un cuerpo';

  @override
  String get objectMade =>
      'El proyecto es ahora un objeto: sin cuerpo, sin peso en 3D.';

  @override
  String get bodyMenuObject => 'Convertir en objeto (sin cuerpo)';

  @override
  String get errObject =>
      'Este proyecto es un objeto, sin cuerpo: ponlo antes sobre un cuerpo.';

  @override
  String get inch => 'in';

  @override
  String get metre => 'm';

  @override
  String get yard => 'yd';

  @override
  String get sizeSystemEu => 'EU';

  @override
  String get sizeSystemUs => 'US';

  @override
  String get sizeSystemUk => 'UK';

  @override
  String get sizeSystemLetters => 'S·M·L';

  @override
  String get sizeSystemTip =>
      'Cómo se escriben las tallas: europea (38), estadounidense (6), británica (10) o letras (M). Se recuerda para la próxima vez.';

  @override
  String get unitsTip =>
      'Longitudes en centímetros o pulgadas. Se recuerda para la próxima vez.';

  @override
  String get versions => 'Versiones';

  @override
  String get versionsTip =>
      'Guarda el proyecto tal como está ahora, o vuelve a una versión guardada';

  @override
  String get versionsHint =>
      'Guarda una versión antes de probar algo nuevo: un clic devuelve el proyecto a ella. Al volver atrás, el proyecto tal como está ahora también se guarda como versión.';

  @override
  String get versionName => 'Nombre (opcional)';

  @override
  String get versionSave => 'Guardar una versión';

  @override
  String get versionsNone => 'Aún no hay versiones.';

  @override
  String versionBefore(String name) {
    return 'Antes de volver a “$name”';
  }

  @override
  String get versionRestore => 'Volver';

  @override
  String versionRestoreConfirm(String name) {
    return '¿Volver a “$name”? El proyecto tal como está ahora se guarda como versión, así que no se pierde nada.';
  }

  @override
  String versionRestored(String name) {
    return 'De vuelta a “$name”. El estado que dejaste se guarda en Versiones.';
  }

  @override
  String errVersionMissing(String id) {
    return 'Este proyecto no tiene la versión $id.';
  }

  @override
  String get measureFabric => 'Medir mi tela…';

  @override
  String get measuredFabricInUse => 'Tela medida';

  @override
  String get measureFabricTitle => 'Mi tela, medida';

  @override
  String get measureFabricIntro =>
      'Todo opcional: lo que dejes vacío conserva el valor de la tela.';

  @override
  String measureFitted(String values) {
    return 'En el drapeado: $values';
  }

  @override
  String get measureWeighed => 'Peso';

  @override
  String get measureWeighedHow => 'Pesa un rectángulo de 20 × 20 cm o más.';

  @override
  String get measureStretchWarp => 'Estiramiento al hilo';

  @override
  String get measureStretchWeft => 'Estiramiento a contrahilo';

  @override
  String get measureStretchBias => 'Estiramiento al bies';

  @override
  String get measureStretchHow =>
      'Cuelga una tira de 5 cm de ancho con dos marcas a 20 cm y añade pesos en la parte inferior.';

  @override
  String get measureBendWarp => 'Flexión al hilo';

  @override
  String get measureBendWeft => 'Flexión a contrahilo';

  @override
  String get measureBendHow =>
      'Empuja una tira sobre el borde de una mesa hasta que su punta caiga más o menos la mitad del voladizo.';

  @override
  String get measureLength => 'Largo';

  @override
  String get measureWidth => 'Ancho';

  @override
  String get measureMass => 'Masa';

  @override
  String get measureMarks => 'Entre marcas';

  @override
  String get measureMarksUnloaded => 'Marcas, sin peso';

  @override
  String measureLoad(int n) {
    return 'Peso $n';
  }

  @override
  String get measureOverhang => 'Voladizo';

  @override
  String get measureDrop => 'Caída de punta';

  @override
  String get measureFitStretch => 'Estiramiento';

  @override
  String get measureFitShear => 'Cizallamiento';

  @override
  String get measureFitBending => 'Flexión';

  @override
  String measureIncomplete(String tests) {
    return 'Rellena todas las lecturas de estas pruebas, o ninguna: $tests.';
  }

  @override
  String get measureUse => 'Usar';

  @override
  String get measureForget => 'Olvidar';

  @override
  String get errNotStretched => 'La tira debe estirarse con al menos un peso.';

  @override
  String errFitted(String value, String min, String max) {
    return 'Estas lecturas dan $value, fuera de lo posible para una tela ($min–$max): revísalas.';
  }

  @override
  String get errBiasTooStiff =>
      'La tira al bies se estira menos de lo que permite el hilo: revisa sus lecturas.';

  @override
  String get errTooLimp =>
      'La tira cuelga como si estuviera lacia: empújala menos sobre el borde.';

  @override
  String get poseTitle => 'Postura';

  @override
  String get poseMenu => 'Postura…';

  @override
  String get poseSubtitle =>
      'Dobla las articulaciones del avatar con los deslizadores. La vista 3D lo sigue mientras arrastras; al soltar se fija la postura.';

  @override
  String get poseNote =>
      'Una postura sustituye cualquier movimiento. Elige un movimiento en el menú de la vista 3D para volver a mover el avatar; «Quieto» mantiene la postura.';

  @override
  String get posePresets => 'Posturas';

  @override
  String get poseStanding => 'De pie';

  @override
  String get poseArmsDown => 'Brazos abajo';

  @override
  String get poseKneeLeft => 'Rodilla izquierda doblada';

  @override
  String get poseKneeRight => 'Rodilla derecha doblada';

  @override
  String get poseSitting => 'Sentado';

  @override
  String get poseReset => 'Restablecer postura';

  @override
  String get poseMirror => 'Reflejar izquierda y derecha';

  @override
  String get poseResting => 'En reposo';

  @override
  String get poseCustom => 'Con postura';

  @override
  String get poseGroupLeftLeg => 'Pierna izquierda';

  @override
  String get poseGroupRightLeg => 'Pierna derecha';

  @override
  String get poseGroupSpine => 'Columna';

  @override
  String get poseGroupLeftArm => 'Brazo izquierdo';

  @override
  String get poseGroupRightArm => 'Brazo derecho';

  @override
  String get poseGroupNeck => 'Cuello';

  @override
  String get poseHipFlex => 'Muslo adelante';

  @override
  String get poseHipAbduct => 'Pierna hacia fuera';

  @override
  String get poseHipRotate => 'Giro de la pierna';

  @override
  String get poseKnee => 'Rodilla';

  @override
  String get poseAnkle => 'Tobillo';

  @override
  String get poseSpineBend => 'Inclinar adelante';

  @override
  String get poseSpineSide => 'Inclinar a la izquierda';

  @override
  String get poseSpineTwist => 'Girar a la izquierda';

  @override
  String get poseShoulderRaise => 'Brazo hacia fuera';

  @override
  String get poseShoulderForward => 'Brazo adelante';

  @override
  String get poseElbow => 'Codo';

  @override
  String get poseNeckFlex => 'Cabeza adelante';
}
