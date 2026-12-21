import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

/// 构建 prism_ui 的 [prism.ThemeData]，供 PrismApp/Theme 注入。
///
/// 取色统一走 [prism.seededColorScheme]（FlClash 的做法），保证卡片/状态色
/// 与表面四档层级（page/card/block/inset）和官方一致。
abstract final class PrismTheme {
  static const List<prism.ColorStyle> colorStyles = [
    prism.ColorStyle.vivid,
    prism.ColorStyle.tinted,
    prism.ColorStyle.soft,
    prism.ColorStyle.monochrome,
  ];

  static const List<String> colorStyleLabels = ['鲜明', '柔和', '温润', '极简'];

  static const List<String> colorStyleDescriptions = [
    '主色鲜明，表面接近中性灰（FlClash 默认）',
    '表面带一丝主色色相，整体更柔和',
    '主色更稳重，表面保持中性灰',
    '完全灰度，仅保留必要的层级对比',
  ];

  /// 控件密度选项：0 自动（桌面紧凑、移动标准）/ 1 标准 / 2 紧凑
  static const List<String> tapTargetLabels = ['自动', '标准', '紧凑'];

  static prism.ColorStyle styleOf(int index) =>
      colorStyles.elementAtOrNull(index) ?? prism.ColorStyle.vivid;

  static prism.TapTargetSize? tapTargetOf(int index) => switch (index) {
    1 => prism.TapTargetSize.padded,
    2 => prism.TapTargetSize.shrinkWrap,
    _ => null,
  };

  static prism.ThemeData? _light;
  static prism.ThemeData? _dark;
  static prism.ColorScheme? _lightScheme;
  static prism.ColorScheme? _darkScheme;
  static int _seedKey = 0;
  static int _styleKey = 0;
  static int _tapTargetKey = 0;
  static String? _fontFamilyKey;
  static List<String>? _fontFallbackKey;
  static FontWeight? _fontWeightKey;
  static bool _hasBuilt = false;

  static void build({
    required Color seedColor,
    String? fontFamily,
    List<String>? fontFamilyFallback,
    FontWeight? fontWeight,
    int colorStyle = 0,
    int tapTarget = 0,
  }) {
    final key = seedColor.toARGB32();
    // 只有 FontWeight.normal 时沿用 AppTextStyle 自身层级；其余档位全局覆盖
    final weight = fontWeight == FontWeight.normal ? null : fontWeight;
    if (_hasBuilt &&
        key == _seedKey &&
        colorStyle == _styleKey &&
        tapTarget == _tapTargetKey &&
        fontFamily == _fontFamilyKey &&
        listEquals(fontFamilyFallback, _fontFallbackKey) &&
        weight == _fontWeightKey) {
      return;
    }
    _hasBuilt = true;
    _seedKey = key;
    _styleKey = colorStyle;
    _tapTargetKey = tapTarget;
    _fontFamilyKey = fontFamily;
    _fontFallbackKey = fontFamilyFallback;
    _fontWeightKey = weight;
    final style = styleOf(colorStyle);
    final tap = tapTargetOf(tapTarget);
    final rawLight = prism.seededColorScheme(
      seedColor: seedColor,
      brightness: Brightness.light,
      style: style,
    );
    final rawDark = prism.seededColorScheme(
      seedColor: seedColor,
      brightness: Brightness.dark,
      style: style,
    );
    // FlClash 原始中性色带主色相，橙色/粉色下容易发褐发脏：统一降低表面与
    // 文字/描边的彩度，保留轻微色板倾向，得到干净的中性表面层级
    Color mute(Color color, [double scale = 0.3]) {
      final hsl = HSLColor.fromColor(color);
      return hsl.withSaturation(hsl.saturation * scale).toColor();
    }

    final lightCard = mute(rawLight.surfaceContainerLow, 0.22);
    final lightPage = mute(prism.SurfaceLevel.page.colorOf(rawLight), 0.22);
    final lightInset = mute(rawLight.surfaceContainerHighest, 0.22);
    final light = rawLight.copyWith(
      surface: lightCard,
      surfaceBright: lightCard,
      surfaceContainerLowest: _lightenSurface(lightCard, 0.5),
      surfaceContainerLow: lightCard,
      surfaceContainer: lightPage,
      surfaceContainerHigh: lightPage,
      surfaceContainerHighest: lightInset,
      onSurface: mute(rawLight.onSurface),
      onSurfaceVariant: mute(rawLight.onSurfaceVariant),
      outline: mute(rawLight.outline, 0.35),
      outlineVariant: mute(rawLight.outlineVariant),
      inverseSurface: mute(rawLight.inverseSurface),
      onInverseSurface: mute(rawLight.onInverseSurface),
    );

    final darkCard = mute(rawDark.surfaceContainerLow, 0.22);
    final darkPage = mute(prism.SurfaceLevel.page.colorOf(rawDark), 0.22);
    final darkBlock = mute(rawDark.surfaceContainerHigh, 0.22);
    final darkInset = mute(rawDark.surfaceContainerHighest, 0.22);
    final dark = rawDark.copyWith(
      surface: darkPage,
      surfaceBright: darkBlock,
      surfaceContainerLowest: darkPage,
      surfaceContainerLow: darkCard,
      surfaceContainer: darkCard,
      surfaceContainerHigh: darkBlock,
      surfaceContainerHighest: darkInset,
      onSurface: mute(rawDark.onSurface),
      onSurfaceVariant: mute(rawDark.onSurfaceVariant),
      outline: mute(rawDark.outline, 0.35),
      outlineVariant: mute(rawDark.outlineVariant),
      inverseSurface: mute(rawDark.inverseSurface),
      onInverseSurface: mute(rawDark.onInverseSurface),
    );
    _lightScheme = light;
    _darkScheme = dark;
    _light = prism.ThemeData(
      colorScheme: light,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      fontWeight: weight,
      tapTargetSize: tap,
    );
    _dark = prism.ThemeData(
      colorScheme: dark,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      fontWeight: weight,
      tapTargetSize: tap,
    );
  }

  static Color _lightenSurface(Color color, double amount) =>
      Color.lerp(color, const Color(0xFFFFFFFF), amount)!;

  static prism.ThemeData of(Brightness brightness) =>
      brightness == Brightness.dark ? _dark! : _light!;

  static prism.ColorScheme schemeOf(Brightness brightness) =>
      brightness == Brightness.dark ? _darkScheme! : _lightScheme!;

  /// 页面底色（比卡片更深，用于容纳内容卡片）
  static Color pageColorOf(Brightness brightness) =>
      prism.SurfaceLevel.page.colorOf(schemeOf(brightness));

  /// 卡片底色（比页面底色更浅的干净中性表面）
  static Color cardColorOf(Brightness brightness) =>
      prism.SurfaceLevel.card.colorOf(schemeOf(brightness));
}
