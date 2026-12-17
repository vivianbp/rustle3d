// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class LIt extends L {
  LIt([String locale = 'it']) : super(locale);

  @override
  String get languageTooltip => 'Lingua';

  @override
  String get themeLight => 'Tema chiaro';

  @override
  String get themeDark => 'Tema scuro';

  @override
  String get cancel => 'Annulla';

  @override
  String get create => 'Crea';

  @override
  String get save => 'Salva';

  @override
  String get apply => 'Applica';

  @override
  String get delete => 'Elimina';

  @override
  String get next => 'Avanti';

  @override
  String get skip => 'Salta';

  @override
  String get start => 'Inizia';

  @override
  String get gotIt => 'Ho capito';

  @override
  String get cm => 'cm';

  @override
  String get keyCtrl => 'Ctrl';

  @override
  String get keyAlt => 'Alt';

  @override
  String get keyShift => 'Maiusc';

  @override
  String get keyDelete => 'Canc';

  @override
  String get startTitle => 'Cosa vuoi creare?';

  @override
  String get templateTShirt => 'T-shirt';

  @override
  String get templateTShirtBlurb =>
      'Davanti, dietro e maniche corte, in jersey.';

  @override
  String get templateShirt => 'Camicia';

  @override
  String get templateShirtBlurb =>
      'Maniche lunghe con polsini e collo alla coreana.';

  @override
  String get templateTrousers => 'Pantaloni';

  @override
  String get templateTrousersBlurb => 'Gambe dritte, dalla vita alla caviglia.';

  @override
  String get templateHoodie => 'Felpa con cappuccio';

  @override
  String get templateHoodieBlurb =>
      'In jersey, maniche lunghe, cappuccio, polsi e orlo arricciati.';

  @override
  String get templateJoggers => 'Pantaloni da tuta';

  @override
  String get templateJoggersBlurb =>
      'In jersey, da infilare: vita e caviglie elastiche.';

  @override
  String get templateLeggings => 'Leggings';

  @override
  String get templateLeggingsBlurb =>
      'In jersey, aderenti: si tendono sulle gambe, fino alle caviglie.';

  @override
  String get templateDress => 'Abito';

  @override
  String get templateDressBlurb =>
      'Senza maniche, leggermente sagomato, al ginocchio.';

  @override
  String get templateStraightSkirt => 'Gonna dritta';

  @override
  String get templateStraightSkirtBlurb =>
      'Aderente sui fianchi, dalla vita al ginocchio.';

  @override
  String get templateALineSkirt => 'Gonna svasata';

  @override
  String get templateALineSkirtBlurb =>
      'Si allarga dolcemente dai fianchi all’orlo.';

  @override
  String get templateCircleSkirt => 'Gonna a ruota';

  @override
  String get templateCircleSkirtBlurb =>
      'Due semicerchi su un cinturino: cade in pieghe.';

  @override
  String get templateToteBag => 'Borsa shopper';

  @override
  String get templateToteBagBlurb =>
      'Due pezzi e quattro cuciture: l’inizio più facile.';

  @override
  String get sectionNew => 'Nuovo';

  @override
  String get openFromDisk => 'Apri…';

  @override
  String get open => 'Apri';

  @override
  String allProjectsCount(int count) {
    return 'Tutti i progetti ($count)';
  }

  @override
  String get projectsFolder => 'Cartella progetti';

  @override
  String get importProject => 'Importa progetto…';

  @override
  String get importProjectTip =>
      'Aggiungi un progetto ricevuto come file di progetto Rustle3D (.r3dz)';

  @override
  String get projectFiles => 'Progetti Rustle3D (.r3dz)';

  @override
  String get projectOptions => 'Opzioni progetto';

  @override
  String get renameProject => 'Rinomina…';

  @override
  String get exportProject => 'Esporta come .r3dz…';

  @override
  String get deleteProject => 'Elimina…';

  @override
  String get renameProjectTitle => 'Rinomina il progetto';

  @override
  String get rename => 'Rinomina';

  @override
  String deleteProjectTitle(String name) {
    return 'Eliminare “$name”?';
  }

  @override
  String get deleteProjectBody =>
      'La cartella del progetto e tutto il suo contenuto (cartamodello, corpo, esportazioni) verranno eliminati da questo computer. L’operazione è irreversibile.';

  @override
  String get deleteProjectConfirm =>
      'Ho capito che questo progetto verrà eliminato definitivamente';

  @override
  String projectDeleted(String name) {
    return '“$name” eliminato.';
  }

  @override
  String projectExported(String name, String file) {
    return '“$name” esportato in $file.';
  }

  @override
  String appVersion(String version) {
    return 'Versione $version';
  }

  @override
  String get updatesLink => 'Aggiornamenti e novità su app.rustle3d.com';

  @override
  String get supportLink => 'Sostieni Rustle3D';

  @override
  String get supportTitle => 'Rustle3D è libero e open source';

  @override
  String get supportText =>
      'Se ti è utile, una donazione aiuta a coprirne i costi: hosting, hardware di test e tempo di sviluppo. In ogni caso tutto resta gratuito.';

  @override
  String get supportDonate => 'Dona';

  @override
  String get supportLater => 'Non ora';

  @override
  String get supportTurnOff => 'Non mostrare più';

  @override
  String updateTitle(String version) {
    return 'Rustle3D $version è disponibile';
  }

  @override
  String get updateText =>
      'Scaricala da app.rustle3d.com e installala sopra questa versione: i tuoi progetti vengono mantenuti.';

  @override
  String get updateDownload => 'Scarica';

  @override
  String get updateSkip => 'Salta questa versione';

  @override
  String get updatesTitle => 'Aggiornamenti';

  @override
  String get updateAuto => 'Cerca aggiornamenti una volta al giorno';

  @override
  String get updateAutoHint =>
      'L’app chiede ad app.rustle3d.com il numero dell’ultima versione, inviando solo la propria versione e il sistema. Non scarica né installa mai nulla da sola.';

  @override
  String get updateCheckNow => 'Controlla ora';

  @override
  String get updateLatest => 'Hai l’ultima versione.';

  @override
  String get updateFailed =>
      'Impossibile raggiungere app.rustle3d.com. Controlla la connessione e riprova.';

  @override
  String get updateCheck => 'Cerca aggiornamenti';

  @override
  String cannotOpen(String target) {
    return 'Impossibile aprire $target.';
  }

  @override
  String get blankProject => 'Progetto vuoto';

  @override
  String get blankProjectBlurb => 'Disegna i tuoi pezzi.';

  @override
  String get untitled => 'Senza titolo';

  @override
  String get recent => 'Recenti';

  @override
  String get recentEmpty =>
      'I tuoi progetti appariranno qui. Vengono salvati mentre lavori, in Documenti › Rustle3D.';

  @override
  String get agoJustNow => 'proprio ora';

  @override
  String agoMinutes(int count) {
    return '$count min fa';
  }

  @override
  String agoHours(int count) {
    return '$count h fa';
  }

  @override
  String get agoYesterday => 'ieri';

  @override
  String agoDays(int count) {
    return '$count giorni fa';
  }

  @override
  String newGarmentTitle(String garment) {
    return 'Nuovo: $garment';
  }

  @override
  String get fieldName => 'Nome';

  @override
  String get fieldBody => 'Corpo';

  @override
  String sizeMustBeNumber(String size, String unit) {
    return '$size deve essere un numero di $unit.';
  }

  @override
  String sizeMustBePositive(String size, String unit) {
    return '$size deve essere un numero positivo di $unit.';
  }

  @override
  String get sizeChest => 'Torace';

  @override
  String get sizeChestHint => 'Intorno al punto più ampio del torace';

  @override
  String get sizeWaist => 'Vita';

  @override
  String get sizeWaistHint => 'Intorno al punto più stretto';

  @override
  String get sizeHips => 'Fianchi';

  @override
  String get sizeHipsHint => 'Intorno al punto più ampio';

  @override
  String get sizeLength => 'Lunghezza';

  @override
  String get sizeLengthHint =>
      'Dal collo all’orlo per i top, dalla vita all’orlo per le gonne, altezza di una borsa';

  @override
  String get sizeSleeve => 'Manica';

  @override
  String get sizeSleeveHint => 'Dalla sommità della spalla';

  @override
  String get sizeWidth => 'Larghezza';

  @override
  String get sizeWidthHint => 'Larghezza della borsa';

  @override
  String get sizeEase => 'Agio';

  @override
  String get sizeEaseHint =>
      'Spazio aggiunto al corpo; sotto 0, tagliato più piccolo del corpo per tendersi su di esso';

  @override
  String get pieceFront => 'Davanti';

  @override
  String get pieceBack => 'Dietro';

  @override
  String get pieceBackLeft => 'Dietro sinistro';

  @override
  String get pieceBackRight => 'Dietro destro';

  @override
  String get pieceSleeveLeft => 'Manica sinistra';

  @override
  String get pieceSleeveRight => 'Manica destra';

  @override
  String pieceNew(int number) {
    return 'Pezzo $number';
  }

  @override
  String pieceMirror(String name) {
    return '$name (speculare)';
  }

  @override
  String get body => 'Corpo';

  @override
  String get bodySubtitle =>
      'Il corpo 3D si adatta a queste misure. Parti da una taglia, poi regola.';

  @override
  String get bodyPreset => 'Modello';

  @override
  String presetWomen(String size) {
    return 'Donna $size';
  }

  @override
  String presetMen(String size) {
    return 'Uomo $size';
  }

  @override
  String get bodyFeminine => 'Corpo femminile';

  @override
  String get bodyMasculine => 'Corpo maschile';

  @override
  String get measHeight => 'Altezza';

  @override
  String get measBust => 'Seno / torace';

  @override
  String measBetween(String measure, String min, String max, String unit) {
    return '$measure deve essere tra $min e $max $unit.';
  }

  @override
  String get presetName => 'Nome del modello';

  @override
  String get saveAsPreset => 'Salva come modello';

  @override
  String get deletePreset => 'Elimina modello';

  @override
  String fittedBody(String height, String bust, String waist, String hips) {
    return 'Corpo adattato: altezza $height · seno $bust · vita $waist · fianchi $hips';
  }

  @override
  String get bodyMore => 'Altre misure';

  @override
  String get bodyMoreHint =>
      'Stimate dalle quattro qui sopra finché non inserisci le tue.';

  @override
  String get bodyTorso => 'Busto';

  @override
  String get bodyArms => 'Braccia';

  @override
  String get bodyLegs => 'Gambe';

  @override
  String get measEstimated => 'stimata';

  @override
  String get measReset => 'Torna alla stima';

  @override
  String get measNeck => 'Collo';

  @override
  String get measNeckHint => 'Intorno alla base del collo';

  @override
  String get measShoulderWidth => 'Larghezza spalle';

  @override
  String get measShoulderWidthHint =>
      'In linea retta sulla schiena, da punta di spalla a punta di spalla';

  @override
  String get measShoulderLength => 'Lunghezza spalla';

  @override
  String get measShoulderLengthHint =>
      'Dal lato del collo alla punta della spalla';

  @override
  String get measUnderbust => 'Sottoseno';

  @override
  String get measUnderbustHint => 'Intorno al torace, appena sotto il seno';

  @override
  String get measBackWaistLength => 'Lunghezza vita dietro';

  @override
  String get measBackWaistLengthHint => 'Dalla nuca alla vita lungo la colonna';

  @override
  String get measFrontWaistLength => 'Lunghezza vita davanti';

  @override
  String get measFrontWaistLengthHint =>
      'Dal lato del collo alla vita, passando sul seno';

  @override
  String get measWaistHeight => 'Altezza vita';

  @override
  String get measWaistHeightHint => 'Dalla vita al pavimento';

  @override
  String get measHipHeight => 'Altezza fianchi';

  @override
  String get measHipHeightHint =>
      'Dal punto più ampio dei fianchi al pavimento';

  @override
  String get measCrotchDepth => 'Altezza cavallo';

  @override
  String get measCrotchDepthHint =>
      'Dalla vita al cavallo (da seduti: fino alla sedia)';

  @override
  String get measArmLength => 'Lunghezza braccio';

  @override
  String get measArmLengthHint =>
      'Dalla punta della spalla all’osso del polso, gomito piegato';

  @override
  String get measUpperArm => 'Giro braccio';

  @override
  String get measUpperArmHint =>
      'Intorno alla parte alta del braccio, nel punto più ampio';

  @override
  String get measWrist => 'Polso';

  @override
  String get measWristHint => 'Intorno al polso';

  @override
  String get measInsideLeg => 'Interno gamba';

  @override
  String get measInsideLegHint =>
      'Dal cavallo al pavimento, lungo l’interno della gamba';

  @override
  String get measThigh => 'Coscia';

  @override
  String get measThighHint =>
      'Intorno alla coscia nel punto più ampio, appena sotto il cavallo';

  @override
  String get measKnee => 'Ginocchio';

  @override
  String get measKneeHint => 'Intorno al ginocchio';

  @override
  String get measAnkle => 'Caviglia';

  @override
  String get measAnkleHint => 'Appena sopra l’osso della caviglia';

  @override
  String measAvatarReaches(String value) {
    return 'L’avatar misura $value: il suo corpo non può andare oltre.';
  }

  @override
  String get bodyAppearance => 'Aspetto';

  @override
  String get bodyAppearanceHint =>
      'Scegli un tono di pelle per dare al corpo capelli e biancheria intima: il manichino grigio non ne ha.';

  @override
  String get bodySkin => 'Pelle';

  @override
  String get skinMannequin => 'Manichino';

  @override
  String get skinLight => 'Chiara';

  @override
  String get skinMedium => 'Media';

  @override
  String get skinTan => 'Ambrata';

  @override
  String get skinBrown => 'Bruna';

  @override
  String get skinDark => 'Scura';

  @override
  String get bodyHair => 'Capelli';

  @override
  String get bodyFace => 'Viso';

  @override
  String faceName(int n) {
    return 'Viso $n';
  }

  @override
  String get hairNone => 'Nessuno';

  @override
  String hairBob(int n) {
    return 'Caschetto $n';
  }

  @override
  String hairLong(int n) {
    return 'Lunghi $n';
  }

  @override
  String hairShort(int n) {
    return 'Corti $n';
  }

  @override
  String hairTied(int n) {
    return 'Raccolti $n';
  }

  @override
  String get hairGroupShort => 'Corti';

  @override
  String get hairGroupBob => 'Caschetti';

  @override
  String get hairGroupLong => 'Lunghi';

  @override
  String get hairGroupTied => 'Raccolti';

  @override
  String get hairBlack => 'Neri';

  @override
  String get hairDarkBrown => 'Castano scuro';

  @override
  String get hairBrown => 'Castani';

  @override
  String get hairAuburn => 'Ramati';

  @override
  String get hairBlonde => 'Biondi';

  @override
  String get hairGrey => 'Grigi';

  @override
  String get bodyUnderwear => 'Biancheria intima';

  @override
  String get underwearTop => 'Sopra';

  @override
  String get underwearBottom => 'Sotto';

  @override
  String get underwearAuto => 'Secondo il corpo';

  @override
  String get underwearNone => 'Nessuno';

  @override
  String get underwearBra => 'Reggiseno';

  @override
  String get underwearBriefs => 'Slip';

  @override
  String get underwearBoxers => 'Boxer';

  @override
  String get underwearCharcoal => 'Antracite';

  @override
  String get underwearBlack => 'Nero';

  @override
  String get underwearWhite => 'Bianco';

  @override
  String get underwearBeige => 'Beige';

  @override
  String get underwearNavy => 'Blu navy';

  @override
  String get underwearRose => 'Rosa';

  @override
  String get underwearShow => 'Mostra la biancheria intima';

  @override
  String get underwearHide => 'Nascondi la biancheria intima';

  @override
  String get bodyCup => 'Coppa';

  @override
  String bodyCupHint(String length) {
    return 'Seno − sottoseno: $length';
  }

  @override
  String get allProjects => 'Tutti i progetti';

  @override
  String get export => 'Esporta';

  @override
  String get importPattern => 'Importa';

  @override
  String get importTip =>
      'Importa un cartamodello disegnato altrove (DXF-AAMA, DXF, SVG, PDF, Seamly2D, Valentina o GarmentCode), o un file di misure Seamly2D o Valentina';

  @override
  String importUnsupported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tipi di passi di tracciato non sono ancora supportati: i pezzi che li usano sono stati esclusi.',
      one: '1 tipo di passo di tracciato non è ancora supportato: i pezzi che lo usano sono stati esclusi.',
    );
    return '$_temp0';
  }

  @override
  String get measurementsImported => 'L’avatar prende le misure dal file.';

  @override
  String garmentSource(String file) {
    return 'Tracciato da $file';
  }

  @override
  String get garmentRedraft => 'Ritraccia per l’avatar';

  @override
  String get garmentRedraftTip =>
      'Riesegui il cartamodello con le misure dell’avatar; le tue modifiche ai pezzi vengono mantenute';

  @override
  String get busyRedraft => 'Ritracciamento del cartamodello';

  @override
  String get importFiles => 'Cartamodelli';

  @override
  String imported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pezzi importati',
      one: '1 pezzo importato',
    );
    return '$_temp0.';
  }

  @override
  String importIgnored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count forme non facevano parte di un pezzo.',
      one: '1 forma non faceva parte di un pezzo.',
    );
    return '$_temp0';
  }

  @override
  String get importUnitsTitle => 'In che unità è stato disegnato?';

  @override
  String get importUnitsBody =>
      'Il file non indica la scala, quindi i pezzi potrebbero avere la dimensione sbagliata. Scegli l’unità del disegno, o lasciali come sono.';

  @override
  String get importKeep => 'Lascia così';

  @override
  String get unitMm => 'Millimetri';

  @override
  String get unitCm => 'Centimetri';

  @override
  String get unitIn => 'Pollici';

  @override
  String get unitPt => 'Punti (1/72 di pollice)';

  @override
  String get unitPx => 'Pixel (1/96 di pollice)';

  @override
  String get agents => 'Agenti';

  @override
  String get agentsWaiting => 'Agenti: in attesa';

  @override
  String get agentConnected => 'Agente connesso';

  @override
  String get agentsTip =>
      'Agenti IA: lascia che uno modifichi questo progetto dal vivo';

  @override
  String get allowAgents => 'Consenti agenti IA';

  @override
  String get agentsTitle => 'Collega un agente IA';

  @override
  String get agentsIntro =>
      'Un agente IA (un assistente che usa strumenti) può modificare questo progetto dal vivo: tracciare pezzi, cucire, drappeggiare, guardare il risultato. Comunica con Rustle3D tramite MCP; i passaggi qui sotto richiedono un minuto, una sola volta.';

  @override
  String get agentsStepAllow => 'Fai entrare gli agenti';

  @override
  String get agentsStepAdd => 'Aggiungi Rustle3D al tuo agente';

  @override
  String get agentsAddHint =>
      'Aggiungi questo server ai server MCP del tuo agente, poi riavvia l’agente. Avvia r3d, lo strumento a riga di comando installato con l’app.';

  @override
  String get agentsJsonHint =>
      'La maggior parte degli assistenti desktop lo legge dal proprio file di impostazioni MCP; uniscilo alla voce \"mcpServers\" del file.';

  @override
  String get agentsExtensionHint =>
      'Un file di estensione per Claude Desktop e gli altri assistenti che installano pacchetti MCP (.mcpb): salvalo e aprilo, o trascinalo in Impostazioni > Estensioni dell’assistente. Avvia r3d dalla cartella in cui è installata l’app, quindi continua a funzionare dopo un aggiornamento; se sposti l’app, salvalo di nuovo.';

  @override
  String get agentsSaveExtension => 'Salva rustle3d.mcpb…';

  @override
  String agentsExtensionSaved(String path) {
    return 'Salvato: $path. Aprilo per installarlo nel tuo assistente.';
  }

  @override
  String get agentsCopy => 'Copia';

  @override
  String get agentsNoR3d =>
      'r3d non è stato trovato accanto all’app (una build dai sorgenti?): compilalo con cargo build -p r3d-cli e metti il suo percorso completo al posto di r3d.';

  @override
  String get agentsStepAsk => 'Chiedi al tuo agente';

  @override
  String get agentsAskHint =>
      'Per esempio: \"Guarda il mio progetto in Rustle3D e allunga le maniche di 3 cm.\" Ogni modifica appare subito qui e si può annullare.';

  @override
  String get agentsStateOff => 'Gli agenti non sono consentiti';

  @override
  String get agentsStateWaiting => 'In attesa di un agente…';

  @override
  String get agentSimulating => 'L’agente sta simulando il capo';

  @override
  String get agentPhoto => 'L’agente sta scattando una foto';

  @override
  String get agentLooking => 'L’agente sta guardando il capo';

  @override
  String get agentExporting => 'L’agente sta esportando';

  @override
  String get agentWorking => 'L’agente sta lavorando';

  @override
  String get disconnectAgent => 'Disconnetti l’agente';

  @override
  String get exportSvg => 'SVG in scala 1:1';

  @override
  String get exportSectionShare => 'CONDIVIDI IL CARTAMODELLO';

  @override
  String get exportSectionPattern => 'STAMPA O TAGLIA';

  @override
  String get exportSection3d => 'CAPO IN 3D';

  @override
  String get exportSectionProduction => 'PRODUZIONE';

  @override
  String get exportPatternFile => 'Cartamodello Rustle3D (.r3dp)…';

  @override
  String get exportPatternFileTitle => 'Esporta come cartamodello Rustle3D';

  @override
  String get exportPatternFileGarment => 'Capo';

  @override
  String get exportPdfA4 => 'PDF su pagine A4';

  @override
  String get exportPdfSingle => 'PDF su una pagina';

  @override
  String get exportDxf => 'DXF-AAMA (software di modellistica)';

  @override
  String exported(String file) {
    return 'Esportato: $file.';
  }

  @override
  String get learn => 'Impara';

  @override
  String get undoTip => 'Annulla  ⌘Z';

  @override
  String get redoTip => 'Ripristina  ⇧⌘Z';

  @override
  String get tourPatternTitle => 'Il tuo cartamodello';

  @override
  String get tourPatternText =>
      'I pezzi in piano, a grandezza naturale. Trascina un angolo o un bordo per modificarli; **R** aggiunge un pezzo.';

  @override
  String get tourGarmentTitle => 'Il capo sul corpo';

  @override
  String get tourGarmentText =>
      '**Simula** lo fa cadere sul corpo. Trascina per girarci intorno; **⇧-trascina** un orlo o una cucitura per modificare il cartamodello da qui.';

  @override
  String get tourHelpTitle => 'L’aiuto è sempre qui';

  @override
  String get tourHelpText =>
      '**Impara** offre brevi guide e mostra dove si trovano le cose; **Corpo** cambia le misure. **⌘Z** annulla qualsiasi cosa.';

  @override
  String get toolSelect => 'Seleziona';

  @override
  String get toolSelectHint =>
      'Clicca un pezzo; trascinalo per spostarlo, gli angoli del suo riquadro per scalarlo, la maniglia rotonda sopra per ruotarlo (⇧: a passi di 15°, o scala in entrambe le direzioni insieme); trascina un angolo o un bordo per modificarlo';

  @override
  String get toolRectangle => 'Rettangolo';

  @override
  String get toolRectangleHint => 'Aggiungi un pezzo rettangolare';

  @override
  String get toolLine => 'Linea';

  @override
  String get toolLineHint =>
      'Disegna un pezzo a bordi dritti: clicca gli angoli, trascina dall’ultimo per un arco';

  @override
  String get toolCurve => 'Curva';

  @override
  String get toolCurveHint =>
      'Disegna un pezzo: clicca per un angolo, trascina per un punto curvo';

  @override
  String get toolEditCurve => 'Modifica curve';

  @override
  String get toolEditCurveHint =>
      'Curva un bordo, raddrizzalo o aggiungi un punto';

  @override
  String get toolBend => 'Incurva';

  @override
  String get toolBendHint =>
      'Clicca un bordo, poi trascina le sue maniglie per curvarlo';

  @override
  String get toolStraighten => 'Raddrizza';

  @override
  String get toolStraightenHint => 'Clicca un bordo curvo per renderlo dritto';

  @override
  String get toolAddPoint => 'Aggiungi punto';

  @override
  String get toolAddPointHint => 'Clicca un bordo dove va il nuovo punto';

  @override
  String get toolCut => 'Taglia';

  @override
  String get toolCutHint =>
      'Traccia una linea attraverso un pezzo: diventa due pezzi cuciti insieme';

  @override
  String get toolDraw => 'Disegna';

  @override
  String get toolDrawHint =>
      'Trascina su un pezzo, nel cartamodello o sul capo 3D: la linea va sul cartamodello';

  @override
  String get toolNotch => 'Tacca';

  @override
  String get toolNotchHint => 'Clicca un bordo dove va la tacca';

  @override
  String get toolSew => 'Cuci';

  @override
  String get toolSewHint =>
      'Clicca due bordi o linee sul cartamodello; trascina lungo uno per cucirne solo una parte';

  @override
  String get viewPattern => 'Cartamodello';

  @override
  String get view3d => '3D';

  @override
  String get hintLine =>
      'Linea: clicca gli angoli, trascina dall’ultimo per un arco · Tab: lunghezza esatta · Backspace: un punto in meno · primo punto o Invio: chiudi';

  @override
  String get hintCurve =>
      'Curva: clicca per un angolo, trascina per un punto curvo · Tab: lunghezza esatta · Backspace: un punto in meno · primo punto o Invio: chiudi';

  @override
  String get snapClose => 'Chiudi';

  @override
  String get nextPointLength => 'Lunghezza';

  @override
  String get nextPointAngle => 'Angolo';

  @override
  String get hintBend =>
      'Incurva: clicca un bordo, poi trascina le maniglie · V per uscire';

  @override
  String get hintStraighten =>
      'Raddrizza: clicca un bordo curvo · V per uscire';

  @override
  String get hintAddPoint =>
      'Aggiungi punto: clicca un bordo dove va il punto · V per uscire';

  @override
  String get hintCut =>
      'Taglia: clicca attraverso un pezzo, trascina per una curva, da fuori a fuori; Invio taglia · Esc annulla · V per uscire';

  @override
  String get hintNotch =>
      'Tacca: clicca un bordo dove va la tacca · V per uscire';

  @override
  String get toastPieceAdded => 'Pezzo aggiunto.';

  @override
  String get toastNotchAdded => 'Tacca aggiunta.';

  @override
  String get toastCut => 'Tagliato in due pezzi, cuciti insieme.';

  @override
  String get toastPointAdded => 'Punto aggiunto.';

  @override
  String get distance => 'Distanza';

  @override
  String get pointPicked =>
      'Angolo scelto. ⌘-clicca un altro angolo per misurare la distanza tra i due.';

  @override
  String get pointsPicked =>
      'Tra i due angoli. Il secondo si sposta lungo la linea.';

  @override
  String get straighten => 'Raddrizza';

  @override
  String get hintSewFirst =>
      'Cuci: clicca un bordo o una linea, o trascina lungo di esso per cucirne una parte · ⌘-clicca bordi consecutivi per cucirli come un solo lato · V per uscire';

  @override
  String get hintSewSecond =>
      'Cuci: ora il lato a cui cucirlo: cliccalo, trascina lungo una parte o ⌘-clicca più bordi · Esc ricomincia';

  @override
  String get hintSewRun =>
      'Cuci: ⌘-clicca i bordi successivi, poi clicca l’ultimo o premi Invio · Esc ricomincia';

  @override
  String get hintDraw =>
      'Disegna: trascina sul capo 3D; la linea va sul cartamodello · V per uscire';

  @override
  String get hintIdle =>
      'Cartamodello: trascina un angolo o un bordo, clicca un bordo per la sua lunghezza · 3D: trascina per tirare il tessuto · ⇧-trascina un orlo o una cucitura · ⌘-trascina per spostare un pezzo · ⌥-clic per appuntare';

  @override
  String get hintSelection =>
      'Regola la selezione nell’ispettore · ⌫ elimina · ⌘Z annulla';

  @override
  String statsSim(int points, String backend, String stepMs, String time) {
    return 'Tessuto $points punti · passo $backend $stepMs ms · $time s · ';
  }

  @override
  String statsRender(String boardMs, String garmentMs, String fps) {
    return 'Rendering Rust · cartamodello $boardMs ms · 3D $garmentMs ms · $fps fps';
  }

  @override
  String get toastSewn =>
      'Cucito. Invertilo nell’ispettore se sembra attorcigliato.';

  @override
  String get toastPinned => 'Appuntato. Rimuovi lo spillo nell’ispettore.';

  @override
  String get toastLineAdded => 'Linea aggiunta al cartamodello.';

  @override
  String deleteTitle(String name) {
    return 'Eliminare “$name”?';
  }

  @override
  String get deleteUndo => 'Puoi annullare con ⌘Z.';

  @override
  String get camFront => 'Fronte';

  @override
  String get camSide => 'Lato';

  @override
  String get camBack => 'Retro';

  @override
  String get camFrontTip => 'Vista frontale  1';

  @override
  String get camSideTip => 'Vista laterale  2';

  @override
  String get camBackTip => 'Vista posteriore  3';

  @override
  String get camThreeQuarterTip => 'Vista di tre quarti  4';

  @override
  String get simulate => 'Simula';

  @override
  String get pause => 'Pausa';

  @override
  String get simulateTip => 'Fai cadere il capo  Spazio';

  @override
  String get pauseTip => 'Pausa  Spazio';

  @override
  String get restartTip => 'Ricomincia dal cartamodello';

  @override
  String get untangleTip =>
      'Districa: libera il tessuto passato attraverso sé stesso';

  @override
  String get motionTip => 'Fai muovere l’avatar';

  @override
  String get motionStill => 'Fermo';

  @override
  String get motionWalk => 'Cammina';

  @override
  String get motionIdle => 'A riposo';

  @override
  String get motionTurn => 'Girati';

  @override
  String get motionRaiseArms => 'Alza le braccia';

  @override
  String get maximizeViewTip => 'Usa lo spazio di entrambe le viste  M';

  @override
  String get restoreViewsTip => 'Mostra di nuovo entrambe le viste  M';

  @override
  String get frameBodyTip => 'Inquadra di nuovo il corpo';

  @override
  String get fitBoardTip => 'Mostra tutti i pezzi';

  @override
  String get arrangeBoardTip => 'Disponi i pezzi';

  @override
  String get showSeamNumbersTip => 'Mostra i numeri delle cuciture';

  @override
  String get hideSeamNumbersTip => 'Nascondi i numeri delle cuciture';

  @override
  String get garmentFold => 'Comprimi';

  @override
  String get garmentUnfold => 'Espandi';

  @override
  String get arrangeSquare => 'In un quadrato';

  @override
  String get arrangeWindow => 'Nella forma della finestra';

  @override
  String get arrangeA4Portrait => 'Nella forma di una pagina A4, verticale';

  @override
  String get arrangeA4Landscape => 'Nella forma di una pagina A4, orizzontale';

  @override
  String get inspector => 'Ispettore';

  @override
  String get selectPanel => 'Seleziona un pezzo';

  @override
  String selectPanelHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pezzi',
      one: '1 pezzo',
    );
    return 'Clicca un pezzo sul cartamodello o sul capo per regolarlo qui. $_temp0 in questo progetto.';
  }

  @override
  String get arrange => 'Disponi intorno al corpo';

  @override
  String get arrangeHint =>
      'Posiziona ogni pezzo intorno al corpo nell’ordine delle cuciture, all’altezza della vita.';

  @override
  String get pins => 'Spilli';

  @override
  String get pinsEmpty => '⌥-clicca il tessuto in 3D per tenerlo fermo.';

  @override
  String get pinsAdd => '⌥-clicca il tessuto in 3D per aggiungerne uno.';

  @override
  String get removePin => 'Rimuovi questo spillo';

  @override
  String get wholeGarment => 'Capo intero';

  @override
  String piecesSelected(int count) {
    return '$count pezzi selezionati. Clicca un solo pezzo sul cartamodello per modificarlo.';
  }

  @override
  String get piece => 'Pezzo';

  @override
  String get renamePiece => 'Rinomina il pezzo (o fai doppio clic sul nome)';

  @override
  String get renamePieceOk => 'Rinomina (Invio)';

  @override
  String get mirrorCopy => 'Copia speculare — segue l’originale';

  @override
  String get unlink => 'Scollega';

  @override
  String get area => 'Area';

  @override
  String get perimeter => 'Perimetro';

  @override
  String get seamAllowance => 'Margine di cucitura';

  @override
  String get grainline => 'Drittofilo';

  @override
  String get mirror => 'Speculare';

  @override
  String get onTheBody => 'Sul corpo';

  @override
  String get notSimulated =>
      'Non ancora simulato: posizionalo per vederlo in 3D.';

  @override
  String get placeOnBody => 'Posiziona sul corpo';

  @override
  String get aroundBody => 'Corpo';

  @override
  String get aroundLeftArm => 'Braccio sinistro';

  @override
  String get aroundRightArm => 'Braccio destro';

  @override
  String get aroundLeftLeg => 'Gamba sinistra';

  @override
  String get aroundRightLeg => 'Gamba destra';

  @override
  String get aroundFlat => 'In piano';

  @override
  String get aroundAngle => 'Intorno (0 = davanti)';

  @override
  String get aroundArmAngle => 'Intorno al braccio (0 = esterno)';

  @override
  String get topHeight => 'Altezza bordo alto';

  @override
  String get fabric => 'Tessuto';

  @override
  String get garments => 'Capi';

  @override
  String get garmentsHint =>
      'Indossati dal corpo verso l’esterno: un capo cade sopra quelli che lo precedono nell’elenco.';

  @override
  String get garmentNextToBody => 'A contatto col corpo';

  @override
  String get garmentOver => 'Sopra il precedente';

  @override
  String get garmentMoveIn => 'Indossa sotto';

  @override
  String get garmentMoveOut => 'Indossa sopra';

  @override
  String get garmentTakeOut => 'Escludi dal drappeggio';

  @override
  String get garmentPutBack => 'Rimetti nel drappeggio';

  @override
  String get garmentHide3d => 'Nascondi nella vista 3D';

  @override
  String get garmentShow3d => 'Mostra nella vista 3D';

  @override
  String get garmentOutOfDrape => 'Escluso dal drappeggio';

  @override
  String get garmentRemove => 'Elimina il capo e i suoi pezzi';

  @override
  String get addGarment => 'Aggiungi un capo';

  @override
  String garmentNewName(int number) {
    return 'Capo $number';
  }

  @override
  String get pieceGarment => 'Capo';

  @override
  String get fabricCotton => 'Cotone';

  @override
  String get fabricCottonBlurb => 'Compatto e traspirante';

  @override
  String get fabricDenim => 'Denim';

  @override
  String get fabricDenimBlurb => 'Pesante, mantiene la forma';

  @override
  String get fabricJersey => 'Jersey';

  @override
  String get fabricJerseyBlurb => 'Maglia elastica';

  @override
  String get fabricSilk => 'Seta';

  @override
  String get fabricSilkBlurb => 'Leggera e fluida';

  @override
  String get fabricWool => 'Lana';

  @override
  String get fabricWoolBlurb => 'Morbida, con corpo';

  @override
  String get fabricTulle => 'Tulle';

  @override
  String get fabricTulleBlurb => 'Una rete leggera e trasparente';

  @override
  String get fabricOrganza => 'Organza';

  @override
  String get fabricOrganzaBlurb => 'Trasparente e sostenuta';

  @override
  String edgeLength(String length) {
    return 'Bordo · $length';
  }

  @override
  String get edgeOpen =>
      'Bordo libero (un orlo o un’apertura). In 3D, ⇧-trascinalo per allungare il capo.';

  @override
  String get edgeLengthLabel => 'Lunghezza';

  @override
  String edgeSewn(String piece, String mismatch) {
    return 'Cucito a $piece · $mismatch di differenza. La sua lunghezza cambia su entrambi i lati. In 3D, ⇧-trascinalo per stringere.';
  }

  @override
  String get matchOtherSide => 'Porta l’altro lato a questa lunghezza';

  @override
  String get gathered => 'Arricciata';

  @override
  String gatheredHint(String ratio) {
    return 'Il lato più lungo è arricciato in modo uniforme su quello più corto ($ratio : 1).';
  }

  @override
  String get flipSeam => 'Inverti cucitura';

  @override
  String get unpick => 'Scuci';

  @override
  String changeTakenIn(String amount) {
    return 'Stretto di $amount';
  }

  @override
  String changeLetOut(String amount) {
    return 'Allargato di $amount';
  }

  @override
  String changeLonger(String amount) {
    return 'Allungato di $amount';
  }

  @override
  String changeMoved(String amount) {
    return 'Spostato di $amount';
  }

  @override
  String changeShorter(String amount) {
    return 'Accorciato di $amount';
  }

  @override
  String get learnIntro =>
      'Brevi guide. “Mostrami” indica dove succede; il tuo progetto non viene modificato.';

  @override
  String get showMe => 'Mostrami';

  @override
  String get learnDrape => 'Fai cadere il capo';

  @override
  String get learnDrapeHow =>
      'Premi **Simula** (**Spazio**): i pezzi chiudono le cuciture e cadono sul corpo.';

  @override
  String get learnFabric => 'Prova un altro tessuto';

  @override
  String get learnFabricHow =>
      'Senza nulla selezionato, scegli un campione sotto **Tessuto**. Il tessuto cambia come cade il capo.';

  @override
  String get learnLength => 'Cambia una lunghezza';

  @override
  String get learnLengthHow =>
      'Clicca un bordo (una cucitura laterale per allungare, un orlo per allargare), poi digita la sua **Lunghezza** o trascina il cursore. Oppure tieni premuto **⇧** e trascina l’orlo sul capo.';

  @override
  String get learnFit => 'Stringi una cucitura';

  @override
  String get learnFitHow =>
      'Tieni premuto **⇧** e trascina una cucitura sul capo: verso il corpo stringe, verso l’esterno allarga.';

  @override
  String get learnSew => 'Cuci due pezzi';

  @override
  String get learnSewHow =>
      'Con **Cuci** (**S**), clicca un bordo sul cartamodello, poi il bordo a cui cucirlo.';

  @override
  String get learnDraw => 'Traccia una linea di stile';

  @override
  String get learnDrawHow =>
      'Con **Disegna** (**D**), trascina sul capo 3D: la linea finisce sul cartamodello.';

  @override
  String get learnMove => 'Sposta un pezzo intorno al corpo';

  @override
  String get learnMoveHow =>
      'Tieni premuto **⌘** e trascina un pezzo sul capo, o impostalo nell’ispettore.';

  @override
  String get learnPin => 'Tira e appunta il tessuto';

  @override
  String get learnPinHow =>
      'Trascina il tessuto in 3D per tirarlo. **⌥-clic** lo appunta dov’è.';

  @override
  String get learnLook => 'Guardati intorno';

  @override
  String get learnLookHow =>
      'Trascina per girare intorno al corpo; scorri o pizzica per lo zoom. Tasti **1**–**4**: fronte, lato, retro, tre quarti.';

  @override
  String get learnBody => 'Vesti un altro corpo';

  @override
  String get learnBodyHow =>
      'Apri **Corpo**: scegli una taglia o inserisci le misure, e il capo ci cade sopra.';

  @override
  String get learnDrapeStop => 'Simula';

  @override
  String get learnDrapeStopText =>
      'Premi **Simula** (**Spazio**) per far cadere il capo, di nuovo per mettere in pausa. La freccia accanto ricomincia dal cartamodello.';

  @override
  String get learnFabricStop => 'Tessuto';

  @override
  String get learnFabricStopText =>
      'Senza nulla selezionato, il pannello a destra mostra il capo: scegli un campione sotto **Tessuto**. Il drappeggio segue.';

  @override
  String get learnPickEdge => 'Scegli un bordo';

  @override
  String get learnPickEdgeText =>
      'Clicca un bordo sul cartamodello o sul capo.';

  @override
  String get learnEdgeLength => 'La sua lunghezza';

  @override
  String get learnEdgeLengthText =>
      'Digita la nuova **Lunghezza** e premi **Invio**, o trascina il cursore. L’altro lato di un bordo cucito segue, così le cuciture restano allineate.';

  @override
  String get learnDragHem => 'Oppure trascinalo';

  @override
  String get learnDragHemText =>
      'Tieni premuto **⇧** e trascina l’orlo sul capo: in giù allunga, in su accorcia.';

  @override
  String get learnDragSeam => 'Oppure trascinala';

  @override
  String get learnDragSeamText =>
      'Tieni premuto **⇧** e trascina una cucitura sul capo: verso il corpo stringe, verso l’esterno allarga. Vicino a un’estremità, si muove solo quell’estremità.';

  @override
  String get learnSewTool => 'Strumento Cuci';

  @override
  String get learnSewToolText => 'Scegli **Cuci** qui, o premi **S**.';

  @override
  String get learnTwoEdges => 'Clicca due bordi';

  @override
  String get learnTwoEdgesText =>
      'Clicca un bordo, poi il bordo a cui cucirlo. Frecce corrispondenti mostrano come si uniscono.';

  @override
  String get learnDrawTool => 'Strumento Disegna';

  @override
  String get learnDrawToolText => 'Scegli **Disegna** qui, o premi **D**.';

  @override
  String get learnDrawAcross => 'Trascina sul capo';

  @override
  String get learnDrawAcrossText =>
      'La linea finisce sul cartamodello, per uno sprone o una tasca.';

  @override
  String get learnDragPiece => 'Trascina un pezzo';

  @override
  String get learnDragPieceText =>
      'Tieni premuto **⌘** e trascina un pezzo: di lato lo gira intorno al corpo, in su e in giù ne cambia l’altezza.';

  @override
  String get learnSetPlacement => 'Oppure impostalo qui';

  @override
  String get learnSetPlacementText =>
      'Seleziona il pezzo: **Sul corpo** ha le stesse impostazioni, come numeri da digitare.';

  @override
  String get learnPullPin => 'Tira e appunta';

  @override
  String get learnPullPinText =>
      'Trascina il tessuto per tirarlo. **⌥-clic** lo appunta dov’è.';

  @override
  String get learnYourPins => 'I tuoi spilli';

  @override
  String get learnYourPinsText =>
      'Senza nulla selezionato, gli spilli sono elencati sotto **Spilli**; **×** ne rimuove uno.';

  @override
  String get learnViews => 'Viste';

  @override
  String get learnViewsText =>
      '**Fronte**, **Lato**, **Retro** e **¾**, o i tasti **1**–**4**.';

  @override
  String get learnTurnZoom => 'Ruota e zoom';

  @override
  String get learnTurnZoomText =>
      'Trascina intorno al corpo per ruotare; scorri, o pizzica sul trackpad, per lo zoom.';

  @override
  String get learnBodyStop => 'Corpo';

  @override
  String get learnBodyStopText =>
      'Scegli una taglia o inserisci le misure: il corpo viene riadattato e il capo ci cade sopra.';

  @override
  String errNotFound(String id) {
    return '$id non esiste.';
  }

  @override
  String errLinkedMirror(String panel) {
    return '$panel è una copia speculare collegata: modifica l’originale, o prima scollegala.';
  }

  @override
  String get errSewn =>
      'Questo bordo è cucito o ha una cerniera: prima scuci la cucitura o rimuovi la cerniera.';

  @override
  String get errNothingToUndo => 'Niente da annullare.';

  @override
  String get errNothingToRedo => 'Niente da ripristinare.';

  @override
  String get errNothingToSimulate =>
      'Niente da simulare: posiziona almeno un pezzo sul corpo.';

  @override
  String get errInverted => 'Questo rovescerebbe un pezzo.';

  @override
  String errRange(String min, String max) {
    return 'Il valore deve essere tra $min e $max.';
  }

  @override
  String get errNotPositive => 'Il valore deve essere maggiore di zero.';

  @override
  String get errNegative => 'Il valore non deve essere negativo.';

  @override
  String get errEmpty => 'Il nome non deve essere vuoto.';

  @override
  String get errNotSimple => 'Il contorno non deve intersecarsi.';

  @override
  String get errNotAcross =>
      'Il taglio deve attraversare un pezzo da parte a parte: inizia e finisci fuori dal pezzo.';

  @override
  String get errMirrored =>
      'Questo pezzo ha una copia speculare collegata: prima scollega la copia.';

  @override
  String get errLastGarment => 'Un progetto ha almeno un capo.';

  @override
  String get errFileIo => 'Impossibile leggere o scrivere i file del progetto.';

  @override
  String errImportMalformed(String format) {
    return 'Questo file non può essere letto come $format.';
  }

  @override
  String get errImportBinaryDxf =>
      'I file DXF binari non possono essere letti: salva il file come DXF ASCII.';

  @override
  String get errImportNoPieces =>
      'Nessun pezzo del cartamodello trovato: il disegno non ha contorni chiusi.';

  @override
  String get errImportPagesDiffer =>
      'Le pagine di questo PDF non ripetono un unico disegno, quindi non possono essere riunite.';

  @override
  String get errImportEncrypted =>
      'Questo PDF è protetto e non può essere letto.';

  @override
  String get errReadFile => 'Impossibile leggere questo file.';

  @override
  String get errNotAProject => 'Questa cartella non è un progetto Rustle3D.';

  @override
  String get errTooNew =>
      'Questo progetto è stato creato con una versione più recente di Rustle3D.';

  @override
  String get errCorrupted => 'Questo file di progetto è danneggiato.';

  @override
  String get errAlreadyExists => 'In quella posizione esiste già un progetto.';

  @override
  String get errArchiveInvalid =>
      'Questo file è danneggiato o non è un file Rustle3D.';

  @override
  String get errArchiveNoProject =>
      'Questo archivio non contiene alcun progetto Rustle3D.';

  @override
  String get errPatternFileInvalid =>
      'Questo file non è un cartamodello Rustle3D (.r3dp), o è danneggiato.';

  @override
  String get errPatternFileNewer =>
      'Questo cartamodello è stato creato con un Rustle3D più recente: aggiorna l’app per aprirlo.';

  @override
  String get errOnlineUnreachable =>
      'Impossibile raggiungere la libreria online. Controlla la connessione e riprova.';

  @override
  String get errOnlineInvalid =>
      'La libreria online ha inviato un file non valido. Riprova più tardi.';

  @override
  String get errOnlineNewer =>
      'La libreria online richiede un Rustle3D più recente: aggiorna l’app.';

  @override
  String get errOnlineMissing =>
      'Questo cartamodello non è più nella libreria online.';

  @override
  String get errPreviewNoPieces =>
      'Questo cartamodello non ha pezzi da disegnare.';

  @override
  String errArchiveTooLarge(String limit) {
    return 'Questo archivio è troppo grande da importare (oltre $limit MB una volta estratto).';
  }

  @override
  String get photo => 'Foto';

  @override
  String get photoTip => 'Prepara una foto del capo ed eseguine il rendering';

  @override
  String get photoTitle => 'Scena foto';

  @override
  String get photoIntro =>
      'La vista 3D mostra la foto come sarà. Trascinaci dentro per girare intorno al modello, scorri per avvicinarti.';

  @override
  String get photoFocal => 'Obiettivo';

  @override
  String get photoPlaceSize => 'Dimensione luogo';

  @override
  String get photoSceneHint =>
      'Un obiettivo corto mostra più del luogo intorno, uno lungo meno, con un aspetto più piatto. Con un luogo, la sua dimensione è la distanza delle pareti dal modello: circa 3 m per una stanza, di più all’aperto.';

  @override
  String get photoDefaults => 'Impostazioni predefinite';

  @override
  String get photoDefaultsTip =>
      'Riporta rotazione, luminosità, dimensione del luogo e obiettivo ai valori iniziali';

  @override
  String get photoSceneCloseTip =>
      'Chiudi la scena (viene salvata con il progetto)';

  @override
  String get photoQuality => 'Qualità';

  @override
  String get photoQuick => 'Rapida';

  @override
  String get photoQuickHint => 'Un primo sguardo in pochi secondi';

  @override
  String get photoGood => 'Buona';

  @override
  String get photoGoodHint => 'Abbastanza pulita da mostrare';

  @override
  String get photoBest => 'Massima';

  @override
  String get photoBestHint => 'Per la stampa e i primi piani';

  @override
  String get photoLighting => 'Illuminazione';

  @override
  String get lightStudio => 'Studio';

  @override
  String get lightStudioHint =>
      'Luce principale, di riempimento e di controluce su fondale grigio chiaro';

  @override
  String get lightSoft => 'Morbida';

  @override
  String get lightSoftHint => 'Grandi luci morbide su fondale bianco';

  @override
  String get lightDramatic => 'Drammatica';

  @override
  String get lightDramaticHint => 'Una luce dura su fondale scuro';

  @override
  String get lightEnvironment => 'Luogo';

  @override
  String get lightEnvironmentHint =>
      'Un luogo reale (un’immagine HDR) illumina il capo e si vede dietro, con la sua ombra sul pavimento';

  @override
  String get photoEnvironmentAdd => 'Aggiungi .hdr…';

  @override
  String get photoEnvironmentFiles => 'Immagini HDR';

  @override
  String get photoTurn => 'Rotazione';

  @override
  String get photoBrightness => 'Luminosità';

  @override
  String get photoSize => 'Dimensione';

  @override
  String get photoSizeView => 'Come la vista 3D';

  @override
  String get photoAdvanced => 'Avanzate';

  @override
  String get photoSamples => 'Campioni per pixel';

  @override
  String get photoBounces => 'Rimbalzi della luce';

  @override
  String get photoDenoise => 'Rimuovi rumore';

  @override
  String get photoRender => 'Rendering';

  @override
  String photoRendering(int done, int total, String seconds) {
    return 'Rendering… $done / $total campioni · $seconds s';
  }

  @override
  String photoDone(String seconds) {
    return 'Fatto in $seconds s';
  }

  @override
  String photoStopped(int done) {
    return 'Fermato a $done campioni';
  }

  @override
  String photoFailed(String reason) {
    return 'Impossibile eseguire il rendering della foto: $reason';
  }

  @override
  String get photoStop => 'Ferma';

  @override
  String get photoStopTip => 'Smetti di affinare e tieni l’immagine com’è';

  @override
  String get photoSave => 'Salva immagine…';

  @override
  String get photoClose => 'Chiudi';

  @override
  String get photoCloseTip => 'Metti via la foto';

  @override
  String photoSaved(String file) {
    return 'Salvato $file.';
  }

  @override
  String get errPhotoTooLarge =>
      'Questa immagine è troppo grande. Scegli una dimensione minore (al massimo 3840 × 2160).';

  @override
  String get errNoPhoto => 'Non c’è nessuna foto da salvare.';

  @override
  String get learnPhoto => 'Scatta una foto';

  @override
  String get learnPhotoHow =>
      'Un’immagine fotorealistica del capo, da mostrare a un cliente o pubblicare.';

  @override
  String get learnPhotoStop => 'Foto';

  @override
  String get learnPhotoStopText =>
      'Ruota la vista 3D sull’angolazione che preferisci, clicca il pulsante **fotocamera**, scegli qualità e illuminazione, poi **Rendering**. L’immagine diventa più pulita nella vista 3D; **Salva immagine…** la conserva come file PNG.';

  @override
  String get sizes => 'Taglie';

  @override
  String get sizesHint =>
      'Sviluppa il cartamodello su una gamma di taglie. Resta disegnato nella taglia base; i contorni delle altre taglie si annidano intorno a ogni pezzo.';

  @override
  String get addSizes => 'Aggiungi gamma taglie';

  @override
  String get sizeChart => 'Tabella taglie';

  @override
  String get chartWomen => 'Donna';

  @override
  String get chartMen => 'Uomo';

  @override
  String get sizeFrom => 'Da';

  @override
  String get sizeTo => 'A';

  @override
  String get sizeBase => 'Taglia base';

  @override
  String get sizesDialogHint =>
      'I pezzi aggiunti in seguito da un modello vengono sviluppati in ogni taglia. Ogni taglia viene drappeggiata su un corpo con le sue misure.';

  @override
  String get sizeShown => 'Mostrata in 3D';

  @override
  String get sizesChange => 'Modifica';

  @override
  String get sizesRemove => 'Rimuovi le taglie';

  @override
  String get sizeBaseTag => 'base';

  @override
  String get gradeStep => 'Sviluppo per taglia';

  @override
  String get gradeStepHint =>
      'Di quanto si sposta questo punto da una taglia alla successiva.';

  @override
  String get gradeCustom =>
      'Impostato taglia per taglia (da un modello o da un agente). Un passo digitato qui lo sostituisce.';

  @override
  String get errNoSizes => 'Prima aggiungi una gamma di taglie.';

  @override
  String get errUnknownSize => 'Quella taglia non è nella gamma.';

  @override
  String get errTooFewSizes => 'Una gamma di taglie ne richiede almeno due.';

  @override
  String get errDuplicateName => 'Due taglie hanno lo stesso nome.';

  @override
  String get errBodyOutOfRange =>
      'Una taglia di questa gamma darebbe all’avatar misure fuori dai limiti accettati.';

  @override
  String get errBaseOffset =>
      'La taglia base non può spostarsi: è il cartamodello come è disegnato.';

  @override
  String get sizesOnBoard => 'Mostra le taglie sul cartamodello';

  @override
  String stepName(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'pattern_add': 'Aggiungi cartamodello',
      'project_rename': 'Rinomina progetto',
      'project_set_display_unit': 'Cambia unità',
      'avatar_set': 'Cambia corpo',
      'avatar_set_skin': 'Cambia la pelle',
      'avatar_set_hair': 'Cambiare i capelli',
      'avatar_set_underwear': 'Cambiare la biancheria intima',
      'avatar_remove': 'Rimuovi corpo',
      'panel_create_rect': 'Aggiungi rettangolo',
      'panel_create_polygon': 'Aggiungi poligono',
      'panel_create_path': 'Aggiungi pezzo curvo',
      'panel_rename': 'Rinomina pezzo',
      'panel_translate': 'Sposta pezzo',
      'panel_rotate': 'Ruota pezzo',
      'panel_scale': 'Scala pezzo',
      'panel_set_grain': 'Imposta drittofilo',
      'panel_set_seam_allowance': 'Imposta margine di cucitura',
      'panel_mirror': 'Specchia pezzo',
      'panel_unlink': 'Scollega copia',
      'panel_place': 'Posiziona pezzo',
      'panel_delete': 'Elimina pezzo',
      'panel_cut': 'Taglia pezzo',
      'panel_paste': 'Incolla',
      'point_move': 'Sposta punto',
      'point_set_distance': 'Imposta distanza',
      'point_remove': 'Rimuovi punto',
      'edge_set_curve': 'Curva bordo',
      'edge_split': 'Aggiungi punto',
      'edge_move': 'Sposta bordo',
      'notch_add': 'Aggiungi tacca',
      'notch_move': 'Sposta tacca',
      'notch_remove': 'Rimuovi tacca',
      'internal_line_add': 'Traccia linea',
      'internal_line_remove': 'Rimuovi linea',
      'seam_add': 'Cuci',
      'seam_remove': 'Scuci',
      'seam_flip': 'Inverti cucitura',
      'seam_set_gathered': 'Arriccia cucitura',
      'edge_lengthen': 'Allunga',
      'edge_set_length': 'Imposta lunghezza',
      'seam_take_in': 'Stringi',
      'seam_match_length': 'Pareggia lunghezze',
      'pin_add': 'Appunta',
      'pin_remove': 'Togli spillo',
      'garment_set_fabric': 'Cambia tessuto',
      'garment_arrange': 'Disponi pezzi',
      'garment_set_color': 'Cambia colore',
      'garment_add': 'Aggiungi capo',
      'garment_rename': 'Rinomina capo',
      'garment_remove': 'Rimuovi capo',
      'garment_set_layer': 'Cambia strato',
      'panel_set_garment': 'Sposta nel capo',
      'grading_set_sizes': 'Imposta taglie',
      'grading_use_chart': 'Usa tabella taglie',
      'grading_clear': 'Rimuovi taglie',
      'grading_show_size': 'Mostra taglia',
      'point_set_grade': 'Sviluppa punto',
      'template_apply': 'Aggiungi modello',
      'pattern_import': 'Importa cartamodello',
      'batch': 'Più modifiche',
      'constraint_add': 'Aggiungi vincolo',
      'constraint_remove': 'Rimuovi vincolo',
      'constraint_set_value': 'Cambia quota',
      'point_set_smooth': 'Punto curvo',
      'panel_unfold': 'Apri pezzo',
      'guide_add': 'Aggiungi linea di costruzione',
      'guide_move': 'Sposta linea di costruzione',
      'guide_remove': 'Rimuovi linea di costruzione',
      'panel_create_ellipse': 'Aggiungi ellisse',
      'panel_create_sector': 'Aggiungi gonna a ruota',
      'edge_set_arc': 'Crea arco',
      'constraint_set_formula': 'Imposta formula',
      'variable_set': 'Imposta variabile',
      'variable_remove': 'Rimuovi variabile',
      'seam_set_ease': 'Imposta agio',
      'dart_add': 'Aggiungi pince',
      'pleat_add': 'Aggiungi piega',
      'panel_add_hole': 'Ritaglia foro',
      'panel_remove_hole': 'Chiudi foro',
      'panel_boolean': 'Unisci o ritaglia pezzi',
      'object_set': 'Crea un oggetto',
      'object_clear': 'Indossa su un corpo',
      'other': '$step',
    });
    return '$_temp0';
  }

  @override
  String undoStep(String name) {
    return 'Annulla $name  ⌘Z';
  }

  @override
  String redoStep(String name) {
    return 'Ripristina $name  ⇧⌘Z';
  }

  @override
  String get nothingToUndo => 'Niente da annullare';

  @override
  String get nothingToRedo => 'Niente da ripristinare';

  @override
  String get historyTip =>
      'Cronologia: vai avanti o indietro a qualsiasi passo';

  @override
  String get historyTitle => 'Cronologia';

  @override
  String get historyStart => 'Aperto';

  @override
  String get historyEmpty => 'Ancora nessuna modifica.';

  @override
  String copied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pezzi copiati',
      one: '1 pezzo copiato',
    );
    return '$_temp0, con le cuciture tra loro. ⌘V li incolla, qui o in un altro progetto.';
  }

  @override
  String pasted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pezzi incollati',
      one: '1 pezzo incollato',
    );
    return '$_temp0.';
  }

  @override
  String get nothingToPaste =>
      'Niente da incollare: prima copia dei pezzi (⌘C).';

  @override
  String get selectToCopy => 'Seleziona i pezzi da copiare.';

  @override
  String get errCancelled => 'Interrotto: non è stato modificato nulla.';

  @override
  String get busyStop => 'Ferma';

  @override
  String get busyStep => 'Elaborazione…';

  @override
  String busySizes(String size, int done, int total) {
    return 'Tracciato taglia $size ($done di $total)';
  }

  @override
  String busySizesStart(int total) {
    return 'Tracciato di tutte le taglie ($total)';
  }

  @override
  String get busyBodyFit => 'Adattamento del corpo alle misure…';

  @override
  String get busyDrape => 'Posizionamento dei pezzi intorno al corpo…';

  @override
  String get busyExport => 'Esportazione…';

  @override
  String get busyMovement => 'Simulazione del movimento…';

  @override
  String get busyImport => 'Lettura del cartamodello…';

  @override
  String get busyOpening => 'Apertura del progetto';

  @override
  String get busyTemplate => 'Aggiunta del modello';

  @override
  String get busySizesTitle => 'Impostazione delle taglie';

  @override
  String get busyBodyTitle => 'Modifica del corpo';

  @override
  String get busyDrapeTitle => 'Avvio del drappeggio';

  @override
  String get bodyFitting => 'Adattamento del corpo…';

  @override
  String get toolShapes => 'Forme';

  @override
  String get toolEllipse => 'Ellisse';

  @override
  String get toolEllipseHint =>
      'Un cerchio o un’ellisse delle dimensioni che digiti';

  @override
  String get toolSector => 'Gonna a ruota';

  @override
  String get toolSectorHint =>
      'Pezzi ad anello dalla vita e dalla lunghezza della gonna';

  @override
  String get toolArc => 'Arco';

  @override
  String get toolArcHint => 'Clicca un bordo per renderlo un arco di cerchio';

  @override
  String get toolGuide => 'Linea di costruzione';

  @override
  String get toolGuideHint =>
      'Clicca due punti: una linea di riferimento per il tracciato, mai tagliata né cucita';

  @override
  String get hintGuide =>
      'Linea di costruzione: clicca due punti · Esc annulla · V per uscire';

  @override
  String get toolDimension => 'Quota';

  @override
  String get toolDimensionHint =>
      'Clicca un bordo, due angoli o due bordi, poi dove va la quota; digita il suo valore o una formula';

  @override
  String get hintDimension =>
      'Quota: clicca un bordo (la sua lunghezza), un angolo e poi un altro (la distanza) o due bordi (l’angolo) · V per uscire';

  @override
  String get hintDimensionPlace =>
      'Quota: clicca dove va (tra due angoli, tirala sopra o accanto per una larghezza o un’altezza), poi digita il valore · Esc annulla';

  @override
  String get hintArc => 'Arco: clicca un bordo · V per uscire';

  @override
  String get toastGuideAdded => 'Linea di costruzione aggiunta.';

  @override
  String get symmetricHalf => 'Mezzo pezzo';

  @override
  String get symmetricHalfTip =>
      'Disegna metà di un pezzo simmetrico: il bordo di chiusura è l’asse, l’altra metà segue';

  @override
  String get width => 'Larghezza';

  @override
  String get height => 'Altezza';

  @override
  String get sectorWaist => 'Vita';

  @override
  String get sectorLength => 'Lunghezza gonna';

  @override
  String get sectorFull => 'Intera';

  @override
  String get sectorHalf => 'Mezza';

  @override
  String get sectorQuarter => 'Quarto';

  @override
  String get sectorHint =>
      'Una gonna a ruota intera è fatta di due mezzi pezzi, da cucire ai lati.';

  @override
  String get arcTitle => 'Arco';

  @override
  String get arcBulge => 'Freccia';

  @override
  String get arcHint =>
      'Distanza tra il centro dell’arco e la linea retta; un valore negativo curva verso l’interno.';

  @override
  String get constraints => 'Vincoli';

  @override
  String get constraintsEmpty =>
      'Scegli un angolo o un bordo sul cartamodello (⌘-clicca un secondo) per vincolarlo.';

  @override
  String constraintsFreedom(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gradi di libertà rimasti',
      one: '1 grado di libertà rimasto',
      zero: 'Completamente vincolato',
    );
    return '$_temp0';
  }

  @override
  String get constraintsRedundant => 'Alcuni vincoli ne ripetono altri.';

  @override
  String get constraintBroken => 'Non rispettato';

  @override
  String constraintKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'fixed': 'Fisso',
      'coincident': 'Unito',
      'horizontal': 'Orizzontale',
      'vertical': 'Verticale',
      'parallel': 'Parallelo',
      'perpendicular': 'A squadra',
      'tangent': 'Raccordato',
      'equal_length': 'Stessa lunghezza',
      'on_edge': 'Sul bordo',
      'distance': 'Distanza',
      'width': 'Larghezza',
      'height': 'Altezza',
      'length': 'Lunghezza',
      'angle': 'Angolo',
      'on_guide': 'Sulla linea',
      'notch_distance': 'Distanza tacca',
      'guide_distance': 'Distanza dalla linea',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get barHint =>
      'Scegli angoli, bordi, tacche o linee di costruzione sul cartamodello (⇧- o ⌘-clic ne aggiunge uno) per vincolarli.';

  @override
  String barCorners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count angoli',
      one: '1 angolo',
    );
    return '$_temp0';
  }

  @override
  String barEdges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bordi',
      one: '1 bordo',
    );
    return '$_temp0';
  }

  @override
  String barNotches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tacche',
      one: '1 tacca',
    );
    return '$_temp0';
  }

  @override
  String barLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linee',
      one: '1 linea',
    );
    return '$_temp0';
  }

  @override
  String get barFixedHint =>
      'L’angolo resta dov’è quando il disegno viene ricalcolato.';

  @override
  String get barSmoothHint =>
      'Nessun angolo: il contorno passa in modo continuo per il punto.';

  @override
  String get barCornerHint =>
      'Di nuovo un angolo: i due bordi non sono più allineati.';

  @override
  String get barRemovePointHint =>
      'Rimuovi l’angolo; i suoi due bordi diventano uno.';

  @override
  String get barWidthHint =>
      'Quota la distanza orizzontale tra i due angoli, poi digitala.';

  @override
  String get barHeightHint =>
      'Quota la distanza verticale tra i due angoli, poi digitala.';

  @override
  String get barDistanceHint =>
      'Quota la distanza in linea retta tra i due angoli, poi digitala.';

  @override
  String get barJoinedHint =>
      'I due angoli nello stesso punto (di solito su due pezzi).';

  @override
  String get barLengthHint =>
      'Quota la lunghezza del bordo lungo la sua curva, poi digitala.';

  @override
  String get barHorizontalHint => 'Le estremità del bordo alla stessa altezza.';

  @override
  String get barVerticalHint => 'Le estremità del bordo una sopra l’altra.';

  @override
  String get barAngleHint => 'Quota l’angolo tra i due bordi, poi digitalo.';

  @override
  String get barSameLengthHint => 'I bordi lunghi quanto il primo scelto.';

  @override
  String get barParallelHint => 'I bordi paralleli al primo scelto.';

  @override
  String get barSquareHint => 'I due bordi ad angolo retto.';

  @override
  String get barOnEdgeHint =>
      'L’angolo sul bordo (sul suo prolungamento, per un bordo dritto).';

  @override
  String get barNotchStart => 'Dall’inizio';

  @override
  String get barNotchStartHint =>
      'Quota la distanza della tacca lungo il bordo dal suo inizio; la mantiene quando il bordo cambia.';

  @override
  String get barNotchEnd => 'Dalla fine';

  @override
  String get barNotchEndHint =>
      'Quota la distanza della tacca lungo il bordo dalla sua fine; la mantiene quando il bordo cambia.';

  @override
  String get barRemoveNotch => 'Rimuovi tacca';

  @override
  String get barRemoveNotchHint => 'Rimuovi la tacca.';

  @override
  String get barGuideDistanceHint =>
      'Quota la distanza dell’angolo dalla linea, poi digitala; spostando la linea si sposta l’angolo.';

  @override
  String get barOnGuideHint =>
      'L’angolo sulla linea; spostando la linea si sposta l’angolo.';

  @override
  String get barLevel => 'Orizzontale';

  @override
  String get barLevelHint =>
      'Ruota la linea attorno alla prima estremità per renderla orizzontale.';

  @override
  String get barUpright => 'Verticale';

  @override
  String get barUprightHint =>
      'Ruota la linea attorno alla prima estremità per renderla verticale.';

  @override
  String get barRemoveLine => 'Rimuovi linea';

  @override
  String get barRemoveLineHint =>
      'Rimuovi la linea di costruzione (e i suoi vincoli).';

  @override
  String get barRotateHint =>
      'Ruota il pezzo di un angolo che digiti. La maniglia rotonda del riquadro lo ruota a mano.';

  @override
  String get barScaleHint =>
      'Allarga o allunga il pezzo di una percentuale. Gli angoli del riquadro lo scalano a mano.';

  @override
  String get barMirrorHint =>
      'Aggiungi una copia speculare che segue questo pezzo.';

  @override
  String get barJoinHint =>
      'Unisci un altro pezzo a questo: sceglilo nell’elenco.';

  @override
  String get barCutOutHint =>
      'Ritaglia la forma di un altro pezzo da questo: sceglilo nell’elenco.';

  @override
  String get barDeleteHint => 'Elimina il pezzo.';

  @override
  String get barNothing => 'Nessuna selezione';

  @override
  String get barShortRotate => 'Ruota';

  @override
  String get barShortScale => 'Scala';

  @override
  String get barShortFromStart => 'Dall’inizio';

  @override
  String get barShortFromEnd => 'Dalla fine';

  @override
  String get barDeleteAllHint => 'Elimina i pezzi selezionati.';

  @override
  String get dimensionRename => 'Nome: le formule possono usare questa quota';

  @override
  String get dimensionNameTitle => 'Nome della quota';

  @override
  String get dimensionNameHelp =>
      'Lettere, cifre e _, iniziando con una lettera. Le formule la usano poi come una variabile: la lunghezza di una testa di manica può essere \"armhole + 1.5 cm\". Vuoto: nessun nome.';

  @override
  String get constrain => 'Vincola';

  @override
  String get removeConstraint => 'Rimuovi';

  @override
  String get pointSmooth => 'Curvo';

  @override
  String get pointCorner => 'Angolo';

  @override
  String get pointRemove => 'Rimuovi punto';

  @override
  String get symmetricPiece => 'Pezzo simmetrico';

  @override
  String get unlinkHalves => 'Separa le metà';

  @override
  String get unfold => 'Apri qui';

  @override
  String get makeArc => 'Arco';

  @override
  String snapKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'perpendicular': 'In squadra',
      'parallel': 'Parallelo',
      'point': 'Punto',
      'midpoint': 'Metà',
      'crossing': 'Incrocio',
      'edge': 'Sul bordo',
      'guide': 'Sulla linea',
      'axis': 'Sull’asse',
      'horizontal': 'Stessa altezza',
      'vertical': 'Allineato',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get errDerived =>
      'Questa parte segue la metà disegnata o il pezzo originale: modifica quello.';

  @override
  String get errUnsolvable =>
      'Questi vincoli non possono valere tutti insieme: non è stato modificato nulla.';

  @override
  String get errSymmetric => 'Pezzo simmetrico: prima separa le sue metà.';

  @override
  String get errNotStraight => 'Serve un bordo dritto.';

  @override
  String get errDuplicate => 'Già vincolato in questo modo.';

  @override
  String get formulaTip =>
      'Formula: calcola questo valore dalle misure del corpo';

  @override
  String get formulaTitle => 'Formula';

  @override
  String get formulaHelp =>
      'Misure: height (altezza), bust (seno), waist (vita), hips (fianchi). Unità: mm, cm, in. + − × ÷, min, max. Anche le tue variabili. Vuoto: il valore resta com’è.';

  @override
  String get variables => 'Variabili';

  @override
  String get variablesHint =>
      'Nomi per le formule, come ease = 2 cm. I pezzi con formule si ridisegnano per un nuovo corpo e in ogni taglia.';

  @override
  String get variable => 'Variabile';

  @override
  String get variableName => 'Nome';

  @override
  String get variableAdd => 'Aggiungi una variabile';

  @override
  String get errGradedByFormula =>
      'Questo punto è sviluppato da formule: modifica quelle.';

  @override
  String errFormulaSyntax(String at) {
    return 'La formula non è leggibile al carattere $at.';
  }

  @override
  String errFormulaUnknown(String name) {
    return '“$name” non è né una misura né una variabile.';
  }

  @override
  String errFormulaNoBody(String name) {
    return '“$name” richiede le misure del corpo: prima impostale.';
  }

  @override
  String errFormulaCycle(String name) {
    return '“$name” è calcolato da sé stesso.';
  }

  @override
  String get errFormulaUnit =>
      'Le unità non corrispondono (una lunghezza richiede un’unità, come 10 mm).';

  @override
  String get errFormulaDomain =>
      'La formula non ha valore (una divisione per zero?).';

  @override
  String errFormulaRange(String value) {
    return 'La formula dà $value: troppo piccolo per questa quota.';
  }

  @override
  String errFormulaBadName(String name) {
    return '“$name” non può essere il nome di una variabile: una lettera, poi lettere, cifre o _.';
  }

  @override
  String get toolDetails => 'Pince e pieghe';

  @override
  String get toolDart => 'Pince';

  @override
  String get toolDartHint =>
      'Clicca un bordo dove va la pince: disegnata, piegata e cucita';

  @override
  String get toolPleat => 'Piega';

  @override
  String get toolPleatHint =>
      'Clicca un bordo dove inizia la piega: piegata e cucita';

  @override
  String get toolHole => 'Foro';

  @override
  String get toolHoleHint =>
      'Seleziona un pezzo, poi clicca gli angoli di un foro al suo interno';

  @override
  String get hintDart => 'Pince: clicca un bordo dove va · V per uscire';

  @override
  String get hintPleat => 'Piega: clicca un bordo dove inizia · V per uscire';

  @override
  String get hintHole =>
      'Foro: clicca i suoi angoli nel pezzo selezionato, Invio per ritagliarlo · Esc annulla';

  @override
  String get toastHoleAdded => 'Foro ritagliato.';

  @override
  String get holeSelectFirst =>
      'Prima seleziona il pezzo in cui ritagliare il foro.';

  @override
  String get dartWidth => 'Larghezza al bordo';

  @override
  String get dartLength => 'Lunghezza';

  @override
  String get pleatDepth => 'Profondità';

  @override
  String get pleatStitched => 'Impunturata';

  @override
  String get pleatKnife => 'A coltello';

  @override
  String get pleatBox => 'A cannone';

  @override
  String get join => 'Unisci';

  @override
  String get cutOut => 'Ritaglia';

  @override
  String get ease => 'Agio';

  @override
  String get errOverlaps => 'Questo tratto è già cucito.';

  @override
  String get errNotWholeEdges =>
      'Funziona sulle cuciture tra due bordi interi.';

  @override
  String get errApart => 'Il risultato sarebbe più pezzi, o niente.';

  @override
  String get errHasHoles => 'Questo pezzo ha dei fori: prima chiudili.';

  @override
  String get rotatePiece => 'Ruota';

  @override
  String get rotatePieceHint =>
      'In senso antiorario; un angolo negativo ruota nell’altro senso.';

  @override
  String get rotateAngle => 'Angolo';

  @override
  String get scalePiece => 'Scala';

  @override
  String get scaleAcross => 'In larghezza';

  @override
  String get scaleUpDown => 'In altezza';

  @override
  String get errConstrained =>
      'Questo pezzo ha quote o vincoli che non varrebbero più: prima rimuovili.';

  @override
  String get errNotJoined =>
      'Questi bordi non sono consecutivi su uno stesso pezzo.';

  @override
  String get close => 'Chiudi';

  @override
  String get marker => 'Piazzamento';

  @override
  String get exportMarker => 'Piazzamento: i pezzi disposti sul tessuto…';

  @override
  String get markerHint =>
      'I pezzi, con i margini di cucitura, disposti sul tessuto secondo il drittofilo. Scegli le taglie da tagliare e l’altezza del tessuto: ottieni la lunghezza da acquistare e il suo costo.';

  @override
  String get markerGarment => 'Capo';

  @override
  String get markerSizes => 'Taglie da tagliare';

  @override
  String get markerWidth => 'Altezza tessuto';

  @override
  String get markerLayOut => 'Disponi';

  @override
  String get markerLength => 'Lunghezza';

  @override
  String get markerEfficiency => 'Tessuto usato';

  @override
  String get markerYardage => 'Da comprare';

  @override
  String get markerCost => 'Costo';

  @override
  String get markerNoPrice =>
      'Dai al tessuto un prezzo al metro (ispettore, senza nulla selezionato, sotto il capo) per vedere il costo.';

  @override
  String get markerSaveSvg => 'Salva SVG';

  @override
  String get markerSavePdf => 'Salva PDF';

  @override
  String get tpDecimal => ',';

  @override
  String get tpSizes => 'Taglie';

  @override
  String get tpSample => 'campione';

  @override
  String get tpViews => 'Viste';

  @override
  String get tpFront => 'Davanti';

  @override
  String get tpBack => 'Dietro';

  @override
  String get tpColourways => 'Varianti colore';

  @override
  String get tpMaterials => 'Distinta materiali';

  @override
  String get tpFabrics => 'Tessuti';

  @override
  String get tpGarment => 'Capo';

  @override
  String get tpFabric => 'Tessuto';

  @override
  String get tpColour => 'Colore';

  @override
  String get tpWeight => 'Grammatura (g/m²)';

  @override
  String get tpWidth => 'Altezza (cm)';

  @override
  String get tpPrice => 'Prezzo al metro';

  @override
  String get tpConsumption => 'Tessuto per capo (m)';

  @override
  String get tpCost => 'Costo per capo';

  @override
  String get tpConsumptionBySize => 'Tessuto per capo per taglia (m)';

  @override
  String get tpTrims => 'Accessori';

  @override
  String get tpNoTrims => 'Nessun accessorio.';

  @override
  String get tpMeasurements => 'Misure';

  @override
  String get tpSizeChart => 'Tabella taglie (corpo, cm)';

  @override
  String get tpSize => 'Taglia';

  @override
  String get tpHeight => 'Altezza';

  @override
  String get tpBust => 'Seno';

  @override
  String get tpWaist => 'Vita';

  @override
  String get tpHips => 'Fianchi';

  @override
  String get tpPieces => 'Pezzi';

  @override
  String get tpPiece => 'Pezzo';

  @override
  String get tpLength => 'Lunghezza (cm)';

  @override
  String get tpPieceWidth => 'Larghezza (cm)';

  @override
  String get tpPerimeter => 'Linea di cucitura (cm)';

  @override
  String get tpArea => 'Area (cm²)';

  @override
  String get tpCutArea => 'Area di taglio (cm²)';

  @override
  String get tpAllowance => 'Margine (mm)';

  @override
  String get tpMass => 'Massa (g)';

  @override
  String get tpPiecesBySize => 'Pezzi per taglia: lunghezza x larghezza (cm)';

  @override
  String get tpPattern => 'Cartamodello';

  @override
  String get tpSewing => 'Note di confezione';

  @override
  String get tpSeams => 'Cuciture';

  @override
  String get tpSideA => 'Lato A';

  @override
  String get tpSideB => 'Lato B';

  @override
  String get tpLengthA => 'Lunghezza A (mm)';

  @override
  String get tpLengthB => 'Lunghezza B (mm)';

  @override
  String get tpEase => 'Agio (mm)';

  @override
  String get tpGathered => 'Arricciata';

  @override
  String get tpYes => 'sì';

  @override
  String get tpNoSeams => 'Ancora nessuna cucitura.';

  @override
  String get tpNotes => 'Note';

  @override
  String get exportTechpack => 'Scheda tecnica (PDF)…';

  @override
  String get exportProjector => 'Proiettore: il cartamodello in scala 1:1…';

  @override
  String get techpackLetter => 'Pagine Letter';

  @override
  String get garmentNotes => 'Note';

  @override
  String get garmentNotesHint =>
      'Note di confezione e finitura, stampate nella scheda tecnica';

  @override
  String projectorHelp(String step) {
    return 'Trascina o usa i tasti freccia per portare il cartamodello sotto il proiettore (Maiusc: $step). Home: torna al centro. M: specchia · R: ruota · I: contrasto · C: calibra · Esc: chiudi.';
  }

  @override
  String get projectorCalibrate => 'Calibra';

  @override
  String get projectorMirror => 'Specchia';

  @override
  String get projectorTurn => 'Ruota';

  @override
  String get projectorContrast => 'Contrasto';

  @override
  String projectorCalibrateHint(String side) {
    return 'Il quadrato qui sotto dovrebbe avere il lato di $side sul tavolo. Misura i lati con un righello e digitali.';
  }

  @override
  String get projectorMeasuredWidth => 'Larghezza misurata';

  @override
  String get projectorMeasuredHeight => 'Altezza misurata';

  @override
  String get projectorApply => 'Applica';

  @override
  String get projectorReset => 'Reimposta';

  @override
  String get projectorNothing => 'Nessun pezzo da proiettare.';

  @override
  String get fabricBought => 'All’acquisto';

  @override
  String get fabricWeight => 'Grammatura';

  @override
  String get fabricWidth => 'Altezza';

  @override
  String get fabricPrice => 'Prezzo / m';

  @override
  String get cutArea => 'Area di taglio';

  @override
  String get pieceMass => 'Massa';

  @override
  String get errMarkerTooNarrow =>
      'Un pezzo è più largo del tessuto: scegli un tessuto più alto.';

  @override
  String get errLineOutside =>
      'Una linea disegnata su un pezzo ora ne esce: riportala all’interno del pezzo o eliminala.';

  @override
  String garmentTotals(int pieces, String area, String mass) {
    String _temp0 = intl.Intl.pluralLogic(
      pieces,
      locale: localeName,
      other: '$pieces pezzi',
      one: '1 pezzo',
    );
    return '$_temp0 · $area di tessuto tagliato · $mass g';
  }

  @override
  String get fitTip => 'Mostra dove il capo stringe';

  @override
  String get fitOff => 'Colori del tessuto';

  @override
  String get fitStrain => 'Allungamento';

  @override
  String get fitGap => 'Distanza dal corpo';

  @override
  String get fitStrainTitle => 'Allungamento oltre il cartamodello';

  @override
  String get fitGapTitle => 'Distanza dal corpo';

  @override
  String get fitLoose => 'largo';

  @override
  String get fitTight => 'stretto';

  @override
  String fitTightest(String value, String piece) {
    return 'Più stretto: $value su $piece';
  }

  @override
  String get toolTape => 'Metro a nastro';

  @override
  String get toolTapeHint =>
      'Clicca sul capo 3D: la sua circonferenza in quel punto, quella del corpo e l’agio; o una lunghezza tra due punti';

  @override
  String get hintTape =>
      'Metro: clicca sul capo 3D per misurarne la circonferenza in quel punto, o due punti per una lunghezza · trascina per ruotare la vista · V per uscire';

  @override
  String get tapeHint => 'Clicca sul capo drappeggiato.';

  @override
  String get tapeClose => 'Metti via il metro';

  @override
  String get tapeHeight => 'Altezza';

  @override
  String get tapeGarment => 'Capo';

  @override
  String get tapeBody => 'Corpo';

  @override
  String get tapeEase => 'Agio';

  @override
  String get tapeGap => 'Distanza qui';

  @override
  String get tapeOpen => 'Qui il capo non fa il giro completo: nessun agio.';

  @override
  String get tapeRound => 'Giro';

  @override
  String get tapeLength => 'Lunghezza';

  @override
  String get tapeFirstPoint => 'Clicca il primo punto sul capo drappeggiato.';

  @override
  String get tapeSecondPoint => 'Clicca il secondo punto.';

  @override
  String get tapeAlong => 'Lungo il tessuto';

  @override
  String get tapeTaut => 'Metro teso';

  @override
  String get tapeStraight => 'In linea retta';

  @override
  String get tapeNotJoined =>
      'Il tessuto non collega questi punti: solo in linea retta.';

  @override
  String get printTitle => 'Fantasia';

  @override
  String get printHint =>
      'Segue il drittofilo di ogni pezzo, a grandezza reale.';

  @override
  String get printNone => 'Nessuna fantasia';

  @override
  String get printStripes => 'Righe';

  @override
  String get printGingham => 'Vichy';

  @override
  String get printDots => 'Pois';

  @override
  String get printTwill => 'Saia';

  @override
  String get printImage => 'La tua immagine (PNG, JPEG)…';

  @override
  String get printImages => 'Immagini';

  @override
  String get printMissing =>
      'L’immagine non è leggibile: viene mostrato il colore pieno.';

  @override
  String get printWidth => 'Larghezza motivo';

  @override
  String get printAngle => 'Angolo sul drittofilo';

  @override
  String get reliefTitle => 'Rilievo';

  @override
  String get reliefHint => 'Il rilievo dei fili, visto da vicino e nelle foto.';

  @override
  String reliefFabric(String weave) {
    return 'Del tessuto ($weave)';
  }

  @override
  String get reliefPlain => 'Tela';

  @override
  String get reliefTwill => 'Saia';

  @override
  String get reliefSatin => 'Raso';

  @override
  String get reliefKnit => 'Maglia';

  @override
  String get reliefNone => 'Liscio';

  @override
  String get reliefImages => 'Le tue mappe…';

  @override
  String get reliefNormalPick => 'Normal map (PNG, JPEG)';

  @override
  String get reliefRoughnessPick => 'Mappa di rugosità (facoltativa)';

  @override
  String get reliefStrength => 'Intensità';

  @override
  String get piecePrint => 'Fantasia su questo pezzo';

  @override
  String get piecePrintAcross => 'Sposta di lato';

  @override
  String get piecePrintUp => 'Sposta in su';

  @override
  String get piecePrintTurn => 'Rotazione';

  @override
  String get errTextureFormat => 'Questo file non è un’immagine PNG o JPEG.';

  @override
  String get errTextureBad => 'Questa immagine non è leggibile.';

  @override
  String get errTextureTooLarge =>
      'Questa immagine è troppo grande (al massimo 16384 pixel per lato).';

  @override
  String get toolTrims => 'Accessori';

  @override
  String get toolButton => 'Bottone';

  @override
  String get toolButtonHint =>
      'Clicca dove va il bottone, poi dove si abbottona: l’estremità dell’asola, sul pezzo che si sovrappone';

  @override
  String get toolZipper => 'Cerniera';

  @override
  String get toolZipperHint =>
      'Clicca un bordo vicino al fondo della cerniera, poi il bordo a cui si chiude';

  @override
  String get toastButtonAdded => 'Bottone aggiunto.';

  @override
  String get toastZipperAdded => 'Cerniera aggiunta.';

  @override
  String get buttonClickPiece => 'Clicca su un pezzo.';

  @override
  String get trimsTitle => 'Bottoni e cerniere';

  @override
  String trimButton(String size) {
    return 'Bottone · $size';
  }

  @override
  String trimButtonhole(String size, String piece) {
    return 'Asola · bottone da $size su $piece';
  }

  @override
  String get trimButtoned => 'Abbottonato';

  @override
  String trimZipper(String length) {
    return 'Cerniera · $length';
  }

  @override
  String get trimOpen => 'Aperta';

  @override
  String get buttonAll => 'Abbottona tutto';

  @override
  String get unbuttonAll => 'Sbottona tutto';

  @override
  String get trimRemove => 'Rimuovi';

  @override
  String get tpTrim => 'Accessorio';

  @override
  String get tpTrimSize => 'Misura';

  @override
  String get tpQuantity => 'Quantità';

  @override
  String get tpPlacement => 'Su';

  @override
  String get tpButton => 'Bottone';

  @override
  String get tpZipper => 'Cerniera';

  @override
  String get errOutsidePiece => 'Mettilo all’interno del pezzo.';

  @override
  String get bodyMenuMeasurements => 'Impostazioni del corpo…';

  @override
  String get bodyMenuImport => 'Importa corpo…';

  @override
  String get bodyMenuCheck => 'Verifica corpo…';

  @override
  String get bodyMenuPoints => 'Mostra punti di disposizione';

  @override
  String get bodyMenuBuiltin => 'Usa il corpo integrato';

  @override
  String get bodyFiles => 'Corpi 3D (OBJ, glTF, GLB, PLY, STL)';

  @override
  String get bodyImported =>
      'Corpo importato: verificalo prima del drappeggio.';

  @override
  String get bodyBuiltinBack => 'Tornato al corpo integrato.';

  @override
  String get bodyCheckTitle => 'Verifica corpo';

  @override
  String bodyCheckSummary(String file, String triangles, String height) {
    return '$file · $triangles triangoli · alto $height m';
  }

  @override
  String get bodyCheckReady => 'Può essere drappeggiato.';

  @override
  String get bodyCheckNotReady =>
      'Non può ancora essere drappeggiato: vedi sotto.';

  @override
  String get bodyCheckAllGood => 'Niente da correggere.';

  @override
  String get bodyReading => 'Come viene letto il file';

  @override
  String get bodyUnits => 'Unità';

  @override
  String get unitMetres => 'Metri';

  @override
  String get unitCentimetres => 'Centimetri';

  @override
  String get unitMillimetres => 'Millimetri';

  @override
  String get unitInches => 'Pollici';

  @override
  String unitOther(String metres) {
    return '$metres m per unità';
  }

  @override
  String get bodyUp => 'Asse verticale';

  @override
  String get bodyTurn => 'Rotazione';

  @override
  String get bodyPoints => 'Punti di disposizione';

  @override
  String bodyPointsHint(String unit) {
    return 'All’interno del corpo, in $unit: larghezza (sinistra +), altezza, profondità (davanti +). Trascinali nella vista 3D con Corpo › Mostra punti di disposizione.';
  }

  @override
  String get bodyGuessAgain => 'Ricalcola';

  @override
  String get bodyHasWarnings => 'Il corpo ha punti da verificare.';

  @override
  String get pointChest => 'Torace';

  @override
  String get pointWaist => 'Vita';

  @override
  String get pointHips => 'Fianchi';

  @override
  String get pointCrotch => 'Cavallo';

  @override
  String get pointLeftShoulder => 'Spalla sinistra';

  @override
  String get pointLeftElbow => 'Gomito sinistro';

  @override
  String get pointLeftWrist => 'Polso sinistro';

  @override
  String get pointRightShoulder => 'Spalla destra';

  @override
  String get pointRightElbow => 'Gomito destro';

  @override
  String get pointRightWrist => 'Polso destro';

  @override
  String get pointLeftThigh => 'Coscia sinistra';

  @override
  String get pointLeftShin => 'Stinco sinistro';

  @override
  String get pointRightThigh => 'Coscia destra';

  @override
  String get pointRightShin => 'Stinco destro';

  @override
  String checkFileUnavailable(String file) {
    return 'Il file del corpo $file manca o è stato modificato: importalo di nuovo.';
  }

  @override
  String checkMeshOpen(int holes, int edges) {
    String _temp0 = intl.Intl.pluralLogic(
      holes,
      locale: localeName,
      other: '$holes fori nella superficie ($edges spigoli aperti): chiusi',
      one: '1 foro nella superficie ($edges spigoli aperti): chiuso',
    );
    return '$_temp0 per il tessuto il meglio possibile.';
  }

  @override
  String checkMeshNonManifold(String edges) {
    return '$edges spigoli sono condivisi da più di due triangoli.';
  }

  @override
  String checkMeshPieces(String pieces) {
    return '$pieces parti staccate oltre al corpo.';
  }

  @override
  String checkMeshHeavy(String triangles) {
    return '$triangles triangoli: le viste e il drappeggio saranno più lenti.';
  }

  @override
  String checkMeshCoarse(String triangles) {
    return 'Solo $triangles triangoli: il corpo apparirà sfaccettato.';
  }

  @override
  String checkMeshReoriented(String triangles) {
    return '$triangles triangoli sono stati girati verso l’esterno come i loro vicini.';
  }

  @override
  String get checkMeshInsideOut =>
      'La superficie era rivolta verso l’interno: è stata girata.';

  @override
  String checkMeshDegenerate(String triangles) {
    return '$triangles triangoli piatti vengono ignorati.';
  }

  @override
  String checkScaleHeight(String height) {
    return 'Alto $height m: le unità sono giuste?';
  }

  @override
  String get checkOrientationUp =>
      'Il corpo è più largo che alto: l’asse verticale è giusto?';

  @override
  String get checkOrientationFacing =>
      'I piedi puntano all’indietro: ruota il corpo di 180°.';

  @override
  String checkPointsOutside(String point) {
    return '$point è fuori dal corpo.';
  }

  @override
  String checkPointsSide(String point) {
    return '$point è sul lato sbagliato del corpo.';
  }

  @override
  String checkMeasurementsClamped(String measurement) {
    return 'Una misura ($measurement) era fuori dai limiti ed è stata riportata al loro interno.';
  }

  @override
  String get checkMotionFileSkeleton => 'Si muove con lo scheletro del file.';

  @override
  String get checkMotionPoints =>
      'Si muove con uno scheletro posizionato dai punti di disposizione: spostali se un arto si piega nel punto sbagliato.';

  @override
  String errModelMalformed(String format, String detail) {
    return 'Questo file $format non è leggibile: $detail';
  }

  @override
  String get errModelExternalBuffers =>
      'Questo glTF tiene i dati in file separati: salvalo come un unico .glb.';

  @override
  String errModelCompressed(String extension) {
    return 'Questo glTF è compresso ($extension): salvalo senza compressione.';
  }

  @override
  String get errModelEmpty => 'Questo file non contiene triangoli.';

  @override
  String errModelTooLarge(String triangles, String limit) {
    return 'Questo corpo ha $triangles triangoli, più di $limit: prima semplificalo.';
  }

  @override
  String errBodyUnavailable(String file) {
    return 'Il file del corpo $file manca o è stato modificato: importalo di nuovo.';
  }

  @override
  String get errNoImportedBody => 'L’avatar non ha un corpo importato.';

  @override
  String get exportModel => 'Per programmi 3D…';

  @override
  String get modelTitle => 'Esporta il capo in 3D';

  @override
  String get modelIntro =>
      'Il capo come lo mostra la vista 3D, per Blender, Maya, 3ds Max e altri programmi 3D.';

  @override
  String get modelGltfHint =>
      'Un unico file .glb con i pezzi, i colori, la stampa e il rilievo del tessuto. La scelta migliore per Blender.';

  @override
  String get modelUsdHint =>
      'Il formato aperto del cinema e degli studi 3D, per Maya, 3ds Max, Blender e Unreal. Un unico file .usdz con i pezzi, i colori, la stampa e il rilievo.';

  @override
  String get modelObjHint =>
      'Si legge quasi ovunque. Pezzi, colori e stampa; il file dei materiali e le immagini vengono salvati accanto.';

  @override
  String get modelStlHint =>
      'Solo triangoli, in millimetri, per la stampa 3D: senza colori né capelli. Il tessuto non ha spessore.';

  @override
  String get modelFbxHint =>
      'Per i programmi che non leggono di meglio. Convertito dal Blender installato su questo computer, in pochi secondi.';

  @override
  String get modelMovement => 'Movimento';

  @override
  String get modelFps => 'immagini al secondo';

  @override
  String get modelMovementHint =>
      'Il tessuto viene simulato mentre il corpo si muove, a partire dal drappeggio che vedi: calcola circa un minuto per qualche secondo di movimento, e da 10 a 20 MB al secondo.';

  @override
  String get errBlenderMissing =>
      'FBX richiede Blender, che non è stato trovato su questo computer. Installalo gratis da blender.org, oppure esporta in glTF.';

  @override
  String errBlenderFailed(String detail) {
    return 'Blender non ha potuto convertire il capo: $detail';
  }

  @override
  String get exportGame => 'Per un motore di gioco (glTF)…';

  @override
  String get gameTitle => 'Esporta per un motore di gioco';

  @override
  String get gameIntro =>
      'Il capo come lo mostra la vista 3D, in un unico file GLB: livelli di dettaglio più leggeri, le pieghe impresse in normal map, e si muove con lo scheletro del corpo.';

  @override
  String get gameEngine => 'Motore';

  @override
  String get gameGeneric => 'Generico';

  @override
  String get gameLods => 'Livelli di dettaglio';

  @override
  String get gameLodsHint =>
      'Percentuali dei triangoli, la prima 100: per esempio 100, 50, 20. I bordi dei pezzi non si spostano mai.';

  @override
  String get gameNormalMap => 'Normal map';

  @override
  String get gameNoMap => 'Nessuna';

  @override
  String get gameNormalMapHint =>
      'Le pieghe del capo completo, impresse per ogni livello più leggero.';

  @override
  String get gameSides => 'Facce posteriori';

  @override
  String get gameDoubleSided => 'Doppia faccia';

  @override
  String get gameThickness => 'Spessore';

  @override
  String get gameThicknessMm => 'Spessore';

  @override
  String get gameSkin => 'Lega allo scheletro del corpo';

  @override
  String get gameSkinHint =>
      'Il capo si muove con il corpo, con i movimenti integrati e quelli catturati del progetto come animazioni.';

  @override
  String get gameAvatar => 'Includi il corpo';

  @override
  String get gameExport => 'Esporta…';

  @override
  String get mm => 'mm';

  @override
  String get errLods =>
      'Livelli di dettaglio: inizia da 100 e scendi, ciascuno sopra 0, al massimo cinque.';

  @override
  String get errTextureSize =>
      'Scegli nessuna mappa, o una potenza di due da 256 a 4096.';

  @override
  String get errNoSkeleton =>
      'Non c’è un avatar a cui legare il capo: esporta senza legarlo.';

  @override
  String get errNoBodyToMove =>
      'Questo progetto non ha un corpo che possa muoversi: esporta il capo fermo.';

  @override
  String get motionImport => 'Importa un movimento catturato…';

  @override
  String get motionFiles => 'Motion capture (BVH)';

  @override
  String errMotionFormat(String detail) {
    return 'Questo file BVH non è leggibile: $detail';
  }

  @override
  String errMotionSkeleton(String bone) {
    return 'Lo scheletro di questo movimento non ha un’articolazione per: $bone.';
  }

  @override
  String errMotionTooShort(String seconds) {
    return 'Questo movimento è troppo breve: servono almeno $seconds s.';
  }

  @override
  String get motionLibrary => 'Libreria movimenti';

  @override
  String get motionLibraryMenu => 'Libreria movimenti…';

  @override
  String get motionLibrarySubtitle =>
      'Movimenti catturati (file BVH) che puoi usare in ogni progetto.';

  @override
  String get motionLibraryEmpty =>
      'Ancora nessun movimento: aggiungi qui dei file BVH, o aggiungi un movimento alla libreria quando lo importi.';

  @override
  String get motionLibraryAdd => 'Aggiungi file…';

  @override
  String get motionLibraryPlay => 'Riproduci sull’avatar';

  @override
  String motionLibraryDeleteConfirm(String name) {
    return 'Eliminare “$name” dalla libreria? I progetti che lo usano mantengono la loro copia.';
  }

  @override
  String get motionImported => 'Movimento importato nel progetto.';

  @override
  String get motionAddToLibrary => 'Aggiungi alla libreria';

  @override
  String motionAddedToLibrary(String name) {
    return 'Aggiunto alla libreria: $name';
  }

  @override
  String errLibraryName(String name) {
    return '“$name” non può essere il nome di un movimento: evita / \\ : * ? \" < > | e un punto all’inizio o alla fine.';
  }

  @override
  String errLibraryExists(String name) {
    return 'La libreria ha già un movimento chiamato “$name”.';
  }

  @override
  String errLibraryMissing(String name) {
    return 'La libreria non ha più un movimento chiamato “$name”.';
  }

  @override
  String errLibraryIo(String detail) {
    return 'Impossibile leggere o scrivere la libreria movimenti: $detail';
  }

  @override
  String get barElastic => 'Elastico';

  @override
  String get barElasticHint =>
      'Cuci un elastico lungo questo bordo: arriccia durante il drappeggio.';

  @override
  String get barShirring => 'Smock';

  @override
  String get barShirringHint =>
      'File di elastico attraverso il pezzo, parallele a questo bordo.';

  @override
  String get elasticTitle => 'Elastico';

  @override
  String get elasticRatio => 'Lunghezza a riposo';

  @override
  String get elasticWidth => 'Larghezza';

  @override
  String get shirringTitle => 'Smock';

  @override
  String get shirringRows => 'File';

  @override
  String get shirringFirst => 'Prima fila dal bordo';

  @override
  String get shirringGap => 'Tra le file';

  @override
  String get detailsTitle => 'Dettagli di confezione';

  @override
  String detailElastic(String length, String width) {
    return 'Elastico · $length, largo $width';
  }

  @override
  String get tpElastic => 'Elastico';

  @override
  String get tpElasticBySize => 'Elastico per capo per taglia (cm)';

  @override
  String get errHasElastic => 'Questo tratto ha già un elastico.';

  @override
  String get barTopstitch => 'Impuntura';

  @override
  String get barTopstitchHint =>
      'File di punti lungo questo bordo, visibili sul dritto.';

  @override
  String get topstitchTitle => 'Impuntura';

  @override
  String get topstitchRows => 'File';

  @override
  String get topstitchDistance => 'Dal bordo';

  @override
  String get topstitchGap => 'Tra le file';

  @override
  String get topstitchStitch => 'Lunghezza punto';

  @override
  String get threadNormal => 'Filo per cucire';

  @override
  String get threadHeavy => 'Filo per impunture';

  @override
  String detailTopstitch(int rows, String distance, String stitch) {
    String _temp0 = intl.Intl.pluralLogic(
      rows,
      locale: localeName,
      other: '$rows file',
      one: '1 fila',
    );
    return '$_temp0 · a $distance dal bordo, punti da $stitch';
  }

  @override
  String get errOtherKind => 'È un altro tipo di dettaglio.';

  @override
  String get tpTopstitching => 'Impunture';

  @override
  String get tpRows => 'File';

  @override
  String get tpRowDistance => 'Dal bordo (mm)';

  @override
  String get tpRowGap => 'Tra le file (mm)';

  @override
  String get tpStitch => 'Punto (mm)';

  @override
  String get tpSpi => 'Punti per pollice';

  @override
  String get tpThread => 'Filo';

  @override
  String get tpThreadNormal => 'normale';

  @override
  String get tpThreadHeavy => 'spesso';

  @override
  String get tpElastics => 'Elastici';

  @override
  String get tpRatio => 'Lunghezza a riposo (%)';

  @override
  String get tpElasticWidth => 'Larghezza (mm)';

  @override
  String get tpRelaxed => 'A riposo (cm)';

  @override
  String get barInterfacing => 'Teletta';

  @override
  String get barInterfacingHint =>
      'Applica una teletta termoadesiva su tutto il pezzo: più rigido, mantiene la forma.';

  @override
  String get barInterfacingBandHint =>
      'Applica una teletta termoadesiva in una fascia lungo questo bordo (una paramontura, un cinturino).';

  @override
  String get interfacingTitle => 'Teletta';

  @override
  String get interfacingWidth => 'Larghezza fascia';

  @override
  String get interfacingLight => 'leggera';

  @override
  String get interfacingMedium => 'media';

  @override
  String get interfacingHeavy => 'pesante';

  @override
  String detailInterfacing(String weight, String area) {
    return 'Teletta, $weight · $area';
  }

  @override
  String get errNotClosed => 'Usa una linea chiusa su questo pezzo.';

  @override
  String get tpInterfacing => 'Teletta';

  @override
  String get tpInterfacingFabric => 'Tipo';

  @override
  String get tpInterfacingWeight => 'Peso';

  @override
  String get tpInterfacingArea => 'Area (m²)';

  @override
  String get tpWoven => 'tessuta';

  @override
  String get tpNonWoven => 'non tessuta';

  @override
  String get tpKnit => 'maglia';

  @override
  String get barQuilting => 'Trapuntatura';

  @override
  String get barQuiltingHint =>
      'Trapunta il pezzo su un’imbottitura: si gonfia tra le linee cucite.';

  @override
  String get quiltingTitle => 'Trapuntatura';

  @override
  String get quiltingSpacing => 'Tra le linee';

  @override
  String get quiltingLoft => 'Imbottitura';

  @override
  String get quiltingDiamonds => 'rombi';

  @override
  String get quiltingChannels => 'canali';

  @override
  String detailQuilting(String pattern, String spacing, String loft) {
    return 'Trapuntato a $pattern · ogni $spacing, imbottitura $loft';
  }

  @override
  String get tpPadding => 'Imbottitura';

  @override
  String get tpLoft => 'Spessore (mm)';

  @override
  String get tpPaddingWeight => 'Grammatura (g/m²)';

  @override
  String get tpQuilting => 'Trapuntatura';

  @override
  String get tpPatternKind => 'Motivo';

  @override
  String get tpAngle => 'Angolo (°)';

  @override
  String get tpSpacing => 'Distanza (mm)';

  @override
  String get templateJeans => 'Jeans';

  @override
  String get templateJeansBlurb =>
      'In denim, cinque tasche, carré dietro, patta e passanti.';

  @override
  String get templateShorts => 'Shorts';

  @override
  String get templateShortsBlurb =>
      'La base dei pantaloni, un palmo sopra il ginocchio.';

  @override
  String get libraryOpen => 'Dalla libreria…';

  @override
  String get libraryManage => 'Libreria';

  @override
  String get libraryManageSubtitle =>
      'I tuoi cartamodelli: rinominali, esportali o eliminali, o importane uno. Salva qui un capo dalla sua scheda in un progetto, e da qui aggiungi un cartamodello a un progetto.';

  @override
  String get libraryTitle => 'Libreria cartamodelli';

  @override
  String get librarySubtitle =>
      'Clicca un cartamodello per aggiungerlo a questo progetto, tracciato per il suo corpo. Salva qui i tuoi capi dalla loro scheda.';

  @override
  String get libraryKindTops => 'Top';

  @override
  String get libraryKindBottoms => 'Pantaloni';

  @override
  String get libraryKindDresses => 'Abiti e gonne';

  @override
  String get libraryKindAccessories => 'Accessori';

  @override
  String get libraryMine => 'I miei cartamodelli';

  @override
  String get libraryMineEmpty =>
      'Ancora nessuno: salva un capo dalla sua scheda (il pulsante segnalibro) per aggiungerlo ad altri progetti.';

  @override
  String get libraryImport => 'Importa…';

  @override
  String get libraryTabMine => 'Libreria';

  @override
  String get libraryTabOnline => 'Online';

  @override
  String get libraryOnlineSubtitle =>
      'Cartamodelli dal sito di Rustle3D, liberamente utilizzabili. Clicca su uno per aggiungerlo: resta tra I miei cartamodelli e funziona offline.';

  @override
  String get libraryOnlineManageSubtitle =>
      'Cartamodelli dal sito di Rustle3D, liberamente utilizzabili. Clicca su uno per scaricarlo tra I miei cartamodelli, dove funziona offline.';

  @override
  String get libraryOnlineEmpty => 'Ancora nessun cartamodello online.';

  @override
  String get libraryOnlineRetry => 'Riprova';

  @override
  String get libraryOnlineNewer => 'Richiede un Rustle3D più recente';

  @override
  String get libraryOnlineAdded => 'Nei miei cartamodelli';

  @override
  String get libraryOnlineUpdate => 'Aggiornamento disponibile';

  @override
  String get libraryExport => 'Esporta…';

  @override
  String get libraryPatternFiles => 'Cartamodelli Rustle3D (.r3dp)';

  @override
  String libraryDeleteConfirm(String name) {
    return 'Eliminare “$name” dalla libreria? I progetti a cui è stato aggiunto mantengono i loro capi.';
  }

  @override
  String libraryReplaceConfirm(String name) {
    return 'La libreria ha già un cartamodello chiamato “$name”. Sostituirlo?';
  }

  @override
  String get libraryReplace => 'Sostituisci';

  @override
  String get librarySave => 'Salva nella libreria';

  @override
  String get librarySaveTitle => 'Salva nella libreria cartamodelli';

  @override
  String get librarySaveName => 'Nome';

  @override
  String get librarySaveKind => 'Tipo';

  @override
  String librarySaved(String name) {
    return 'Salvato nella libreria come “$name”.';
  }

  @override
  String get busyLibraryAdd => 'Aggiunta del cartamodello';

  @override
  String get errLibraryNone => 'Nessuna libreria cartamodelli configurata.';

  @override
  String errPatternExists(String name) {
    return 'La libreria ha già un cartamodello chiamato “$name”.';
  }

  @override
  String errPatternMissing(String name) {
    return 'La libreria non ha più un cartamodello chiamato “$name”.';
  }

  @override
  String get templateSweatshirt => 'Felpa';

  @override
  String get templateSweatshirtBlurb =>
      'La felpa senza cappuccio: girocollo, polsi e orlo arricciati.';

  @override
  String get templateBodysuit => 'Body neonato';

  @override
  String get templateBodysuitBlurb =>
      'In jersey, maniche corte, chiuso sotto il cavallo.';

  @override
  String get templatePyjama => 'Pigiama';

  @override
  String get templatePyjamaBlurb =>
      'Casacca e pantaloni in jersey, la casacca sopra i pantaloni.';

  @override
  String get templatePyjamaTop => 'Casacca pigiama';

  @override
  String get templatePyjamaTopBlurb =>
      'Ampia, maniche lunghe arricciate ai polsi.';

  @override
  String get templatePyjamaBottoms => 'Pantaloni pigiama';

  @override
  String get templatePyjamaBottomsBlurb =>
      'Ampi, da infilare: vita elastica, aperti alle caviglie.';

  @override
  String get templateJoggingSuit => 'Tuta da jogging';

  @override
  String get templateJoggingSuitBlurb =>
      'Pantaloni da tuta e una felpa indossata sopra: due capi.';

  @override
  String get bodyAdult => 'Adulto';

  @override
  String get bodyChild => 'Bambino';

  @override
  String get bodyAge => 'Età';

  @override
  String get bodyAgeYears => 'anni';

  @override
  String get bodyGirl => 'Bambina';

  @override
  String get bodyBoy => 'Bambino';

  @override
  String get chartGirls => 'Bambina';

  @override
  String get chartBoys => 'Bambino';

  @override
  String get chartBabies => 'Neonato';

  @override
  String get libraryKindChildren => 'Neonati e bambini';

  @override
  String presetGirls(String size) {
    return 'Bambina $size anni';
  }

  @override
  String presetBoys(String size) {
    return 'Bambino $size anni';
  }

  @override
  String presetBaby(String months) {
    return 'Neonato $months mesi';
  }

  @override
  String get newProjectTitle => 'Nuovo progetto';

  @override
  String get kindWorn => 'Capo';

  @override
  String get kindWornBlurb => 'Indossato: cade su un corpo';

  @override
  String get kindObject => 'Oggetto';

  @override
  String get kindObjectBlurb =>
      'Senza corpo: una borsa, un cuscino, un accessorio';

  @override
  String get garmentSizes => 'Misure del capo';

  @override
  String get templateCushion => 'Cuscino';

  @override
  String get templateCushionBlurb =>
      'Due quadrati cuciti tutto intorno e imbottiti.';

  @override
  String sizeYears(String age) {
    return '$age anni';
  }

  @override
  String sizeMonths(String months) {
    return '$months mesi';
  }

  @override
  String get bodySize => 'Taglia';

  @override
  String get silhouette => 'Silhouette';

  @override
  String get silhouetteBalanced => 'Standard';

  @override
  String get silhouetteBalancedHint => 'Le proporzioni della tabella taglie';

  @override
  String get silhouetteHourglass => 'Clessidra';

  @override
  String get silhouetteHourglassHint => 'Vita segnata';

  @override
  String get silhouettePear => 'Pera';

  @override
  String get silhouettePearHint => 'Fianchi più ampi del seno';

  @override
  String get silhouetteStraight => 'Dritta';

  @override
  String get silhouetteStraightHint => 'Vita poco segnata, fianchi più stretti';

  @override
  String get silhouetteRound => 'Tonda';

  @override
  String get silhouetteRoundHint => 'Più piena in vita';

  @override
  String get silhouetteInverted => 'Triangolo invertito';

  @override
  String get silhouetteInvertedHint =>
      'Fianchi più stretti sotto un torace ampio';

  @override
  String get silhouetteSlim => 'Snella';

  @override
  String get silhouetteSlimHint => 'Più snella della tabella per questa età';

  @override
  String get silhouetteSturdy => 'Robusta';

  @override
  String get silhouetteSturdyHint => 'Più piena della tabella per questa età';

  @override
  String get myBodies => 'I miei corpi';

  @override
  String get myBodiesTip => 'Parti da uno dei tuoi corpi salvati';

  @override
  String chartMeasurements(String chart) {
    return 'Le misure della tabella taglie $chart: cambiale se vuoi.';
  }

  @override
  String get typedMeasurements => 'Le tue misure.';

  @override
  String typedNearestSize(String size) {
    return 'Le tue misure corrispondono a una taglia $size.';
  }

  @override
  String nearestSizeOn(String size, String chart) {
    return 'Taglia più vicina: $size ($chart)';
  }

  @override
  String get stuffing => 'Imbottitura';

  @override
  String get stuffingNone => 'Nessuna';

  @override
  String get stuffingFirm => 'Soda';

  @override
  String get stuffingHint =>
      'Vengono imbottite solo le parti chiuse tutto intorno (un cuscino, un giocattolo); una borsa aperta mantiene la forma delle sue cuciture.';

  @override
  String get objectTitle => 'Oggetto';

  @override
  String get objectSubtitle =>
      'Senza corpo: in 3D l’oggetto fluttua senza peso, nella forma che gli danno le cuciture.';

  @override
  String get objectWear => 'Indossalo su un corpo';

  @override
  String get objectMade =>
      'Il progetto ora è un oggetto: niente corpo, niente peso in 3D.';

  @override
  String get bodyMenuObject => 'Rendilo un oggetto (senza corpo)';

  @override
  String get errObject =>
      'Questo progetto è un oggetto, senza corpo: prima indossalo su un corpo.';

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
      'Come si scrivono le taglie: europee (38), americane (6), britanniche (10) o lettere (M). Ricordato per la prossima volta.';

  @override
  String get unitsTip =>
      'Lunghezze in centimetri o pollici. Ricordato per la prossima volta.';

  @override
  String get versions => 'Versioni';

  @override
  String get versionsTip =>
      'Salva il progetto com’è ora, o torna a una versione salvata';

  @override
  String get versionsHint =>
      'Salva una versione prima di provare qualcosa di nuovo: un clic riporta il progetto a quella versione. Tornare indietro salva anche il progetto com’è ora come versione.';

  @override
  String get versionName => 'Nome (facoltativo)';

  @override
  String get versionSave => 'Salva una versione';

  @override
  String get versionsNone => 'Ancora nessuna versione.';

  @override
  String versionBefore(String name) {
    return 'Prima di tornare a “$name”';
  }

  @override
  String get versionRestore => 'Torna';

  @override
  String versionRestoreConfirm(String name) {
    return 'Tornare a “$name”? Il progetto com’è ora viene salvato come versione, quindi non si perde nulla.';
  }

  @override
  String versionRestored(String name) {
    return 'Tornato a “$name”. Lo stato che hai lasciato è in Versioni.';
  }

  @override
  String errVersionMissing(String id) {
    return 'Questo progetto non ha la versione $id.';
  }

  @override
  String get measureFabric => 'Misura il mio tessuto…';

  @override
  String get measuredFabricInUse => 'Tessuto misurato';

  @override
  String get measureFabricTitle => 'Il mio tessuto, misurato';

  @override
  String get measureFabricIntro =>
      'Tutto facoltativo: ciò che lasci vuoto mantiene il valore del tessuto.';

  @override
  String measureFitted(String values) {
    return 'Nel drappeggio: $values';
  }

  @override
  String get measureWeighed => 'Grammatura';

  @override
  String get measureWeighedHow => 'Pesa un rettangolo di almeno 20 × 20 cm.';

  @override
  String get measureStretchWarp => 'Allungamento in drittofilo';

  @override
  String get measureStretchWeft => 'Allungamento in trama';

  @override
  String get measureStretchBias => 'Allungamento in sbieco';

  @override
  String get measureStretchHow =>
      'Appendi una striscia larga 5 cm con due segni a 20 cm di distanza, poi aggiungi pesi in fondo.';

  @override
  String get measureBendWarp => 'Flessione in drittofilo';

  @override
  String get measureBendWeft => 'Flessione in trama';

  @override
  String get measureBendHow =>
      'Spingi una striscia oltre il bordo di un tavolo finché la punta scende di circa metà della sporgenza.';

  @override
  String get measureLength => 'Lunghezza';

  @override
  String get measureWidth => 'Larghezza';

  @override
  String get measureMass => 'Massa';

  @override
  String get measureMarks => 'Tra i segni';

  @override
  String get measureMarksUnloaded => 'Segni, senza peso';

  @override
  String measureLoad(int n) {
    return 'Peso $n';
  }

  @override
  String get measureOverhang => 'Sporgenza';

  @override
  String get measureDrop => 'Caduta punta';

  @override
  String get measureFitStretch => 'Allungamento';

  @override
  String get measureFitShear => 'Taglio';

  @override
  String get measureFitBending => 'Flessione';

  @override
  String measureIncomplete(String tests) {
    return 'Compila tutte le letture di questi test, o nessuna: $tests.';
  }

  @override
  String get measureUse => 'Usa';

  @override
  String get measureForget => 'Dimentica';

  @override
  String get errNotStretched =>
      'La striscia deve allungarsi sotto almeno un peso.';

  @override
  String errFitted(String value, String min, String max) {
    return 'Queste letture danno $value, fuori da ciò che un tessuto può essere ($min–$max): controllale.';
  }

  @override
  String get errBiasTooStiff =>
      'La striscia in sbieco si allunga meno di quanto il drittofilo consenta: controlla le sue letture.';

  @override
  String get errTooLimp =>
      'La striscia pende come se fosse floscia: spingila meno oltre il bordo.';

  @override
  String get poseTitle => 'Posa';

  @override
  String get poseMenu => 'Posa…';

  @override
  String get poseSubtitle =>
      'Piega le articolazioni dell\'avatar con i cursori. La vista 3D segue mentre trascini; rilasciando un cursore la posa viene impostata.';

  @override
  String get poseNote =>
      'Una posa sostituisce qualsiasi movimento. Scegli un movimento nel menu della vista 3D per rimettere in moto l\'avatar; «Fermo» mantiene la posa.';

  @override
  String get posePresets => 'Pose';

  @override
  String get poseStanding => 'In piedi';

  @override
  String get poseArmsDown => 'Braccia lungo i fianchi';

  @override
  String get poseKneeLeft => 'Ginocchio sinistro piegato';

  @override
  String get poseKneeRight => 'Ginocchio destro piegato';

  @override
  String get poseSitting => 'Seduto';

  @override
  String get poseReset => 'Reimposta la posa';

  @override
  String get poseMirror => 'Specchia sinistra e destra';

  @override
  String get poseResting => 'A riposo';

  @override
  String get poseCustom => 'In posa';

  @override
  String get poseGroupLeftLeg => 'Gamba sinistra';

  @override
  String get poseGroupRightLeg => 'Gamba destra';

  @override
  String get poseGroupSpine => 'Colonna';

  @override
  String get poseGroupLeftArm => 'Braccio sinistro';

  @override
  String get poseGroupRightArm => 'Braccio destro';

  @override
  String get poseGroupNeck => 'Collo';

  @override
  String get poseHipFlex => 'Coscia avanti';

  @override
  String get poseHipAbduct => 'Gamba in fuori';

  @override
  String get poseHipRotate => 'Rotazione della gamba';

  @override
  String get poseKnee => 'Ginocchio';

  @override
  String get poseAnkle => 'Caviglia';

  @override
  String get poseSpineBend => 'Piega avanti';

  @override
  String get poseSpineSide => 'Inclina a sinistra';

  @override
  String get poseSpineTwist => 'Ruota a sinistra';

  @override
  String get poseShoulderRaise => 'Braccio di lato';

  @override
  String get poseShoulderForward => 'Braccio avanti';

  @override
  String get poseElbow => 'Gomito';

  @override
  String get poseNeckFlex => 'Testa avanti';
}
