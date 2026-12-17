// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class LZh extends L {
  LZh([String locale = 'zh']) : super(locale);

  @override
  String get languageTooltip => '语言';

  @override
  String get themeLight => '浅色主题';

  @override
  String get themeDark => '深色主题';

  @override
  String get cancel => '取消';

  @override
  String get create => '创建';

  @override
  String get save => '保存';

  @override
  String get apply => '应用';

  @override
  String get delete => '删除';

  @override
  String get next => '下一步';

  @override
  String get skip => '跳过';

  @override
  String get start => '开始';

  @override
  String get gotIt => '知道了';

  @override
  String get cm => 'cm';

  @override
  String get keyCtrl => 'Ctrl';

  @override
  String get keyAlt => 'Alt';

  @override
  String get keyShift => 'Shift';

  @override
  String get keyDelete => 'Delete';

  @override
  String get startTitle => '你想制作什么？';

  @override
  String get templateTShirt => 'T恤';

  @override
  String get templateTShirtBlurb => '前片、后片和短袖，汗布面料。';

  @override
  String get templateShirt => '衬衫';

  @override
  String get templateShirtBlurb => '长袖带袖克夫，立领。';

  @override
  String get templateTrousers => '长裤';

  @override
  String get templateTrousersBlurb => '直筒裤腿，从腰到脚踝。';

  @override
  String get templateHoodie => '连帽衫';

  @override
  String get templateHoodieBlurb => '汗布，长袖，带帽，袖口和下摆抽褶。';

  @override
  String get templateJoggers => '束脚运动裤';

  @override
  String get templateJoggersBlurb => '汗布，套穿式：松紧腰，松紧裤脚。';

  @override
  String get templateLeggings => '打底裤';

  @override
  String get templateLeggingsBlurb => '汗布，贴身裁剪：沿腿部拉伸，长至脚踝。';

  @override
  String get templateDress => '连衣裙';

  @override
  String get templateDressBlurb => '无袖，略收身，及膝。';

  @override
  String get templateStraightSkirt => '直筒裙';

  @override
  String get templateStraightSkirtBlurb => '臀部贴合，从腰到膝。';

  @override
  String get templateALineSkirt => 'A字裙';

  @override
  String get templateALineSkirtBlurb => '从臀部到下摆微微张开。';

  @override
  String get templateCircleSkirt => '圆裙';

  @override
  String get templateCircleSkirtBlurb => '两个半圆接腰头，自然垂成褶。';

  @override
  String get templateToteBag => '托特包';

  @override
  String get templateToteBagBlurb => '两个衣片、四条缝合线：最简单的入门。';

  @override
  String get sectionNew => '新建';

  @override
  String get openFromDisk => '打开…';

  @override
  String get open => '打开';

  @override
  String allProjectsCount(int count) {
    return '所有项目（$count）';
  }

  @override
  String get projectsFolder => '项目文件夹';

  @override
  String get importProject => '导入项目…';

  @override
  String get importProjectTip => '添加别人发给你的 Rustle3D 项目文件（.r3dz）';

  @override
  String get projectFiles => 'Rustle3D 项目（.r3dz）';

  @override
  String get projectOptions => '项目选项';

  @override
  String get renameProject => '重命名…';

  @override
  String get exportProject => '导出为 .r3dz…';

  @override
  String get deleteProject => '删除…';

  @override
  String get renameProjectTitle => '重命名项目';

  @override
  String get rename => '重命名';

  @override
  String deleteProjectTitle(String name) {
    return '删除“$name”？';
  }

  @override
  String get deleteProjectBody =>
      '项目文件夹及其中的所有内容（纸样、人体、导出文件）都将从这台电脑上删除。此操作无法撤销。';

  @override
  String get deleteProjectConfirm => '我了解此项目将被永久删除';

  @override
  String projectDeleted(String name) {
    return '已删除“$name”。';
  }

  @override
  String projectExported(String name, String file) {
    return '已将“$name”导出到 $file。';
  }

  @override
  String appVersion(String version) {
    return '版本 $version';
  }

  @override
  String get updatesLink => '更新与新闻：app.rustle3d.com';

  @override
  String get supportLink => '支持 Rustle3D';

  @override
  String get supportTitle => 'Rustle3D 免费且开源';

  @override
  String get supportText => '如果它对你有用，捐款可以帮助支付它的开销：托管、测试硬件和开发时间。无论如何，一切都保持免费。';

  @override
  String get supportDonate => '捐款';

  @override
  String get supportLater => '以后再说';

  @override
  String get supportTurnOff => '不再显示';

  @override
  String updateTitle(String version) {
    return 'Rustle3D $version 已发布';
  }

  @override
  String get updateText => '从 app.rustle3d.com 下载并覆盖安装此版本：你的项目会保留。';

  @override
  String get updateDownload => '下载';

  @override
  String get updateSkip => '跳过此版本';

  @override
  String get updatesTitle => '更新';

  @override
  String get updateAuto => '每天检查一次更新';

  @override
  String get updateAutoHint =>
      '应用会向 app.rustle3d.com 查询最新版本号，只发送自身版本和系统信息。它绝不会自行下载或安装任何东西。';

  @override
  String get updateCheckNow => '立即检查';

  @override
  String get updateLatest => '已是最新版本。';

  @override
  String get updateFailed => '无法连接 app.rustle3d.com。请检查网络连接后重试。';

  @override
  String get updateCheck => '检查更新';

  @override
  String cannotOpen(String target) {
    return '无法打开 $target。';
  }

  @override
  String get blankProject => '空白项目';

  @override
  String get blankProjectBlurb => '自己绘制衣片。';

  @override
  String get untitled => '未命名';

  @override
  String get recent => '最近';

  @override
  String get recentEmpty => '你的项目会显示在这里，并在工作时自动保存到文档文件夹下的 Rustle3D 中。';

  @override
  String get agoJustNow => '刚刚';

  @override
  String agoMinutes(int count) {
    return '$count分钟前';
  }

  @override
  String agoHours(int count) {
    return '$count小时前';
  }

  @override
  String get agoYesterday => '昨天';

  @override
  String agoDays(int count) {
    return '$count天前';
  }

  @override
  String newGarmentTitle(String garment) {
    return '新建：$garment';
  }

  @override
  String get fieldName => '名称';

  @override
  String get fieldBody => '人体';

  @override
  String sizeMustBeNumber(String size, String unit) {
    return '$size必须是数字（单位：$unit）。';
  }

  @override
  String sizeMustBePositive(String size, String unit) {
    return '$size必须是正数（单位：$unit）。';
  }

  @override
  String get sizeChest => '胸围';

  @override
  String get sizeChestHint => '绕胸部最丰满处一周';

  @override
  String get sizeWaist => '腰围';

  @override
  String get sizeWaistHint => '绕最细处一周';

  @override
  String get sizeHips => '臀围';

  @override
  String get sizeHipsHint => '绕最丰满处一周';

  @override
  String get sizeLength => '长度';

  @override
  String get sizeLengthHint => '上衣为颈至下摆，裙子为腰至下摆，包为包的高度';

  @override
  String get sizeSleeve => '袖长';

  @override
  String get sizeSleeveHint => '从肩顶量起';

  @override
  String get sizeWidth => '宽度';

  @override
  String get sizeWidthHint => '包的横向宽度';

  @override
  String get sizeEase => '松量';

  @override
  String get sizeEaseHint => '在人体尺寸上增加的余量；小于 0 时裁得比人体小，穿着时拉伸贴身';

  @override
  String get pieceFront => '前片';

  @override
  String get pieceBack => '后片';

  @override
  String get pieceBackLeft => '左后片';

  @override
  String get pieceBackRight => '右后片';

  @override
  String get pieceSleeveLeft => '左袖';

  @override
  String get pieceSleeveRight => '右袖';

  @override
  String pieceNew(int number) {
    return '衣片$number';
  }

  @override
  String pieceMirror(String name) {
    return '$name（镜像）';
  }

  @override
  String get body => '人体';

  @override
  String get bodySubtitle => '3D 人体会按这些尺寸调整。先选一个尺码，再进行微调。';

  @override
  String get bodyPreset => '预设';

  @override
  String presetWomen(String size) {
    return '女装 $size';
  }

  @override
  String presetMen(String size) {
    return '男装 $size';
  }

  @override
  String get bodyFeminine => '女性体型';

  @override
  String get bodyMasculine => '男性体型';

  @override
  String get measHeight => '身高';

  @override
  String get measBust => '胸围';

  @override
  String measBetween(String measure, String min, String max, String unit) {
    return '$measure必须在 $min 到 $max $unit之间。';
  }

  @override
  String get presetName => '预设名称';

  @override
  String get saveAsPreset => '存为预设';

  @override
  String get deletePreset => '删除预设';

  @override
  String fittedBody(String height, String bust, String waist, String hips) {
    return '调整后的人体：身高 $height · 胸围 $bust · 腰围 $waist · 臀围 $hips';
  }

  @override
  String get bodyMore => '更多尺寸';

  @override
  String get bodyMoreHint => '在你自行输入之前，根据上面四项估算。';

  @override
  String get bodyTorso => '躯干';

  @override
  String get bodyArms => '手臂';

  @override
  String get bodyLegs => '腿部';

  @override
  String get measEstimated => '估算';

  @override
  String get measReset => '恢复估算值';

  @override
  String get measNeck => '颈围';

  @override
  String get measNeckHint => '绕颈根一周';

  @override
  String get measShoulderWidth => '肩宽';

  @override
  String get measShoulderWidthHint => '经后背水平测量，从一侧肩端点到另一侧肩端点';

  @override
  String get measShoulderLength => '小肩宽';

  @override
  String get measShoulderLengthHint => '从颈侧点到肩端点';

  @override
  String get measUnderbust => '下胸围';

  @override
  String get measUnderbustHint => '紧贴乳房下方绕胸一周';

  @override
  String get measBackWaistLength => '背长';

  @override
  String get measBackWaistLengthHint => '从后颈点沿脊柱向下到腰';

  @override
  String get measFrontWaistLength => '前腰节长';

  @override
  String get measFrontWaistLengthHint => '从颈侧点经胸高点到腰';

  @override
  String get measWaistHeight => '腰高';

  @override
  String get measWaistHeightHint => '从腰向下到地面';

  @override
  String get measHipHeight => '臀高';

  @override
  String get measHipHeightHint => '从臀部最丰满处向下到地面';

  @override
  String get measCrotchDepth => '上裆长';

  @override
  String get measCrotchDepthHint => '从腰向下到裆底（坐姿：到椅面）';

  @override
  String get measArmLength => '臂长';

  @override
  String get measArmLengthHint => '从肩端点经弯曲的肘部到腕骨';

  @override
  String get measUpperArm => '上臂围';

  @override
  String get measUpperArmHint => '绕上臂最粗处一周';

  @override
  String get measWrist => '腕围';

  @override
  String get measWristHint => '绕手腕一周';

  @override
  String get measInsideLeg => '下裆长';

  @override
  String get measInsideLegHint => '从裆底沿腿内侧向下到地面';

  @override
  String get measThigh => '大腿围';

  @override
  String get measThighHint => '绕大腿最粗处一周，紧贴裆底下方';

  @override
  String get measKnee => '膝围';

  @override
  String get measKneeHint => '绕膝盖一周';

  @override
  String get measAnkle => '踝围';

  @override
  String get measAnkleHint => '紧贴踝骨上方';

  @override
  String measAvatarReaches(String value) {
    return '虚拟人体此处为 $value：无法再调整。';
  }

  @override
  String get bodyAppearance => '外观';

  @override
  String get bodyAppearanceHint => '选择一种肤色即可为身体添加头发和内衣：灰色人台没有这些。';

  @override
  String get bodySkin => '肤色';

  @override
  String get skinMannequin => '人台';

  @override
  String get skinLight => '浅';

  @override
  String get skinMedium => '中等';

  @override
  String get skinTan => '小麦色';

  @override
  String get skinBrown => '棕';

  @override
  String get skinDark => '深';

  @override
  String get bodyHair => '头发';

  @override
  String get bodyFace => '脸型';

  @override
  String faceName(int n) {
    return '脸型 $n';
  }

  @override
  String get hairNone => '无';

  @override
  String hairBob(int n) {
    return '波波头 $n';
  }

  @override
  String hairLong(int n) {
    return '长发 $n';
  }

  @override
  String hairShort(int n) {
    return '短发 $n';
  }

  @override
  String hairTied(int n) {
    return '盘发 $n';
  }

  @override
  String get hairGroupShort => '短发';

  @override
  String get hairGroupBob => '波波头';

  @override
  String get hairGroupLong => '长发';

  @override
  String get hairGroupTied => '盘发';

  @override
  String get hairBlack => '黑色';

  @override
  String get hairDarkBrown => '深棕色';

  @override
  String get hairBrown => '棕色';

  @override
  String get hairAuburn => '赤褐色';

  @override
  String get hairBlonde => '金色';

  @override
  String get hairGrey => '灰色';

  @override
  String get bodyUnderwear => '内衣';

  @override
  String get underwearTop => '上装';

  @override
  String get underwearBottom => '下装';

  @override
  String get underwearAuto => '按身体';

  @override
  String get underwearNone => '无';

  @override
  String get underwearBra => '文胸';

  @override
  String get underwearBriefs => '三角内裤';

  @override
  String get underwearBoxers => '平角内裤';

  @override
  String get underwearCharcoal => '炭灰色';

  @override
  String get underwearBlack => '黑色';

  @override
  String get underwearWhite => '白色';

  @override
  String get underwearBeige => '米色';

  @override
  String get underwearNavy => '藏青色';

  @override
  String get underwearRose => '玫瑰色';

  @override
  String get underwearShow => '显示内衣';

  @override
  String get underwearHide => '隐藏内衣';

  @override
  String get bodyCup => '罩杯';

  @override
  String bodyCupHint(String length) {
    return '胸围 − 下胸围：$length';
  }

  @override
  String get allProjects => '所有项目';

  @override
  String get export => '导出';

  @override
  String get importPattern => '导入';

  @override
  String get importTip =>
      '导入在其他软件中绘制的纸样（DXF-AAMA、DXF、SVG、PDF、Seamly2D、Valentina 或 GarmentCode），或 Seamly2D、Valentina 尺寸文件';

  @override
  String importUnsupported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 种制版步骤暂不支持：使用它们的衣片已被略过。',
      one: '有 1 种制版步骤暂不支持：使用它的衣片已被略过。',
    );
    return '$_temp0';
  }

  @override
  String get measurementsImported => '虚拟人体已采用文件中的尺寸。';

  @override
  String garmentSource(String file) {
    return '由 $file 制版';
  }

  @override
  String get garmentRedraft => '按虚拟人体重新制版';

  @override
  String get garmentRedraftTip => '用虚拟人体的尺寸重新运行纸样；你对衣片的修改会保留';

  @override
  String get busyRedraft => '正在重新制版';

  @override
  String get importFiles => '纸样';

  @override
  String imported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已导入 $count 个衣片',
      one: '已导入 1 个衣片',
    );
    return '$_temp0。';
  }

  @override
  String importIgnored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 个图形不属于任何衣片。',
      one: '有 1 个图形不属于任何衣片。',
    );
    return '$_temp0';
  }

  @override
  String get importUnitsTitle => '此文件使用什么单位绘制？';

  @override
  String get importUnitsBody => '文件未注明比例，衣片尺寸可能不对。请选择绘制时使用的单位，或保持原样。';

  @override
  String get importKeep => '保持原样';

  @override
  String get unitMm => '毫米';

  @override
  String get unitCm => '厘米';

  @override
  String get unitIn => '英寸';

  @override
  String get unitPt => '点（1/72 英寸）';

  @override
  String get unitPx => '像素（1/96 英寸）';

  @override
  String get agents => '智能体';

  @override
  String get agentsWaiting => '智能体：等待中';

  @override
  String get agentConnected => '智能体已连接';

  @override
  String get agentsTip => 'AI 智能体：让它实时编辑此项目';

  @override
  String get allowAgents => '允许 AI 智能体';

  @override
  String get agentsTitle => '连接 AI 智能体';

  @override
  String get agentsIntro =>
      'AI 智能体（能调用工具的助手）可以实时编辑此项目：绘制衣片、缝合、悬垂、查看结果。它通过 MCP 与 Rustle3D 通信；以下步骤只需一分钟，设置一次即可。';

  @override
  String get agentsStepAllow => '允许智能体接入';

  @override
  String get agentsStepAdd => '将 Rustle3D 添加到你的智能体';

  @override
  String get agentsAddHint =>
      '将此服务器添加到智能体的 MCP 服务器中，然后重启智能体。它会启动随应用安装的命令行工具 r3d。';

  @override
  String get agentsJsonHint =>
      '大多数桌面助手会从其 MCP 设置文件中读取此内容；请将其合并到文件的 \"mcpServers\" 中。';

  @override
  String get agentsExtensionHint =>
      '适用于 Claude Desktop 及其他支持安装 MCP 扩展包（.mcpb）的助手的扩展文件：保存后打开它，或将其拖入助手的“设置 > 扩展”。它从应用的安装位置运行 r3d，因此更新后仍可使用；如果你移动了应用，请重新保存。';

  @override
  String get agentsSaveExtension => '保存 rustle3d.mcpb…';

  @override
  String agentsExtensionSaved(String path) {
    return '已保存：$path。打开它即可安装到你的助手。';
  }

  @override
  String get agentsCopy => '复制';

  @override
  String get agentsNoR3d =>
      '在应用旁边未找到 r3d（是从源码构建的吗？）：用 cargo build -p r3d-cli 构建它，并用其完整路径替换 r3d。';

  @override
  String get agentsStepAsk => '向智能体提出要求';

  @override
  String get agentsAskHint =>
      '例如：“查看我在 Rustle3D 中的项目，把袖子加长 3 cm。”每次修改都会立即显示在这里，并可撤销。';

  @override
  String get agentsStateOff => '未允许智能体';

  @override
  String get agentsStateWaiting => '正在等待智能体…';

  @override
  String get agentSimulating => '智能体正在模拟服装';

  @override
  String get agentPhoto => '智能体正在拍摄照片';

  @override
  String get agentLooking => '智能体正在查看服装';

  @override
  String get agentExporting => '智能体正在导出';

  @override
  String get agentWorking => '智能体正在工作';

  @override
  String get disconnectAgent => '断开智能体';

  @override
  String get exportSvg => 'SVG（1:1）';

  @override
  String get exportSectionShare => '分享纸样';

  @override
  String get exportSectionPattern => '打印或裁剪';

  @override
  String get exportSection3d => '3D 服装';

  @override
  String get exportSectionProduction => '生产';

  @override
  String get exportPatternFile => 'Rustle3D 纸样（.r3dp）…';

  @override
  String get exportPatternFileTitle => '导出为 Rustle3D 纸样';

  @override
  String get exportPatternFileGarment => '服装';

  @override
  String get exportPdfA4 => 'PDF（A4 分页）';

  @override
  String get exportPdfSingle => 'PDF（单页）';

  @override
  String get exportDxf => 'DXF-AAMA（制版软件）';

  @override
  String exported(String file) {
    return '已导出 $file。';
  }

  @override
  String get learn => '学习';

  @override
  String get undoTip => '撤销  ⌘Z';

  @override
  String get redoTip => '重做  ⇧⌘Z';

  @override
  String get tourPatternTitle => '你的纸样';

  @override
  String get tourPatternText => '按实际尺寸显示的平面衣片。拖动角点或边可改变形状；按 **R** 添加衣片。';

  @override
  String get tourGarmentTitle => '穿在人体上的服装';

  @override
  String get tourGarmentText => '**模拟**让它悬垂。拖动可旋转视图；**⇧-拖动**下摆或缝合线可在这里直接修改纸样。';

  @override
  String get tourHelpTitle => '随时获取帮助';

  @override
  String get tourHelpText => '**学习**提供简短教程并指出功能位置；**人体**用于修改尺寸。**⌘Z** 可撤销任何操作。';

  @override
  String get toolSelect => '选择';

  @override
  String get toolSelectHint =>
      '单击衣片；拖动可移动，拖动边框角点可缩放，拖动上方的圆形手柄可旋转（⇧：以 15° 为步长，或等比缩放）；拖动角点或边可改变形状';

  @override
  String get toolRectangle => '矩形';

  @override
  String get toolRectangleHint => '添加矩形衣片';

  @override
  String get toolLine => '直线';

  @override
  String get toolLineHint => '绘制直边衣片：单击各角点，从最后一个点拖动画圆弧';

  @override
  String get toolCurve => '曲线';

  @override
  String get toolCurveHint => '绘制衣片：单击添加角点，拖动添加平滑点';

  @override
  String get toolEditCurve => '编辑曲线';

  @override
  String get toolEditCurveHint => '弯曲边、拉直边或在边上添加点';

  @override
  String get toolBend => '弯曲';

  @override
  String get toolBendHint => '单击一条边，然后拖动其手柄使其弯曲';

  @override
  String get toolStraighten => '拉直';

  @override
  String get toolStraightenHint => '单击曲线边使其变直';

  @override
  String get toolAddPoint => '添加点';

  @override
  String get toolAddPointHint => '在边上单击要添加点的位置';

  @override
  String get toolCut => '剪开';

  @override
  String get toolCutHint => '在衣片上画一条线：它会变成缝合在一起的两个衣片';

  @override
  String get toolDraw => '绘制';

  @override
  String get toolDrawHint => '在纸样或 3D 服装上拖过衣片：线条会添加到纸样上';

  @override
  String get toolNotch => '剪口';

  @override
  String get toolNotchHint => '在边上单击要放剪口的位置';

  @override
  String get toolSew => '缝合';

  @override
  String get toolSewHint => '在纸样上单击两条边或线；沿某条边拖动可只缝合其中一段';

  @override
  String get viewPattern => '纸样';

  @override
  String get view3d => '3D';

  @override
  String get hintLine =>
      '直线：单击各角点，从最后一个点拖动画圆弧 · Tab：精确长度 · Backspace：撤回一个点 · 第一个点或 Enter：闭合';

  @override
  String get hintCurve =>
      '曲线：单击添加角点，拖动添加平滑点 · Tab：精确长度 · Backspace：撤回一个点 · 第一个点或 Enter：闭合';

  @override
  String get snapClose => '闭合';

  @override
  String get nextPointLength => '长度';

  @override
  String get nextPointAngle => '角度';

  @override
  String get hintBend => '弯曲：单击一条边，然后拖动其手柄 · V 退出';

  @override
  String get hintStraighten => '拉直：单击一条曲线边 · V 退出';

  @override
  String get hintAddPoint => '添加点：在边上单击要添加点的位置 · V 退出';

  @override
  String get hintCut => '剪开：在衣片上单击画线，拖动画曲线，从外侧到外侧；Enter 剪开 · Esc 取消 · V 退出';

  @override
  String get hintNotch => '剪口：在边上单击要放剪口的位置 · V 退出';

  @override
  String get toastPieceAdded => '已添加衣片。';

  @override
  String get toastNotchAdded => '已添加剪口。';

  @override
  String get toastCut => '已剪成两个衣片，并缝合在一起。';

  @override
  String get toastPointAdded => '已添加点。';

  @override
  String get distance => '距离';

  @override
  String get pointPicked => '已选中角点。⌘-单击另一个角点可测量两者间的距离。';

  @override
  String get pointsPicked => '两个角点之间。第二个角点沿直线移动。';

  @override
  String get straighten => '拉直';

  @override
  String get hintSewFirst =>
      '缝合：单击一条边或线，或沿其拖动以缝合一段 · ⌘-单击相连的多条边可将其作为一侧缝合 · V 退出';

  @override
  String get hintSewSecond => '缝合：现在选择要缝合到的一侧：单击它，沿其一段拖动，或 ⌘-单击多条边 · Esc 重新开始';

  @override
  String get hintSewRun => '缝合：⌘-单击后续的边，然后单击最后一条或按 Enter · Esc 重新开始';

  @override
  String get hintDraw => '绘制：在 3D 服装上拖动；线条会添加到纸样上 · V 退出';

  @override
  String get hintIdle =>
      '纸样：拖动角点或边，单击边查看长度 · 3D：拖动以拉扯布料 · ⇧-拖动下摆或缝合线 · ⌘-拖动以移动衣片 · ⌥-单击以固定';

  @override
  String get hintSelection => '在检查器中调整所选对象 · ⌫ 删除 · ⌘Z 撤销';

  @override
  String statsSim(int points, String backend, String stepMs, String time) {
    return '布料 $points 个点 · $backend 每步 $stepMs ms · $time s · ';
  }

  @override
  String statsRender(String boardMs, String garmentMs, String fps) {
    return 'Rust 渲染 · 纸样 $boardMs ms · 3D $garmentMs ms · $fps fps';
  }

  @override
  String get toastSewn => '已缝合。如果看起来扭转了，可在检查器中翻转。';

  @override
  String get toastPinned => '已固定。可在检查器中移除。';

  @override
  String get toastLineAdded => '已在纸样上添加线条。';

  @override
  String deleteTitle(String name) {
    return '删除“$name”？';
  }

  @override
  String get deleteUndo => '可用 ⌘Z 撤销。';

  @override
  String get camFront => '正面';

  @override
  String get camSide => '侧面';

  @override
  String get camBack => '背面';

  @override
  String get camFrontTip => '正面视图  1';

  @override
  String get camSideTip => '侧面视图  2';

  @override
  String get camBackTip => '背面视图  3';

  @override
  String get camThreeQuarterTip => '四分之三视图  4';

  @override
  String get simulate => '模拟';

  @override
  String get pause => '暂停';

  @override
  String get simulateTip => '悬垂服装  Space';

  @override
  String get pauseTip => '暂停  Space';

  @override
  String get restartTip => '从纸样重新开始';

  @override
  String get untangleTip => '解开缠绕：释放自身穿插的布料';

  @override
  String get motionTip => '让虚拟人体动起来';

  @override
  String get motionStill => '静止';

  @override
  String get motionWalk => '行走';

  @override
  String get motionIdle => '放松站立';

  @override
  String get motionTurn => '转身';

  @override
  String get motionRaiseArms => '抬起双臂';

  @override
  String get maximizeViewTip => '占用两个视图的空间  M';

  @override
  String get restoreViewsTip => '重新显示两个视图  M';

  @override
  String get frameBodyTip => '重新对准人体';

  @override
  String get fitBoardTip => '显示所有衣片';

  @override
  String get arrangeBoardTip => '排列衣片';

  @override
  String get showSeamNumbersTip => '显示缝线编号';

  @override
  String get hideSeamNumbersTip => '隐藏缝线编号';

  @override
  String get garmentFold => '收起';

  @override
  String get garmentUnfold => '展开';

  @override
  String get arrangeSquare => '排成正方形';

  @override
  String get arrangeWindow => '按窗口形状排列';

  @override
  String get arrangeA4Portrait => '按 A4 纸形状排列，纵向';

  @override
  String get arrangeA4Landscape => '按 A4 纸形状排列，横向';

  @override
  String get inspector => '检查器';

  @override
  String get selectPanel => '选择衣片';

  @override
  String selectPanelHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个衣片',
      one: '1 个衣片',
    );
    return '在纸样或服装上单击一个衣片，即可在这里调整。此项目中有 $_temp0。';
  }

  @override
  String get arrange => '围绕人体排列';

  @override
  String get arrangeHint => '按缝合顺序将所有衣片排列在人体周围，位于腰部高度。';

  @override
  String get pins => '固定针';

  @override
  String get pinsEmpty => '在 3D 中 ⌥-单击布料可将其固定在原位。';

  @override
  String get pinsAdd => '在 3D 中 ⌥-单击布料可添加固定针。';

  @override
  String get removePin => '移除此固定针';

  @override
  String get wholeGarment => '整件服装';

  @override
  String piecesSelected(int count) {
    return '已选择 $count 个衣片。在纸样上单击单个衣片即可编辑。';
  }

  @override
  String get piece => '衣片';

  @override
  String get renamePiece => '重命名衣片（或双击其名称）';

  @override
  String get renamePieceOk => '重命名（Enter）';

  @override
  String get mirrorCopy => '镜像副本——跟随其源衣片';

  @override
  String get unlink => '取消链接';

  @override
  String get area => '面积';

  @override
  String get perimeter => '周长';

  @override
  String get seamAllowance => '缝份';

  @override
  String get grainline => '布纹线';

  @override
  String get mirror => '镜像';

  @override
  String get onTheBody => '在人体上';

  @override
  String get notSimulated => '尚未模拟：放置后即可在 3D 中查看。';

  @override
  String get placeOnBody => '放到人体上';

  @override
  String get aroundBody => '躯干';

  @override
  String get aroundLeftArm => '左臂';

  @override
  String get aroundRightArm => '右臂';

  @override
  String get aroundLeftLeg => '左腿';

  @override
  String get aroundRightLeg => '右腿';

  @override
  String get aroundFlat => '平铺';

  @override
  String get aroundAngle => '环绕角度（0 = 正面）';

  @override
  String get aroundArmAngle => '绕臂角度（0 = 外侧）';

  @override
  String get topHeight => '顶部高度';

  @override
  String get fabric => '面料';

  @override
  String get garments => '服装';

  @override
  String get garmentsHint => '由内向外排列：每件服装都穿在列表中其上方服装的外面。';

  @override
  String get garmentNextToBody => '贴身穿着';

  @override
  String get garmentOver => '穿在上一件外面';

  @override
  String get garmentMoveIn => '穿在里面';

  @override
  String get garmentMoveOut => '穿在外面';

  @override
  String get garmentTakeOut => '移出悬垂';

  @override
  String get garmentPutBack => '重新参与悬垂';

  @override
  String get garmentHide3d => '在 3D 视图中隐藏';

  @override
  String get garmentShow3d => '在 3D 视图中显示';

  @override
  String get garmentOutOfDrape => '不参与悬垂';

  @override
  String get garmentRemove => '删除服装及其衣片';

  @override
  String get addGarment => '添加服装';

  @override
  String garmentNewName(int number) {
    return '服装$number';
  }

  @override
  String get pieceGarment => '服装';

  @override
  String get fabricCotton => '棉布';

  @override
  String get fabricCottonBlurb => '挺括透气';

  @override
  String get fabricDenim => '牛仔布';

  @override
  String get fabricDenimBlurb => '厚重，挺括有型';

  @override
  String get fabricJersey => '汗布';

  @override
  String get fabricJerseyBlurb => '有弹性的针织布';

  @override
  String get fabricSilk => '丝绸';

  @override
  String get fabricSilkBlurb => '轻盈飘逸';

  @override
  String get fabricWool => '羊毛';

  @override
  String get fabricWoolBlurb => '柔软有骨感';

  @override
  String get fabricTulle => '薄纱';

  @override
  String get fabricTulleBlurb => '轻盈透明的网纱';

  @override
  String get fabricOrganza => '欧根纱';

  @override
  String get fabricOrganzaBlurb => '透明挺括';

  @override
  String edgeLength(String length) {
    return '边 · $length';
  }

  @override
  String get edgeOpen => '开放边（下摆或开口）。在 3D 中 ⇧-拖动可加长服装。';

  @override
  String get edgeLengthLabel => '长度';

  @override
  String edgeSewn(String piece, String mismatch) {
    return '缝合到$piece · 相差 $mismatch。长度会在两侧同时改变。在 3D 中 ⇧-拖动可收窄。';
  }

  @override
  String get matchOtherSide => '使另一侧等长';

  @override
  String get gathered => '抽褶';

  @override
  String gatheredHint(String ratio) {
    return '较长一侧均匀抽褶到较短一侧上（$ratio : 1）。';
  }

  @override
  String get flipSeam => '翻转缝合线';

  @override
  String get unpick => '拆线';

  @override
  String changeTakenIn(String amount) {
    return '收窄 $amount';
  }

  @override
  String changeLetOut(String amount) {
    return '放宽 $amount';
  }

  @override
  String changeLonger(String amount) {
    return '加长 $amount';
  }

  @override
  String changeMoved(String amount) {
    return '移动 $amount';
  }

  @override
  String changeShorter(String amount) {
    return '缩短 $amount';
  }

  @override
  String get learnIntro => '简短教程。“演示给我看”会指出操作位置；不会修改你的项目。';

  @override
  String get showMe => '演示给我看';

  @override
  String get learnDrape => '悬垂服装';

  @override
  String get learnDrapeHow => '按**模拟**（**Space**）：衣片会闭合缝合线并落到人体上。';

  @override
  String get learnFabric => '换一种面料';

  @override
  String get learnFabricHow => '在未选择任何对象时，在**面料**下选择一个布样。面料会改变服装的垂感。';

  @override
  String get learnLength => '修改长度';

  @override
  String get learnLengthHow =>
      '单击一条边（侧缝用于加长，下摆用于加宽），然后输入其**长度**或拖动滑块。也可以按住 **⇧** 在服装上拖动下摆。';

  @override
  String get learnFit => '收窄缝合线';

  @override
  String get learnFitHow => '按住 **⇧** 在服装上拖动缝合线：向人体方向为收窄，远离为放宽。';

  @override
  String get learnSew => '缝合两个衣片';

  @override
  String get learnSewHow => '使用**缝合**（**S**），在纸样上单击一条边，再单击要缝合到的边。';

  @override
  String get learnDraw => '绘制分割线';

  @override
  String get learnDrawHow => '使用**绘制**（**D**），在 3D 服装上拖动：线条会落在纸样上。';

  @override
  String get learnMove => '围绕人体移动衣片';

  @override
  String get learnMoveHow => '按住 **⌘** 在服装上拖动衣片，或在检查器中设置。';

  @override
  String get learnPin => '拉扯并固定布料';

  @override
  String get learnPinHow => '在 3D 中拖动布料可拉扯它。**⌥-单击**可将其固定在当前位置。';

  @override
  String get learnLook => '转动视角';

  @override
  String get learnLookHow =>
      '拖动可绕人体旋转；滚动或双指捏合可缩放。按键 **1**–**4**：正面、侧面、背面、四分之三。';

  @override
  String get learnBody => '换一个人体';

  @override
  String get learnBodyHow => '打开**人体**：选择尺码或输入尺寸，服装就会悬垂在新人体上。';

  @override
  String get learnDrapeStop => '模拟';

  @override
  String get learnDrapeStopText =>
      '按**模拟**（**Space**）悬垂服装，再按一次暂停。旁边的箭头可从纸样重新开始。';

  @override
  String get learnFabricStop => '面料';

  @override
  String get learnFabricStopText =>
      '未选择任何对象时，右侧面板显示服装：在**面料**下选择一个布样。悬垂效果随之改变。';

  @override
  String get learnPickEdge => '选择一条边';

  @override
  String get learnPickEdgeText => '在纸样或服装上单击一条边。';

  @override
  String get learnEdgeLength => '它的长度';

  @override
  String get learnEdgeLengthText =>
      '输入新的**长度**并按 **Enter**，或拖动滑块。已缝合边的另一侧会随之改变，缝合线保持对齐。';

  @override
  String get learnDragHem => '或者拖动它';

  @override
  String get learnDragHemText => '按住 **⇧** 在服装上拖动下摆：向下加长，向上缩短。';

  @override
  String get learnDragSeam => '或者拖动它';

  @override
  String get learnDragSeamText =>
      '按住 **⇧** 在服装上拖动缝合线：向人体方向为收窄，远离为放宽。靠近一端时，只有那一端移动。';

  @override
  String get learnSewTool => '缝合工具';

  @override
  String get learnSewToolText => '在这里选择**缝合**，或按 **S**。';

  @override
  String get learnTwoEdges => '单击两条边';

  @override
  String get learnTwoEdgesText => '单击一条边，再单击要缝合到的边。对应的箭头表示两者如何连接。';

  @override
  String get learnDrawTool => '绘制工具';

  @override
  String get learnDrawToolText => '在这里选择**绘制**，或按 **D**。';

  @override
  String get learnDrawAcross => '在服装上拖动';

  @override
  String get learnDrawAcrossText => '线条会落在纸样上，可用于育克或口袋。';

  @override
  String get learnDragPiece => '拖动衣片';

  @override
  String get learnDragPieceText => '按住 **⌘** 拖动衣片：左右拖动使其绕人体旋转，上下拖动改变其高度。';

  @override
  String get learnSetPlacement => '或在这里设置';

  @override
  String get learnSetPlacementText => '选择衣片：**在人体上**中有相同的设置，可直接输入数值。';

  @override
  String get learnPullPin => '拉扯并固定';

  @override
  String get learnPullPinText => '拖动布料可拉扯它。**⌥-单击**可将其固定在当前位置。';

  @override
  String get learnYourPins => '你的固定针';

  @override
  String get learnYourPinsText => '未选择任何对象时，固定针列在**固定针**下；**×** 可移除。';

  @override
  String get learnViews => '视图';

  @override
  String get learnViewsText => '**正面**、**侧面**、**背面**和 **¾**，或按键 **1**–**4**。';

  @override
  String get learnTurnZoom => '旋转和缩放';

  @override
  String get learnTurnZoomText => '在人体周围拖动可旋转；滚动或在触控板上双指捏合可缩放。';

  @override
  String get learnBodyStop => '人体';

  @override
  String get learnBodyStopText => '选择尺码或输入尺寸：人体会重新调整，服装悬垂在新人体上。';

  @override
  String errNotFound(String id) {
    return '$id 不存在。';
  }

  @override
  String errLinkedMirror(String panel) {
    return '$panel是链接的镜像副本：请编辑其源衣片，或先取消链接。';
  }

  @override
  String get errSewn => '此边已缝合或装有拉链：请先拆线或移除拉链。';

  @override
  String get errNothingToUndo => '没有可撤销的操作。';

  @override
  String get errNothingToRedo => '没有可重做的操作。';

  @override
  String get errNothingToSimulate => '没有可模拟的内容：请至少将一个衣片放到人体上。';

  @override
  String get errInverted => '这会使衣片内外翻转。';

  @override
  String errRange(String min, String max) {
    return '数值必须在 $min 到 $max 之间。';
  }

  @override
  String get errNotPositive => '数值必须大于零。';

  @override
  String get errNegative => '数值不能为负。';

  @override
  String get errEmpty => '名称不能为空。';

  @override
  String get errNotSimple => '轮廓不能自相交。';

  @override
  String get errNotAcross => '剪开线必须从一侧到另一侧穿过一个衣片：起点和终点都应在衣片外。';

  @override
  String get errMirrored => '此衣片有链接的镜像副本：请先取消副本的链接。';

  @override
  String get errLastGarment => '项目至少要保留一件服装。';

  @override
  String get errFileIo => '无法读取或写入项目文件。';

  @override
  String errImportMalformed(String format) {
    return '无法将此文件作为 $format 读取。';
  }

  @override
  String get errImportBinaryDxf => '无法读取二进制 DXF 文件：请将文件另存为 ASCII DXF。';

  @override
  String get errImportNoPieces => '未找到纸样衣片：图纸中没有闭合轮廓。';

  @override
  String get errImportPagesDiffer => '此 PDF 的各页并非同一图纸的分割，无法拼合。';

  @override
  String get errImportEncrypted => '此 PDF 受保护，无法读取。';

  @override
  String get errReadFile => '无法读取此文件。';

  @override
  String get errNotAProject => '此文件夹不是 Rustle3D 项目。';

  @override
  String get errTooNew => '此项目由更新版本的 Rustle3D 创建。';

  @override
  String get errCorrupted => '此项目文件已损坏。';

  @override
  String get errAlreadyExists => '该位置已存在项目。';

  @override
  String get errArchiveInvalid => '此文件已损坏或不是 Rustle3D 文件。';

  @override
  String get errArchiveNoProject => '此压缩包中没有 Rustle3D 项目。';

  @override
  String get errPatternFileInvalid => '此文件不是 Rustle3D 纸样（.r3dp），或已损坏。';

  @override
  String get errPatternFileNewer => '此纸样由更新版本的 Rustle3D 创建：请更新应用后打开。';

  @override
  String get errOnlineUnreachable => '无法连接在线库。请检查网络连接后重试。';

  @override
  String get errOnlineInvalid => '在线库发送的文件不正确。请稍后重试。';

  @override
  String get errOnlineNewer => '在线库需要更新版本的 Rustle3D：请更新应用。';

  @override
  String get errOnlineMissing => '此纸样已不在在线库中。';

  @override
  String get errPreviewNoPieces => '此纸样没有可绘制的衣片。';

  @override
  String errArchiveTooLarge(String limit) {
    return '此压缩包过大，无法导入（解压后超过 $limit MB）。';
  }

  @override
  String get photo => '照片';

  @override
  String get photoTip => '设置服装照片并渲染';

  @override
  String get photoTitle => '照片场景';

  @override
  String get photoIntro => '3D 视图显示照片的最终效果。在其中拖动可绕模特旋转，滚动可拉近。';

  @override
  String get photoFocal => '镜头';

  @override
  String get photoPlaceSize => '场景大小';

  @override
  String get photoSceneHint =>
      '短焦镜头显示更多周围环境，长焦镜头显示更少，画面更扁平。使用场景时，其大小即墙壁到模特的距离：室内约 3 m，室外更远。';

  @override
  String get photoDefaults => '默认设置';

  @override
  String get photoDefaultsTip => '将旋转、亮度、场景大小和镜头恢复为初始值';

  @override
  String get photoSceneCloseTip => '关闭场景（会随项目保存）';

  @override
  String get photoQuality => '质量';

  @override
  String get photoQuick => '快速';

  @override
  String get photoQuickHint => '几秒钟内预览';

  @override
  String get photoGood => '良好';

  @override
  String get photoGoodHint => '足够干净，可以展示';

  @override
  String get photoBest => '最佳';

  @override
  String get photoBestHint => '用于印刷和特写';

  @override
  String get photoLighting => '灯光';

  @override
  String get lightStudio => '影棚';

  @override
  String get lightStudioHint => '主光、辅光和轮廓光，浅灰色背景';

  @override
  String get lightSoft => '柔光';

  @override
  String get lightSoftHint => '大面积柔光，白色背景';

  @override
  String get lightDramatic => '戏剧光';

  @override
  String get lightDramaticHint => '单一硬光，深色背景';

  @override
  String get lightEnvironment => '场景';

  @override
  String get lightEnvironmentHint => '真实场景（HDR 图像）照亮服装并显示在背后，地面上有投影';

  @override
  String get photoEnvironmentAdd => '添加 .hdr…';

  @override
  String get photoEnvironmentFiles => 'HDR 图像';

  @override
  String get photoTurn => '旋转';

  @override
  String get photoBrightness => '亮度';

  @override
  String get photoSize => '尺寸';

  @override
  String get photoSizeView => '与 3D 视图相同';

  @override
  String get photoAdvanced => '高级';

  @override
  String get photoSamples => '每像素采样数';

  @override
  String get photoBounces => '光线反弹次数';

  @override
  String get photoDenoise => '降噪';

  @override
  String get photoRender => '渲染';

  @override
  String photoRendering(int done, int total, String seconds) {
    return '正在渲染… $done / $total 次采样 · $seconds s';
  }

  @override
  String photoDone(String seconds) {
    return '完成，用时 $seconds s';
  }

  @override
  String photoStopped(int done) {
    return '已在 $done 次采样时停止';
  }

  @override
  String photoFailed(String reason) {
    return '无法渲染照片：$reason';
  }

  @override
  String get photoStop => '停止';

  @override
  String get photoStopTip => '停止细化，保留当前图像';

  @override
  String get photoSave => '保存图像…';

  @override
  String get photoClose => '关闭';

  @override
  String get photoCloseTip => '收起照片';

  @override
  String photoSaved(String file) {
    return '已保存 $file。';
  }

  @override
  String get errPhotoTooLarge => '此图像过大。请选择更小的尺寸（最大 3840 × 2160）。';

  @override
  String get errNoPhoto => '没有可保存的照片。';

  @override
  String get learnPhoto => '拍照';

  @override
  String get learnPhotoHow => '服装的照片级图像，用于展示给客户或发布。';

  @override
  String get learnPhotoStop => '照片';

  @override
  String get learnPhotoStopText =>
      '将 3D 视图转到你喜欢的角度，单击**相机**按钮，选择质量和灯光，然后点击**渲染**。图像会在 3D 视图中逐渐变清晰；**保存图像…**可将其存为 PNG 文件。';

  @override
  String get sizes => '尺码';

  @override
  String get sizesHint => '将纸样推板到一系列尺码。纸样仍以基础码绘制；其他尺码的轮廓嵌套在各衣片周围。';

  @override
  String get addSizes => '添加尺码范围';

  @override
  String get sizeChart => '尺码表';

  @override
  String get chartWomen => '女装';

  @override
  String get chartMen => '男装';

  @override
  String get sizeFrom => '从';

  @override
  String get sizeTo => '到';

  @override
  String get sizeBase => '基础码';

  @override
  String get sizesDialogHint => '之后从模板添加的衣片会推板到每个尺码。每个尺码都会在对应尺寸的人体上悬垂。';

  @override
  String get sizeShown => '3D 中显示';

  @override
  String get sizesChange => '更改';

  @override
  String get sizesRemove => '移除尺码';

  @override
  String get sizeBaseTag => '基础';

  @override
  String get gradeStep => '每码档差';

  @override
  String get gradeStepHint => '此点在相邻尺码之间移动的距离。';

  @override
  String get gradeCustom => '按尺码分别设置（由模板或智能体设定）。在此输入档差会将其替换。';

  @override
  String get errNoSizes => '请先添加尺码范围。';

  @override
  String get errUnknownSize => '该尺码不在范围内。';

  @override
  String get errTooFewSizes => '尺码范围至少需要两个尺码。';

  @override
  String get errDuplicateName => '有两个尺码名称相同。';

  @override
  String get errBodyOutOfRange => '此范围中的某个尺码会使虚拟人体的尺寸超出其可接受范围。';

  @override
  String get errBaseOffset => '基础码不能移动：它就是所绘制的纸样。';

  @override
  String get sizesOnBoard => '在纸样板上显示尺码';

  @override
  String stepName(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'pattern_add': '添加纸样',
      'project_rename': '重命名项目',
      'project_set_display_unit': '更改单位',
      'avatar_set': '更改人体',
      'avatar_set_skin': '更改肤色',
      'avatar_set_hair': '更改头发',
      'avatar_set_underwear': '更改内衣',
      'avatar_remove': '移除人体',
      'panel_create_rect': '添加矩形',
      'panel_create_polygon': '添加多边形',
      'panel_create_path': '添加曲线衣片',
      'panel_rename': '重命名衣片',
      'panel_translate': '移动衣片',
      'panel_rotate': '旋转衣片',
      'panel_scale': '缩放衣片',
      'panel_set_grain': '设置布纹线',
      'panel_set_seam_allowance': '设置缝份',
      'panel_mirror': '镜像衣片',
      'panel_unlink': '取消副本链接',
      'panel_place': '放置衣片',
      'panel_delete': '删除衣片',
      'panel_cut': '剪开衣片',
      'panel_paste': '粘贴',
      'point_move': '移动点',
      'point_set_distance': '设置距离',
      'point_remove': '移除点',
      'edge_set_curve': '弯曲边',
      'edge_split': '添加点',
      'edge_move': '移动边',
      'notch_add': '添加剪口',
      'notch_move': '移动剪口',
      'notch_remove': '移除剪口',
      'internal_line_add': '绘制线条',
      'internal_line_remove': '移除线条',
      'seam_add': '缝合',
      'seam_remove': '取消缝合',
      'seam_flip': '翻转缝合线',
      'seam_set_gathered': '缝合线抽褶',
      'edge_lengthen': '加长',
      'edge_set_length': '设置长度',
      'seam_take_in': '收窄',
      'seam_match_length': '长度对齐',
      'pin_add': '固定',
      'pin_remove': '取消固定',
      'garment_set_fabric': '更改面料',
      'garment_arrange': '排列衣片',
      'garment_set_color': '更改颜色',
      'garment_add': '添加服装',
      'garment_rename': '重命名服装',
      'garment_remove': '移除服装',
      'garment_set_layer': '更改层次',
      'panel_set_garment': '移到服装',
      'grading_set_sizes': '设置尺码',
      'grading_use_chart': '使用尺码表',
      'grading_clear': '移除尺码',
      'grading_show_size': '显示尺码',
      'point_set_grade': '设置点档差',
      'template_apply': '添加模板',
      'pattern_import': '导入纸样',
      'batch': '多项修改',
      'constraint_add': '添加约束',
      'constraint_remove': '移除约束',
      'constraint_set_value': '更改尺寸标注',
      'point_set_smooth': '平滑点',
      'panel_unfold': '展开衣片',
      'guide_add': '添加辅助线',
      'guide_move': '移动辅助线',
      'guide_remove': '移除辅助线',
      'panel_create_ellipse': '添加椭圆',
      'panel_create_sector': '添加圆裙',
      'edge_set_arc': '设为圆弧',
      'constraint_set_formula': '设置公式',
      'variable_set': '设置变量',
      'variable_remove': '移除变量',
      'seam_set_ease': '设置松量',
      'dart_add': '添加省道',
      'pleat_add': '添加褶裥',
      'panel_add_hole': '挖孔',
      'panel_remove_hole': '填补孔',
      'panel_boolean': '合并或剪去衣片',
      'object_set': '设为物件',
      'object_clear': '穿到人体上',
      'other': '$step',
    });
    return '$_temp0';
  }

  @override
  String undoStep(String name) {
    return '撤销$name  ⌘Z';
  }

  @override
  String redoStep(String name) {
    return '重做$name  ⇧⌘Z';
  }

  @override
  String get nothingToUndo => '没有可撤销的操作';

  @override
  String get nothingToRedo => '没有可重做的操作';

  @override
  String get historyTip => '历史记录：回到或前进到任意步骤';

  @override
  String get historyTitle => '历史记录';

  @override
  String get historyStart => '已打开';

  @override
  String get historyEmpty => '尚无修改。';

  @override
  String copied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已复制 $count 个衣片',
      one: '已复制 1 个衣片',
    );
    return '$_temp0，包括它们之间的缝合线。⌘V 可粘贴到此处或其他项目。';
  }

  @override
  String pasted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已粘贴 $count 个衣片',
      one: '已粘贴 1 个衣片',
    );
    return '$_temp0。';
  }

  @override
  String get nothingToPaste => '没有可粘贴的内容：请先复制衣片（⌘C）。';

  @override
  String get selectToCopy => '请选择要复制的衣片。';

  @override
  String get errCancelled => '已停止：未做任何修改。';

  @override
  String get busyStop => '停止';

  @override
  String get busyStep => '正在处理…';

  @override
  String busySizes(String size, int done, int total) {
    return '正在制版尺码 $size（$done/$total）';
  }

  @override
  String busySizesStart(int total) {
    return '正在制版所有尺码（$total）';
  }

  @override
  String get busyBodyFit => '正在按尺寸调整人体…';

  @override
  String get busyDrape => '正在将衣片放到人体周围…';

  @override
  String get busyExport => '正在导出…';

  @override
  String get busyMovement => '正在模拟动作…';

  @override
  String get busyImport => '正在读取纸样…';

  @override
  String get busyOpening => '正在打开项目';

  @override
  String get busyTemplate => '正在添加模板';

  @override
  String get busySizesTitle => '正在设置尺码';

  @override
  String get busyBodyTitle => '正在更改人体';

  @override
  String get busyDrapeTitle => '正在开始悬垂';

  @override
  String get bodyFitting => '正在调整人体…';

  @override
  String get toolShapes => '形状';

  @override
  String get toolEllipse => '椭圆';

  @override
  String get toolEllipseHint => '按输入尺寸创建圆形或椭圆';

  @override
  String get toolSector => '圆裙';

  @override
  String get toolSectorHint => '根据腰围和裙长生成环形衣片';

  @override
  String get toolArc => '圆弧';

  @override
  String get toolArcHint => '单击一条边使其成为圆弧';

  @override
  String get toolGuide => '辅助线';

  @override
  String get toolGuideHint => '单击两个点：一条用于制图参考的线，不会被剪开或缝合';

  @override
  String get hintGuide => '辅助线：单击两个点 · Esc 取消 · V 退出';

  @override
  String get toolDimension => '尺寸标注';

  @override
  String get toolDimensionHint => '单击一条边、两个角点或两条边，再单击标注的位置；输入数值或公式';

  @override
  String get hintDimension => '尺寸标注：单击一条边（长度）、一个角点再另一个（距离）或两条边（角度） · V 退出';

  @override
  String get hintDimensionPlace =>
      '尺寸标注：单击标注的位置（两个角点之间时，向上方或侧方拉出可标注宽度或高度），然后输入数值 · Esc 取消';

  @override
  String get hintArc => '圆弧：单击一条边 · V 退出';

  @override
  String get toastGuideAdded => '已添加辅助线。';

  @override
  String get symmetricHalf => '半个衣片';

  @override
  String get symmetricHalfTip => '绘制对称衣片的一半：闭合边为对称轴，另一半随之生成';

  @override
  String get width => '宽度';

  @override
  String get height => '高度';

  @override
  String get sectorWaist => '腰围';

  @override
  String get sectorLength => '裙长';

  @override
  String get sectorFull => '整圆';

  @override
  String get sectorHalf => '半圆';

  @override
  String get sectorQuarter => '四分之一圆';

  @override
  String get sectorHint => '整圆裙由两个半圆衣片组成，在两侧缝合。';

  @override
  String get arcTitle => '圆弧';

  @override
  String get arcBulge => '拱高';

  @override
  String get arcHint => '圆弧中点到直线的距离；负值向内弯曲。';

  @override
  String get constraints => '约束';

  @override
  String get constraintsEmpty => '在纸样板上选择一个角点或一条边（⌘-单击添加第二个）进行约束。';

  @override
  String constraintsFreedom(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '剩余 $count 个自由度',
      one: '剩余 1 个自由度',
      zero: '已完全约束',
    );
    return '$_temp0';
  }

  @override
  String get constraintsRedundant => '部分约束与其他约束重复。';

  @override
  String get constraintBroken => '不成立';

  @override
  String constraintKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'fixed': '固定',
      'coincident': '重合',
      'horizontal': '水平',
      'vertical': '竖直',
      'parallel': '平行',
      'perpendicular': '垂直',
      'tangent': '平滑',
      'equal_length': '等长',
      'on_edge': '在边上',
      'distance': '距离',
      'width': '宽度',
      'height': '高度',
      'length': '长度',
      'angle': '角度',
      'on_guide': '在线上',
      'notch_distance': '剪口距离',
      'guide_distance': '到线的距离',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get barHint => '在纸样板上选择角点、边、剪口或辅助线（⇧-或 ⌘-单击可追加）进行约束。';

  @override
  String barCorners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个角点',
      one: '1 个角点',
    );
    return '$_temp0';
  }

  @override
  String barEdges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条边',
      one: '1 条边',
    );
    return '$_temp0';
  }

  @override
  String barNotches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个剪口',
      one: '1 个剪口',
    );
    return '$_temp0';
  }

  @override
  String barLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条线',
      one: '1 条线',
    );
    return '$_temp0';
  }

  @override
  String get barFixedHint => '求解图形时，此角点保持原位。';

  @override
  String get barSmoothHint => '无角点：轮廓平滑地经过此点。';

  @override
  String get barCornerHint => '恢复为角点：两条边不再对齐。';

  @override
  String get barRemovePointHint => '移除角点；它的两条边合为一条。';

  @override
  String get barWidthHint => '标注两个角点之间的水平距离，然后输入数值。';

  @override
  String get barHeightHint => '标注两个角点之间的竖直距离，然后输入数值。';

  @override
  String get barDistanceHint => '标注两个角点之间的直线距离，然后输入数值。';

  @override
  String get barJoinedHint => '两个角点位于同一位置（通常在两个衣片上）。';

  @override
  String get barLengthHint => '标注边沿曲线的长度，然后输入数值。';

  @override
  String get barHorizontalHint => '边的两端位于同一高度。';

  @override
  String get barVerticalHint => '边的两端上下对齐。';

  @override
  String get barAngleHint => '标注两条边之间的角度，然后输入数值。';

  @override
  String get barSameLengthHint => '各边与第一条所选边等长。';

  @override
  String get barParallelHint => '各边与第一条所选边平行。';

  @override
  String get barSquareHint => '两条边互相垂直。';

  @override
  String get barOnEdgeHint => '角点位于边上（直边时可在其延长线上）。';

  @override
  String get barNotchStart => '从起点';

  @override
  String get barNotchStartHint => '标注剪口沿边到边起点的距离；边改变时保持该距离。';

  @override
  String get barNotchEnd => '从终点';

  @override
  String get barNotchEndHint => '标注剪口沿边到边终点的距离；边改变时保持该距离。';

  @override
  String get barRemoveNotch => '移除剪口';

  @override
  String get barRemoveNotchHint => '移除剪口。';

  @override
  String get barGuideDistanceHint => '标注角点到线的距离，然后输入数值；移动线时角点随之移动。';

  @override
  String get barOnGuideHint => '角点位于线上；移动线时角点随之移动。';

  @override
  String get barLevel => '水平';

  @override
  String get barLevelHint => '绕线的第一个端点旋转，使其水平。';

  @override
  String get barUpright => '竖直';

  @override
  String get barUprightHint => '绕线的第一个端点旋转，使其竖直。';

  @override
  String get barRemoveLine => '移除线条';

  @override
  String get barRemoveLineHint => '移除辅助线（及其约束）。';

  @override
  String get barRotateHint => '按输入的角度旋转衣片。拖动边框的圆形手柄可手动旋转。';

  @override
  String get barScaleHint => '按百分比加宽或加高衣片。拖动边框角点可手动缩放。';

  @override
  String get barMirrorHint => '添加跟随此衣片的镜像副本。';

  @override
  String get barJoinHint => '将另一个衣片合并到此衣片：在列表中选择。';

  @override
  String get barCutOutHint => '从此衣片中剪去另一个衣片的形状：在列表中选择。';

  @override
  String get barDeleteHint => '删除衣片。';

  @override
  String get barNothing => '未选择任何对象';

  @override
  String get barShortRotate => '旋转';

  @override
  String get barShortScale => '缩放';

  @override
  String get barShortFromStart => '从起点';

  @override
  String get barShortFromEnd => '从终点';

  @override
  String get barDeleteAllHint => '删除所选衣片。';

  @override
  String get dimensionRename => '名称：公式可引用此尺寸标注';

  @override
  String get dimensionNameTitle => '尺寸标注名称';

  @override
  String get dimensionNameHelp =>
      '字母、数字和 _，以字母开头。公式中可像变量一样使用它：袖山长度可写作“armhole + 1.5 cm”。留空：不命名。';

  @override
  String get constrain => '约束';

  @override
  String get removeConstraint => '移除';

  @override
  String get pointSmooth => '平滑';

  @override
  String get pointCorner => '角点';

  @override
  String get pointRemove => '移除点';

  @override
  String get symmetricPiece => '对称衣片';

  @override
  String get unlinkHalves => '分离两半';

  @override
  String get unfold => '在此展开';

  @override
  String get makeArc => '圆弧';

  @override
  String snapKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'perpendicular': '垂直',
      'parallel': '平行',
      'point': '点',
      'midpoint': '中点',
      'crossing': '交点',
      'edge': '在边上',
      'guide': '在线上',
      'axis': '在轴上',
      'horizontal': '水平',
      'vertical': '竖直对齐',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get errDerived => '此部分跟随绘制的一半或原衣片：请编辑那一个。';

  @override
  String get errUnsolvable => '这些约束无法同时成立：未做任何修改。';

  @override
  String get errSymmetric => '这是对称衣片：请先分离两半。';

  @override
  String get errNotStraight => '需要一条直边。';

  @override
  String get errDuplicate => '已存在相同的约束。';

  @override
  String get formulaTip => '公式：根据人体尺寸计算此数值';

  @override
  String get formulaTitle => '公式';

  @override
  String get formulaHelp =>
      '尺寸：height（身高）、bust（胸围）、waist（腰围）、hips（臀围）。单位：mm、cm、in。+ − × ÷、min、max。也可使用你的变量。留空：数值保持不变。';

  @override
  String get variables => '变量';

  @override
  String get variablesHint => '供公式使用的名称，如 ease = 2 cm。含公式的衣片会针对新人体和每个尺码自动重绘。';

  @override
  String get variable => '变量';

  @override
  String get variableName => '名称';

  @override
  String get variableAdd => '添加变量';

  @override
  String get errGradedByFormula => '此点由公式推板：请改为修改公式。';

  @override
  String errFormulaSyntax(String at) {
    return '无法读取公式第 $at 个字符处。';
  }

  @override
  String errFormulaUnknown(String name) {
    return '“$name”既不是尺寸也不是变量。';
  }

  @override
  String errFormulaNoBody(String name) {
    return '“$name”需要人体尺寸：请先设置。';
  }

  @override
  String errFormulaCycle(String name) {
    return '“$name”由自身计算得出。';
  }

  @override
  String get errFormulaUnit => '单位不匹配（长度需要单位，如 10 mm）。';

  @override
  String get errFormulaDomain => '公式无值（是否除以零？）。';

  @override
  String errFormulaRange(String value) {
    return '公式结果为 $value：对此尺寸标注来说太小。';
  }

  @override
  String errFormulaBadName(String name) {
    return '“$name”不能作为变量名：须以字母开头，后接字母、数字或 _。';
  }

  @override
  String get toolDetails => '省道和褶裥';

  @override
  String get toolDart => '省道';

  @override
  String get toolDartHint => '在边上单击省道的位置：自动绘制、折叠并缝合';

  @override
  String get toolPleat => '褶裥';

  @override
  String get toolPleatHint => '在边上单击褶裥的起点：自动折叠并缝合';

  @override
  String get toolHole => '孔';

  @override
  String get toolHoleHint => '选择一个衣片，然后在其内部单击孔的各个角点';

  @override
  String get hintDart => '省道：在边上单击其位置 · V 退出';

  @override
  String get hintPleat => '褶裥：在边上单击其起点 · V 退出';

  @override
  String get hintHole => '孔：在所选衣片内单击各角点，Enter 挖孔 · Esc 取消';

  @override
  String get toastHoleAdded => '已挖孔。';

  @override
  String get holeSelectFirst => '请先选择要挖孔的衣片。';

  @override
  String get dartWidth => '省口宽';

  @override
  String get dartLength => '长度';

  @override
  String get pleatDepth => '深度';

  @override
  String get pleatStitched => '压线固定';

  @override
  String get pleatKnife => '顺风褶';

  @override
  String get pleatBox => '箱形褶';

  @override
  String get join => '合并';

  @override
  String get cutOut => '剪去';

  @override
  String get ease => '松量';

  @override
  String get errOverlaps => '这一段已经缝合。';

  @override
  String get errNotWholeEdges => '此操作仅适用于两条完整边之间的缝合线。';

  @override
  String get errApart => '结果会变成多个衣片，或什么都不剩。';

  @override
  String get errHasHoles => '此衣片有孔：请先填补。';

  @override
  String get rotatePiece => '旋转';

  @override
  String get rotatePieceHint => '逆时针；负角度则反向旋转。';

  @override
  String get rotateAngle => '角度';

  @override
  String get scalePiece => '缩放';

  @override
  String get scaleAcross => '横向';

  @override
  String get scaleUpDown => '纵向';

  @override
  String get errConstrained => '此衣片有将不再成立的尺寸标注或约束：请先移除它们。';

  @override
  String get errNotJoined => '这些边在同一衣片上并不相连。';

  @override
  String get close => '关闭';

  @override
  String get marker => '排料图';

  @override
  String get exportMarker => '排料图：衣片在面料上的排布…';

  @override
  String get markerHint => '带缝份的衣片沿布纹排布在面料上。选择要裁剪的尺码和面料幅宽：即可得到需购买的长度及其成本。';

  @override
  String get markerGarment => '服装';

  @override
  String get markerSizes => '裁剪尺码';

  @override
  String get markerWidth => '面料幅宽';

  @override
  String get markerLayOut => '排料';

  @override
  String get markerLength => '长度';

  @override
  String get markerEfficiency => '面料利用率';

  @override
  String get markerYardage => '需购买';

  @override
  String get markerCost => '成本';

  @override
  String get markerNoPrice => '为面料设置每米价格（在检查器中，未选择任何对象时，位于服装下方）即可查看成本。';

  @override
  String get markerSaveSvg => '保存 SVG';

  @override
  String get markerSavePdf => '保存 PDF';

  @override
  String get tpDecimal => '.';

  @override
  String get tpSizes => '尺码';

  @override
  String get tpSample => '样衣';

  @override
  String get tpViews => '视图';

  @override
  String get tpFront => '正面';

  @override
  String get tpBack => '背面';

  @override
  String get tpColourways => '配色';

  @override
  String get tpMaterials => '物料清单';

  @override
  String get tpFabrics => '面料';

  @override
  String get tpGarment => '服装';

  @override
  String get tpFabric => '面料';

  @override
  String get tpColour => '颜色';

  @override
  String get tpWeight => '克重（g/m²）';

  @override
  String get tpWidth => '幅宽（cm）';

  @override
  String get tpPrice => '每米价格';

  @override
  String get tpConsumption => '单件用料（m）';

  @override
  String get tpCost => '单件成本';

  @override
  String get tpConsumptionBySize => '各尺码单件用料（m）';

  @override
  String get tpTrims => '辅料';

  @override
  String get tpNoTrims => '无辅料。';

  @override
  String get tpMeasurements => '尺寸';

  @override
  String get tpSizeChart => '尺码表（人体，cm）';

  @override
  String get tpSize => '尺码';

  @override
  String get tpHeight => '身高';

  @override
  String get tpBust => '胸围';

  @override
  String get tpWaist => '腰围';

  @override
  String get tpHips => '臀围';

  @override
  String get tpPieces => '衣片';

  @override
  String get tpPiece => '衣片';

  @override
  String get tpLength => '长度（cm）';

  @override
  String get tpPieceWidth => '宽度（cm）';

  @override
  String get tpPerimeter => '净缝线长（cm）';

  @override
  String get tpArea => '面积（cm²）';

  @override
  String get tpCutArea => '裁剪面积（cm²）';

  @override
  String get tpAllowance => '缝份（mm）';

  @override
  String get tpMass => '重量（g）';

  @override
  String get tpPiecesBySize => '各尺码衣片：长 x 宽（cm）';

  @override
  String get tpPattern => '纸样';

  @override
  String get tpSewing => '缝制说明';

  @override
  String get tpSeams => '缝合线';

  @override
  String get tpSideA => 'A 侧';

  @override
  String get tpSideB => 'B 侧';

  @override
  String get tpLengthA => 'A 长度（mm）';

  @override
  String get tpLengthB => 'B 长度（mm）';

  @override
  String get tpEase => '松量（mm）';

  @override
  String get tpGathered => '抽褶';

  @override
  String get tpYes => '是';

  @override
  String get tpNoSeams => '尚无缝合线。';

  @override
  String get tpNotes => '备注';

  @override
  String get exportTechpack => '工艺单（PDF）…';

  @override
  String get exportProjector => '投影仪：1:1 纸样…';

  @override
  String get techpackLetter => 'Letter 纸张';

  @override
  String get garmentNotes => '备注';

  @override
  String get garmentNotesHint => '缝制和后整理说明，会打印在工艺单中';

  @override
  String projectorHelp(String step) {
    return '拖动或使用方向键将纸样移到投影仪下方（Shift：$step）。Home：回到中间。M：镜像 · R：旋转 · I：对比度 · C：校准 · Esc：关闭。';
  }

  @override
  String get projectorCalibrate => '校准';

  @override
  String get projectorMirror => '镜像';

  @override
  String get projectorTurn => '旋转';

  @override
  String get projectorContrast => '对比度';

  @override
  String projectorCalibrateHint(String side) {
    return '下方的正方形在桌面上的边长应为 $side。用尺子测量其边长并输入。';
  }

  @override
  String get projectorMeasuredWidth => '实测宽度';

  @override
  String get projectorMeasuredHeight => '实测高度';

  @override
  String get projectorApply => '应用';

  @override
  String get projectorReset => '重置';

  @override
  String get projectorNothing => '没有可投影的衣片。';

  @override
  String get fabricBought => '购入规格';

  @override
  String get fabricWeight => '克重';

  @override
  String get fabricWidth => '幅宽';

  @override
  String get fabricPrice => '价格 / m';

  @override
  String get cutArea => '裁剪面积';

  @override
  String get pieceMass => '重量';

  @override
  String get errMarkerTooNarrow => '有衣片比面料还宽：请选择更宽的面料。';

  @override
  String get errLineOutside => '衣片上绘制的线条现已超出衣片：请将其移回衣片内，或删除。';

  @override
  String garmentTotals(int pieces, String area, String mass) {
    return '$pieces 个衣片 · 裁剪面料 $area · $mass g';
  }

  @override
  String get fitTip => '显示服装紧绷的部位';

  @override
  String get fitOff => '面料颜色';

  @override
  String get fitStrain => '拉伸';

  @override
  String get fitGap => '与人体间距';

  @override
  String get fitStrainTitle => '拉伸：超出纸样的伸长';

  @override
  String get fitGapTitle => '与人体间距';

  @override
  String get fitLoose => '宽松';

  @override
  String get fitTight => '紧绷';

  @override
  String fitTightest(String value, String piece) {
    return '最紧：$piece上 $value';
  }

  @override
  String get toolTape => '软尺';

  @override
  String get toolTapeHint => '单击 3D 服装：显示该处服装围度、人体围度及松量；或两点间的长度';

  @override
  String get hintTape => '软尺：单击 3D 服装测量该处围度，或单击两点测量长度 · 拖动旋转视图 · V 退出';

  @override
  String get tapeHint => '单击已悬垂的服装。';

  @override
  String get tapeClose => '收起软尺';

  @override
  String get tapeHeight => '高度';

  @override
  String get tapeGarment => '服装';

  @override
  String get tapeBody => '人体';

  @override
  String get tapeEase => '松量';

  @override
  String get tapeGap => '此处间距';

  @override
  String get tapeOpen => '服装在此处未闭合一周：无松量。';

  @override
  String get tapeRound => '围度';

  @override
  String get tapeLength => '长度';

  @override
  String get tapeFirstPoint => '在已悬垂的服装上单击第一个点。';

  @override
  String get tapeSecondPoint => '单击第二个点。';

  @override
  String get tapeAlong => '沿布料';

  @override
  String get tapeTaut => '软尺拉紧';

  @override
  String get tapeStraight => '直线';

  @override
  String get tapeNotJoined => '这两点之间布料不相连：仅限直线。';

  @override
  String get printTitle => '印花';

  @override
  String get printHint => '沿各衣片的布纹线排布，按实际尺寸。';

  @override
  String get printNone => '无印花';

  @override
  String get printStripes => '条纹';

  @override
  String get printGingham => '格子';

  @override
  String get printDots => '波点';

  @override
  String get printTwill => '斜纹';

  @override
  String get printImage => '你的图片（PNG、JPEG）…';

  @override
  String get printImages => '图片';

  @override
  String get printMissing => '无法读取图片：显示纯色。';

  @override
  String get printWidth => '循环宽度';

  @override
  String get printAngle => '与布纹夹角';

  @override
  String get reliefTitle => '纹理凹凸';

  @override
  String get reliefHint => '纱线的凹凸，在近距离和照片中可见。';

  @override
  String reliefFabric(String weave) {
    return '面料自带（$weave）';
  }

  @override
  String get reliefPlain => '平纹';

  @override
  String get reliefTwill => '斜纹';

  @override
  String get reliefSatin => '缎纹';

  @override
  String get reliefKnit => '针织';

  @override
  String get reliefNone => '光滑';

  @override
  String get reliefImages => '你的贴图…';

  @override
  String get reliefNormalPick => '法线贴图（PNG、JPEG）';

  @override
  String get reliefRoughnessPick => '粗糙度贴图（可选）';

  @override
  String get reliefStrength => '强度';

  @override
  String get piecePrint => '此衣片上的印花';

  @override
  String get piecePrintAcross => '横向偏移';

  @override
  String get piecePrintUp => '纵向偏移';

  @override
  String get piecePrintTurn => '旋转';

  @override
  String get errTextureFormat => '此文件不是 PNG 或 JPEG 图片。';

  @override
  String get errTextureBad => '无法读取此图片。';

  @override
  String get errTextureTooLarge => '此图片过大（每边最多 16384 像素）。';

  @override
  String get toolTrims => '辅料';

  @override
  String get toolButton => '纽扣';

  @override
  String get toolButtonHint => '单击纽扣的位置，再单击扣合的位置：即上层搭门衣片上扣眼的末端';

  @override
  String get toolZipper => '拉链';

  @override
  String get toolZipperHint => '在拉链底端附近单击一条边，再单击与之拉合的边';

  @override
  String get toastButtonAdded => '已添加纽扣。';

  @override
  String get toastZipperAdded => '已添加拉链。';

  @override
  String get buttonClickPiece => '请单击一个衣片。';

  @override
  String get trimsTitle => '纽扣和拉链';

  @override
  String trimButton(String size) {
    return '纽扣 · $size';
  }

  @override
  String trimButtonhole(String size, String piece) {
    return '扣眼 · $size 纽扣，位于$piece';
  }

  @override
  String get trimButtoned => '已扣上';

  @override
  String trimZipper(String length) {
    return '拉链 · $length';
  }

  @override
  String get trimOpen => '敞开';

  @override
  String get buttonAll => '全部扣上';

  @override
  String get unbuttonAll => '全部解开';

  @override
  String get trimRemove => '移除';

  @override
  String get tpTrim => '辅料';

  @override
  String get tpTrimSize => '尺寸';

  @override
  String get tpQuantity => '数量';

  @override
  String get tpPlacement => '位置';

  @override
  String get tpButton => '纽扣';

  @override
  String get tpZipper => '拉链';

  @override
  String get errOutsidePiece => '请放在衣片内。';

  @override
  String get bodyMenuMeasurements => '身体设置…';

  @override
  String get bodyMenuImport => '导入人体…';

  @override
  String get bodyMenuCheck => '检查人体…';

  @override
  String get bodyMenuPoints => '显示定位点';

  @override
  String get bodyMenuBuiltin => '使用内置人体';

  @override
  String get bodyFiles => '3D 人体（OBJ、glTF、GLB、PLY、STL）';

  @override
  String get bodyImported => '已导入人体：悬垂前请先检查。';

  @override
  String get bodyBuiltinBack => '已恢复为内置人体。';

  @override
  String get bodyCheckTitle => '检查人体';

  @override
  String bodyCheckSummary(String file, String triangles, String height) {
    return '$file · $triangles 个三角形 · 高 $height m';
  }

  @override
  String get bodyCheckReady => '可以进行悬垂。';

  @override
  String get bodyCheckNotReady => '暂时无法悬垂：见下文。';

  @override
  String get bodyCheckAllGood => '无需修复。';

  @override
  String get bodyReading => '文件读取方式';

  @override
  String get bodyUnits => '单位';

  @override
  String get unitMetres => '米';

  @override
  String get unitCentimetres => '厘米';

  @override
  String get unitMillimetres => '毫米';

  @override
  String get unitInches => '英寸';

  @override
  String unitOther(String metres) {
    return '每单位 $metres m';
  }

  @override
  String get bodyUp => '向上轴';

  @override
  String get bodyTurn => '旋转';

  @override
  String get bodyPoints => '定位点';

  @override
  String bodyPointsHint(String unit) {
    return '位于人体内部，单位为 $unit：左右（左为 +）、高度、前后（前为 +）。可通过“人体 › 显示定位点”在 3D 视图中拖动它们。';
  }

  @override
  String get bodyGuessAgain => '重新推测';

  @override
  String get bodyHasWarnings => '人体有需要检查的地方。';

  @override
  String get pointChest => '胸部';

  @override
  String get pointWaist => '腰部';

  @override
  String get pointHips => '臀部';

  @override
  String get pointCrotch => '裆部';

  @override
  String get pointLeftShoulder => '左肩';

  @override
  String get pointLeftElbow => '左肘';

  @override
  String get pointLeftWrist => '左腕';

  @override
  String get pointRightShoulder => '右肩';

  @override
  String get pointRightElbow => '右肘';

  @override
  String get pointRightWrist => '右腕';

  @override
  String get pointLeftThigh => '左大腿';

  @override
  String get pointLeftShin => '左小腿';

  @override
  String get pointRightThigh => '右大腿';

  @override
  String get pointRightShin => '右小腿';

  @override
  String checkFileUnavailable(String file) {
    return '人体文件 $file 缺失或已被修改：请重新导入。';
  }

  @override
  String checkMeshOpen(int holes, int edges) {
    return '表面有 $holes 个孔（$edges 条开放边）：已尽可能为布料封闭。';
  }

  @override
  String checkMeshNonManifold(String edges) {
    return '有 $edges 条边被两个以上的三角形共用。';
  }

  @override
  String checkMeshPieces(String pieces) {
    return '人体之外还有 $pieces 个独立部件。';
  }

  @override
  String checkMeshHeavy(String triangles) {
    return '$triangles 个三角形：视图和悬垂会变慢。';
  }

  @override
  String checkMeshCoarse(String triangles) {
    return '只有 $triangles 个三角形：人体会显得棱角分明。';
  }

  @override
  String checkMeshReoriented(String triangles) {
    return '已将 $triangles 个三角形翻转为与相邻三角形一致朝外。';
  }

  @override
  String get checkMeshInsideOut => '表面朝内：已翻转。';

  @override
  String checkMeshDegenerate(String triangles) {
    return '已忽略 $triangles 个退化三角形。';
  }

  @override
  String checkScaleHeight(String height) {
    return '高 $height m：单位是否正确？';
  }

  @override
  String get checkOrientationUp => '人体的宽度大于高度：向上轴是否正确？';

  @override
  String get checkOrientationFacing => '双脚朝后：请将人体旋转 180°。';

  @override
  String checkPointsOutside(String point) {
    return '$point位于人体外部。';
  }

  @override
  String checkPointsSide(String point) {
    return '$point位于人体的错误一侧。';
  }

  @override
  String checkMeasurementsClamped(String measurement) {
    return '有一项尺寸（$measurement）超出范围，已调整到范围内。';
  }

  @override
  String get checkMotionFileSkeleton => '使用文件自带的骨架运动。';

  @override
  String get checkMotionPoints => '使用按定位点放置的骨架运动：如果肢体弯曲位置不对，请移动定位点。';

  @override
  String errModelMalformed(String format, String detail) {
    return '无法读取此 $format 文件：$detail';
  }

  @override
  String get errModelExternalBuffers => '此 glTF 将数据存放在单独的文件中：请另存为单个 .glb。';

  @override
  String errModelCompressed(String extension) {
    return '此 glTF 已压缩（$extension）：请以不压缩的方式保存。';
  }

  @override
  String get errModelEmpty => '此文件中没有三角形。';

  @override
  String errModelTooLarge(String triangles, String limit) {
    return '此人体有 $triangles 个三角形，超过 $limit：请先简化。';
  }

  @override
  String errBodyUnavailable(String file) {
    return '人体文件 $file 缺失或已被修改：请重新导入。';
  }

  @override
  String get errNoImportedBody => '虚拟人体没有导入的人体模型。';

  @override
  String get exportModel => '用于 3D 软件…';

  @override
  String get modelTitle => '导出 3D 服装';

  @override
  String get modelIntro => '与 3D 视图中所见相同的服装，用于 Blender、Maya、3ds Max 及其他 3D 软件。';

  @override
  String get modelGltfHint => '一个 .glb 文件，包含裁片、颜色、印花和面料纹理。Blender 的最佳选择。';

  @override
  String get modelUsdHint =>
      '电影和 3D 工作室使用的开放格式，适用于 Maya、3ds Max、Blender 和 Unreal。一个 .usdz 文件，包含裁片、颜色、印花和面料纹理。';

  @override
  String get modelObjHint => '几乎所有软件都能读取。包含裁片、颜色和印花；材质文件和图片保存在同一文件夹中。';

  @override
  String get modelStlHint => '仅含三角面，以毫米为单位，用于 3D 打印：没有颜色和头发。布料没有厚度。';

  @override
  String get modelFbxHint => '用于不支持更好格式的软件。由本机安装的 Blender 转换，需要几秒钟。';

  @override
  String get modelMovement => '动作';

  @override
  String get modelFps => '帧/秒';

  @override
  String get modelMovementHint =>
      '从当前的悬垂状态开始，随人体动作模拟布料：几秒的动作约需一分钟，每秒约 10 至 20 MB。';

  @override
  String get errBlenderMissing =>
      'FBX 需要 Blender，但本机未找到。请从 blender.org 免费安装，或导出为 glTF。';

  @override
  String errBlenderFailed(String detail) {
    return 'Blender 无法转换该服装：$detail';
  }

  @override
  String get exportGame => '用于游戏引擎（glTF）…';

  @override
  String get gameTitle => '导出到游戏引擎';

  @override
  String get gameIntro =>
      '与 3D 视图中所见相同的服装，存为一个 GLB 文件：含更轻量的细节层级，褶皱烘焙到法线贴图中，并随人体骨架运动。';

  @override
  String get gameEngine => '引擎';

  @override
  String get gameGeneric => '通用';

  @override
  String get gameLods => '细节层级';

  @override
  String get gameLodsHint => '三角形数量的百分比，第一个为 100：例如 100, 50, 20。衣片的边缘永不移动。';

  @override
  String get gameNormalMap => '法线贴图';

  @override
  String get gameNoMap => '无';

  @override
  String get gameNormalMapHint => '完整服装的褶皱，为每个轻量层级烘焙。';

  @override
  String get gameSides => '背面';

  @override
  String get gameDoubleSided => '双面';

  @override
  String get gameThickness => '厚度';

  @override
  String get gameThicknessMm => '厚度';

  @override
  String get gameSkin => '蒙皮到人体骨架';

  @override
  String get gameSkinHint => '服装随人体运动，内置动作和项目中的动作捕捉作为动画导出。';

  @override
  String get gameAvatar => '包含人体';

  @override
  String get gameExport => '导出…';

  @override
  String get mm => 'mm';

  @override
  String get errLods => '细节层级：从 100 开始递减，每个都大于 0，最多五个。';

  @override
  String get errTextureSize => '请选择无贴图，或 256 到 4096 之间的 2 的幂。';

  @override
  String get errNoSkeleton => '没有可用于蒙皮的虚拟人体：请不带蒙皮导出。';

  @override
  String get errNoBodyToMove => '此项目没有可以活动的人体：请导出静止的服装。';

  @override
  String get motionImport => '导入动作捕捉…';

  @override
  String get motionFiles => '动作捕捉（BVH）';

  @override
  String errMotionFormat(String detail) {
    return '无法读取此 BVH 文件：$detail';
  }

  @override
  String errMotionSkeleton(String bone) {
    return '此动作的骨架没有$bone关节。';
  }

  @override
  String errMotionTooShort(String seconds) {
    return '此动作太短：至少需要 $seconds s。';
  }

  @override
  String get motionLibrary => '动作库';

  @override
  String get motionLibraryMenu => '动作库…';

  @override
  String get motionLibrarySubtitle => '可在所有项目中使用的动作捕捉（BVH 文件）。';

  @override
  String get motionLibraryEmpty => '尚无动作：在此添加 BVH 文件，或在导入动作时将其加入库中。';

  @override
  String get motionLibraryAdd => '添加文件…';

  @override
  String get motionLibraryPlay => '在虚拟人体上播放';

  @override
  String motionLibraryDeleteConfirm(String name) {
    return '从库中删除“$name”？使用它的项目会保留各自的副本。';
  }

  @override
  String get motionImported => '已将动作导入项目。';

  @override
  String get motionAddToLibrary => '加入动作库';

  @override
  String motionAddedToLibrary(String name) {
    return '已加入动作库：$name';
  }

  @override
  String errLibraryName(String name) {
    return '“$name”不能作为动作名称：请避免使用 / \\ : * ? \" < > |，以及开头或结尾的点。';
  }

  @override
  String errLibraryExists(String name) {
    return '库中已有名为“$name”的动作。';
  }

  @override
  String errLibraryMissing(String name) {
    return '库中已不再有名为“$name”的动作。';
  }

  @override
  String errLibraryIo(String detail) {
    return '无法读取或写入动作库：$detail';
  }

  @override
  String get barElastic => '松紧带';

  @override
  String get barElasticHint => '沿此边缝上松紧带：悬垂时会收拢抽褶。';

  @override
  String get barShirring => '松紧抽褶';

  @override
  String get barShirringHint => '横贯衣片、与此边平行的多行松紧线。';

  @override
  String get elasticTitle => '松紧带';

  @override
  String get elasticRatio => '松弛长度';

  @override
  String get elasticWidth => '宽度';

  @override
  String get shirringTitle => '松紧抽褶';

  @override
  String get shirringRows => '行数';

  @override
  String get shirringFirst => '首行距边';

  @override
  String get shirringGap => '行距';

  @override
  String get detailsTitle => '工艺细节';

  @override
  String detailElastic(String length, String width) {
    return '松紧带 · $length，宽 $width';
  }

  @override
  String get tpElastic => '松紧带';

  @override
  String get tpElasticBySize => '各尺码单件松紧带用量（cm）';

  @override
  String get errHasElastic => '这一段已有松紧带。';

  @override
  String get barTopstitch => '明线';

  @override
  String get barTopstitchHint => '沿此边的多行线迹，在正面可见。';

  @override
  String get topstitchTitle => '明线';

  @override
  String get topstitchRows => '行数';

  @override
  String get topstitchDistance => '距边';

  @override
  String get topstitchGap => '行距';

  @override
  String get topstitchStitch => '针距';

  @override
  String get threadNormal => '缝纫线';

  @override
  String get threadHeavy => '明线用线';

  @override
  String detailTopstitch(int rows, String distance, String stitch) {
    String _temp0 = intl.Intl.pluralLogic(
      rows,
      locale: localeName,
      other: '$rows 行',
      one: '1 行',
    );
    return '$_temp0 · 距边 $distance，针距 $stitch';
  }

  @override
  String get errOtherKind => '那是另一种工艺细节。';

  @override
  String get tpTopstitching => '明线';

  @override
  String get tpRows => '行数';

  @override
  String get tpRowDistance => '距边（mm）';

  @override
  String get tpRowGap => '行距（mm）';

  @override
  String get tpStitch => '针距（mm）';

  @override
  String get tpSpi => '每英寸针数';

  @override
  String get tpThread => '缝线';

  @override
  String get tpThreadNormal => '普通';

  @override
  String get tpThreadHeavy => '粗';

  @override
  String get tpElastics => '松紧带';

  @override
  String get tpRatio => '松弛长度（%）';

  @override
  String get tpElasticWidth => '宽度（mm）';

  @override
  String get tpRelaxed => '松弛（cm）';

  @override
  String get barInterfacing => '粘合衬';

  @override
  String get barInterfacingHint => '在整个衣片上粘烫粘合衬：更挺括，能保持形状。';

  @override
  String get barInterfacingBandHint => '沿此边粘烫一条粘合衬（贴边、腰头）。';

  @override
  String get interfacingTitle => '粘合衬';

  @override
  String get interfacingWidth => '衬条宽度';

  @override
  String get interfacingLight => '轻薄';

  @override
  String get interfacingMedium => '中等';

  @override
  String get interfacingHeavy => '厚重';

  @override
  String detailInterfacing(String weight, String area) {
    return '粘合衬，$weight · $area';
  }

  @override
  String get errNotClosed => '请在此衣片上使用闭合线条。';

  @override
  String get tpInterfacing => '粘合衬';

  @override
  String get tpInterfacingFabric => '类型';

  @override
  String get tpInterfacingWeight => '厚度';

  @override
  String get tpInterfacingArea => '面积（m²）';

  @override
  String get tpWoven => '有纺';

  @override
  String get tpNonWoven => '无纺';

  @override
  String get tpKnit => '针织';

  @override
  String get barQuilting => '绗缝';

  @override
  String get barQuiltingHint => '将衣片与填充棉一起绗缝：缝线之间会鼓起。';

  @override
  String get quiltingTitle => '绗缝';

  @override
  String get quiltingSpacing => '线距';

  @override
  String get quiltingLoft => '填充棉';

  @override
  String get quiltingDiamonds => '菱形';

  @override
  String get quiltingChannels => '直条';

  @override
  String detailQuilting(String pattern, String spacing, String loft) {
    return '$pattern绗缝 · 间距 $spacing，填充棉 $loft';
  }

  @override
  String get tpPadding => '填充棉';

  @override
  String get tpLoft => '蓬松厚度（mm）';

  @override
  String get tpPaddingWeight => '克重（g/m²）';

  @override
  String get tpQuilting => '绗缝';

  @override
  String get tpPatternKind => '花型';

  @override
  String get tpAngle => '角度（°）';

  @override
  String get tpSpacing => '间距（mm）';

  @override
  String get templateJeans => '牛仔裤';

  @override
  String get templateJeansBlurb => '牛仔布，五袋款，后育克，门襟和串带襻。';

  @override
  String get templateShorts => '短裤';

  @override
  String get templateShortsBlurb => '长裤原型，裤长在膝上一掌处。';

  @override
  String get libraryOpen => '从纸样库添加…';

  @override
  String get libraryManage => '纸样库';

  @override
  String get libraryManageSubtitle =>
      '你自己的纸样：重命名、导出、删除或导入。在项目中从服装卡片将服装保存到这里，再从这里将纸样添加到项目。';

  @override
  String get libraryTitle => '纸样库';

  @override
  String get librarySubtitle => '单击纸样即可添加到此项目，并按其人体制版。可从服装卡片将你自己的服装保存到这里。';

  @override
  String get libraryKindTops => '上装';

  @override
  String get libraryKindBottoms => '下装';

  @override
  String get libraryKindDresses => '连衣裙和半身裙';

  @override
  String get libraryKindAccessories => '配饰';

  @override
  String get libraryMine => '我的纸样';

  @override
  String get libraryMineEmpty => '暂无：从服装卡片保存服装（书签按钮），即可添加到其他项目。';

  @override
  String get libraryImport => '导入…';

  @override
  String get libraryTabMine => '库';

  @override
  String get libraryTabOnline => '在线';

  @override
  String get libraryOnlineSubtitle =>
      '来自 Rustle3D 网站的纸样，免费使用。单击即可添加：它会保留在“我的纸样”中，可离线使用。';

  @override
  String get libraryOnlineManageSubtitle =>
      '来自 Rustle3D 网站的纸样，免费使用。单击即可下载到“我的纸样”，可离线使用。';

  @override
  String get libraryOnlineEmpty => '暂无在线纸样。';

  @override
  String get libraryOnlineRetry => '重试';

  @override
  String get libraryOnlineNewer => '需要更新版本的 Rustle3D';

  @override
  String get libraryOnlineAdded => '已在“我的纸样”中';

  @override
  String get libraryOnlineUpdate => '有可用更新';

  @override
  String get libraryExport => '导出…';

  @override
  String get libraryPatternFiles => 'Rustle3D 纸样（.r3dp）';

  @override
  String libraryDeleteConfirm(String name) {
    return '从库中删除“$name”？已添加它的项目会保留其服装。';
  }

  @override
  String libraryReplaceConfirm(String name) {
    return '库中已有名为“$name”的纸样。要替换吗？';
  }

  @override
  String get libraryReplace => '替换';

  @override
  String get librarySave => '保存到纸样库';

  @override
  String get librarySaveTitle => '保存到纸样库';

  @override
  String get librarySaveName => '名称';

  @override
  String get librarySaveKind => '类别';

  @override
  String librarySaved(String name) {
    return '已保存到纸样库，名称为“$name”。';
  }

  @override
  String get busyLibraryAdd => '正在添加纸样';

  @override
  String get errLibraryNone => '尚未设置纸样库。';

  @override
  String errPatternExists(String name) {
    return '库中已有名为“$name”的纸样。';
  }

  @override
  String errPatternMissing(String name) {
    return '库中已不再有名为“$name”的纸样。';
  }

  @override
  String get templateSweatshirt => '卫衣';

  @override
  String get templateSweatshirtBlurb => '去掉帽子的连帽衫：圆领，袖口和下摆抽褶。';

  @override
  String get templateBodysuit => '婴儿连体衣';

  @override
  String get templateBodysuitBlurb => '汗布，短袖，裆下闭合，带腿口。';

  @override
  String get templatePyjama => '睡衣套装';

  @override
  String get templatePyjamaBlurb => '汗布上衣和裤子，上衣穿在裤子外面。';

  @override
  String get templatePyjamaTop => '睡衣上衣';

  @override
  String get templatePyjamaTopBlurb => '宽松，长袖，袖口抽褶。';

  @override
  String get templatePyjamaBottoms => '睡裤';

  @override
  String get templatePyjamaBottomsBlurb => '宽松，套穿式：松紧腰，裤脚敞口。';

  @override
  String get templateJoggingSuit => '运动套装';

  @override
  String get templateJoggingSuitBlurb => '束脚运动裤和穿在外面的卫衣：两件服装。';

  @override
  String get bodyAdult => '成人';

  @override
  String get bodyChild => '儿童';

  @override
  String get bodyAge => '年龄';

  @override
  String get bodyAgeYears => '岁';

  @override
  String get bodyGirl => '女孩';

  @override
  String get bodyBoy => '男孩';

  @override
  String get chartGirls => '女童';

  @override
  String get chartBoys => '男童';

  @override
  String get chartBabies => '婴儿';

  @override
  String get libraryKindChildren => '婴童';

  @override
  String presetGirls(String size) {
    return '女童 $size 岁';
  }

  @override
  String presetBoys(String size) {
    return '男童 $size 岁';
  }

  @override
  String presetBaby(String months) {
    return '婴儿 $months 个月';
  }

  @override
  String get newProjectTitle => '新建项目';

  @override
  String get kindWorn => '服装';

  @override
  String get kindWornBlurb => '穿着类：悬垂在人体上';

  @override
  String get kindObject => '物件';

  @override
  String get kindObjectBlurb => '无人体：包、靠垫、配饰';

  @override
  String get garmentSizes => '成衣尺寸';

  @override
  String get templateCushion => '靠垫';

  @override
  String get templateCushionBlurb => '两块方布四周缝合，填充。';

  @override
  String sizeYears(String age) {
    return '$age 岁';
  }

  @override
  String sizeMonths(String months) {
    return '$months 个月';
  }

  @override
  String get bodySize => '尺码';

  @override
  String get silhouette => '体型';

  @override
  String get silhouetteBalanced => '标准';

  @override
  String get silhouetteBalancedHint => '尺码表的比例';

  @override
  String get silhouetteHourglass => '沙漏形';

  @override
  String get silhouetteHourglassHint => '腰线明显';

  @override
  String get silhouettePear => '梨形';

  @override
  String get silhouettePearHint => '臀围大于胸围';

  @override
  String get silhouetteStraight => '直筒形';

  @override
  String get silhouetteStraightHint => '腰线不明显，臀部较窄';

  @override
  String get silhouetteRound => '圆润形';

  @override
  String get silhouetteRoundHint => '腰部较丰满';

  @override
  String get silhouetteInverted => '倒三角形';

  @override
  String get silhouetteInvertedHint => '胸部宽阔，臀部较窄';

  @override
  String get silhouetteSlim => '偏瘦';

  @override
  String get silhouetteSlimHint => '比该年龄的尺码表更瘦';

  @override
  String get silhouetteSturdy => '偏壮';

  @override
  String get silhouetteSturdyHint => '比该年龄的尺码表更壮';

  @override
  String get myBodies => '我的人体';

  @override
  String get myBodiesTip => '从你保存的人体开始';

  @override
  String chartMeasurements(String chart) {
    return '$chart尺码表的尺寸：可按需修改。';
  }

  @override
  String get typedMeasurements => '你的尺寸。';

  @override
  String typedNearestSize(String size) {
    return '你的尺寸对应 $size 码。';
  }

  @override
  String nearestSizeOn(String size, String chart) {
    return '最接近的尺码：$size（$chart）';
  }

  @override
  String get stuffing => '填充';

  @override
  String get stuffingNone => '无';

  @override
  String get stuffingFirm => '饱满';

  @override
  String get stuffingHint => '只有四周完全闭合的部分才会填充（靠垫、玩偶）；敞口的包保持其缝合线形成的形状。';

  @override
  String get objectTitle => '物件';

  @override
  String get objectSubtitle => '无人体：在 3D 中物件无重力地悬浮，保持其缝合线形成的形状。';

  @override
  String get objectWear => '穿到人体上';

  @override
  String get objectMade => '项目现在是物件：无人体，3D 中无重力。';

  @override
  String get bodyMenuObject => '设为物件（无人体）';

  @override
  String get errObject => '此项目是物件，没有人体：请先将其穿到人体上。';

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
  String get sizeSystemTip => '尺码的写法：欧码（38）、美码（6）、英码（10）或字母（M）。下次会记住。';

  @override
  String get unitsTip => '长度单位为厘米或英寸。下次会记住。';

  @override
  String get versions => '版本';

  @override
  String get versionsTip => '保存项目当前状态，或回到已保存的版本';

  @override
  String get versionsHint =>
      '尝试新改动前先保存一个版本：单击一下即可让项目回到该版本。回退时，项目当前状态也会保存为一个版本。';

  @override
  String get versionName => '名称（可选）';

  @override
  String get versionSave => '保存版本';

  @override
  String get versionsNone => '尚无版本。';

  @override
  String versionBefore(String name) {
    return '回到“$name”之前';
  }

  @override
  String get versionRestore => '回退';

  @override
  String versionRestoreConfirm(String name) {
    return '回到“$name”？项目当前状态会保存为一个版本，不会丢失任何内容。';
  }

  @override
  String versionRestored(String name) {
    return '已回到“$name”。离开时的状态保存在“版本”中。';
  }

  @override
  String errVersionMissing(String id) {
    return '此项目没有版本 $id。';
  }

  @override
  String get measureFabric => '测量我的面料…';

  @override
  String get measuredFabricInUse => '实测面料';

  @override
  String get measureFabricTitle => '我的面料（实测）';

  @override
  String get measureFabricIntro => '均为可选：留空的项保留面料原值。';

  @override
  String measureFitted(String values) {
    return '悬垂中使用：$values';
  }

  @override
  String get measureWeighed => '克重';

  @override
  String get measureWeighedHow => '称量一块 20 × 20 cm 或更大的矩形布。';

  @override
  String get measureStretchWarp => '经向拉伸';

  @override
  String get measureStretchWeft => '纬向拉伸';

  @override
  String get measureStretchBias => '斜向拉伸';

  @override
  String get measureStretchHow => '悬挂一条 5 cm 宽、带两个相距 20 cm 标记的布条，然后在底部挂上砝码。';

  @override
  String get measureBendWarp => '经向弯曲';

  @override
  String get measureBendWeft => '纬向弯曲';

  @override
  String get measureBendHow => '将布条推出桌边，直到其末端下垂约为伸出长度的一半。';

  @override
  String get measureLength => '长度';

  @override
  String get measureWidth => '宽度';

  @override
  String get measureMass => '重量';

  @override
  String get measureMarks => '标记间距';

  @override
  String get measureMarksUnloaded => '标记间距（无砝码）';

  @override
  String measureLoad(int n) {
    return '砝码 $n';
  }

  @override
  String get measureOverhang => '伸出长度';

  @override
  String get measureDrop => '末端下垂';

  @override
  String get measureFitStretch => '拉伸';

  @override
  String get measureFitShear => '剪切';

  @override
  String get measureFitBending => '弯曲';

  @override
  String measureIncomplete(String tests) {
    return '请填写这些测试的全部读数，或全部留空：$tests。';
  }

  @override
  String get measureUse => '使用';

  @override
  String get measureForget => '清除';

  @override
  String get errNotStretched => '布条必须在至少一个砝码下伸长。';

  @override
  String errFitted(String value, String min, String max) {
    return '这些读数得出 $value，超出面料可能的范围（$min–$max）：请检查。';
  }

  @override
  String get errBiasTooStiff => '斜向布条的伸长小于经纬向所允许的值：请检查其读数。';

  @override
  String get errTooLimp => '布条太软，几乎直接垂下：请少推出一些。';

  @override
  String get poseTitle => '姿势';

  @override
  String get poseMenu => '姿势…';

  @override
  String get poseSubtitle => '用滑块弯曲虚拟人的关节。拖动时 3D 视图会实时跟随，松开滑块即设定姿势。';

  @override
  String get poseNote => '姿势会取代任何动作。在 3D 视图的菜单中选择动作可让虚拟人重新动起来；“静止”则保持当前姿势。';

  @override
  String get posePresets => '预设姿势';

  @override
  String get poseStanding => '站立';

  @override
  String get poseArmsDown => '手臂下垂';

  @override
  String get poseKneeLeft => '左膝弯曲';

  @override
  String get poseKneeRight => '右膝弯曲';

  @override
  String get poseSitting => '坐姿';

  @override
  String get poseReset => '重置姿势';

  @override
  String get poseMirror => '左右对称';

  @override
  String get poseResting => '自然站立';

  @override
  String get poseCustom => '已设姿势';

  @override
  String get poseGroupLeftLeg => '左腿';

  @override
  String get poseGroupRightLeg => '右腿';

  @override
  String get poseGroupSpine => '脊柱';

  @override
  String get poseGroupLeftArm => '左臂';

  @override
  String get poseGroupRightArm => '右臂';

  @override
  String get poseGroupNeck => '颈部';

  @override
  String get poseHipFlex => '大腿前摆';

  @override
  String get poseHipAbduct => '腿外展';

  @override
  String get poseHipRotate => '腿旋转';

  @override
  String get poseKnee => '膝';

  @override
  String get poseAnkle => '踝';

  @override
  String get poseSpineBend => '前屈';

  @override
  String get poseSpineSide => '向左侧弯';

  @override
  String get poseSpineTwist => '向左扭转';

  @override
  String get poseShoulderRaise => '手臂外展';

  @override
  String get poseShoulderForward => '手臂前摆';

  @override
  String get poseElbow => '肘';

  @override
  String get poseNeckFlex => '头前倾';
}
