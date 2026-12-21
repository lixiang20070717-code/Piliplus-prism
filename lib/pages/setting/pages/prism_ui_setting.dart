import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/prism/glyphs.dart';
import 'package:PiliPlus/prism/theme.dart';
import 'package:PiliPlus/prism/widgets/prism_palette_picker.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/font_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/icons/icons.dart' as prism_icons;
import 'package:prism_ui/prism_ui.dart' as prism;

/// Prism UI（FlClash 风格组件库）样式调节页。
///
/// 可调项：预设色板、色彩风格、字体样式（字体 / 字重 / 字号）、控件密度，
/// 并带实时预览。
class PrismUiSettingPage extends StatefulWidget {
  const PrismUiSettingPage({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  State<PrismUiSettingPage> createState() => _PrismUiSettingPageState();
}

class _PrismUiSettingPageState extends State<PrismUiSettingPage> {
  static final int _normalWeightIndex = FontWeight.values.indexOf(
    FontWeight.normal,
  );
  static const List<String> _weightLabels = [
    '极细',
    '纤细',
    '细体',
    '常规',
    '中等',
    '半粗',
    '粗体',
    '特粗',
    '极粗',
  ];

  late int _palette = Pref.prismPalette;
  late int _colorStyle = Pref.prismColorStyle;
  late int _tapTarget = Pref.prismTapTarget;
  late AppFont _appFont = FontUtils.appFont;
  late int _weightIndex = FontWeight.values.indexOf(Pref.appFontWeight);
  late double _scale = Pref.defaultTextScale;
  bool _dynamicColor = Pref.dynamicColor;
  bool _previewOn = true;

  void _apply() => Get.updateMyAppTheme();

  void _onPalette(int index) {
    setState(() {
      _palette = index;
      // 预设色板与动态取色互斥：选了色板就关闭壁纸取色
      _dynamicColor = false;
    });
    GStorage.setting.put(SettingBoxKey.dynamicColor, false);
    GStorage.setting
        .put(SettingBoxKey.prismPalette, index)
        .whenComplete(_apply);
  }

  void _onColorStyle(int index) {
    setState(() => _colorStyle = index);
    GStorage.setting
        .put(SettingBoxKey.prismColorStyle, index)
        .whenComplete(_apply);
  }

  void _onTapTarget(int index) {
    setState(() => _tapTarget = index);
    GStorage.setting
        .put(SettingBoxKey.prismTapTarget, index)
        .whenComplete(_apply);
  }

  void _onFont(FontStyleOption option) {
    final value = (fontFamily: option.family, isCustom: false);
    if (value == FontUtils.appFont) return;
    if (FontUtils.isCustom) FontUtils.removeFontIfExists();
    FontUtils.appFont = value;
    setState(() => _appFont = value);
    if (option.family == null) {
      GStorage.setting.delete(SettingBoxKey.appFont).whenComplete(_apply);
    } else {
      GStorage.setting
          .put(SettingBoxKey.appFont, option.family)
          .whenComplete(_apply);
    }
  }

  void _onWeightChanged(double value) {
    final index = value.round().clamp(0, 8);
    if (index != _weightIndex) {
      setState(() => _weightIndex = index);
    }
  }

  void _onWeightCommit(double value) {
    final index = value.round().clamp(0, 8);
    if (index != _weightIndex) {
      setState(() => _weightIndex = index);
    }
    GStorage.setting
        .put(SettingBoxKey.appFontWeightV2, index)
        .whenComplete(_apply);
  }

  void _onScaleChanged(double value) {
    final scale = double.parse(value.toStringAsFixed(2));
    if (scale != _scale) {
      setState(() => _scale = scale);
    }
  }

  void _onScaleCommit(double value) {
    final scale = double.parse(value.toStringAsFixed(2));
    if (scale != _scale) {
      setState(() => _scale = scale);
    }
    GStorage.setting
        .put(SettingBoxKey.defaultTextScale, scale)
        .whenComplete(_apply);
  }

  void _openSystemFonts() {
    Get.toNamed('/fontSetting')?.whenComplete(() {
      if (!mounted) return;
      setState(() {
        _appFont = FontUtils.appFont;
        _weightIndex = FontWeight.values.indexOf(Pref.appFontWeight);
        _scale = Pref.defaultTextScale;
      });
    });
  }

  void _reset() {
    const defaultFont = (fontFamily: null, isCustom: false);
    if (FontUtils.appFont != defaultFont) {
      if (FontUtils.isCustom) FontUtils.removeFontIfExists();
      FontUtils.appFont = defaultFont;
    }
    setState(() {
      _palette = 0;
      _colorStyle = 0;
      _tapTarget = 0;
      _appFont = defaultFont;
      _weightIndex = _normalWeightIndex;
      _scale = 1.0;
    });
    GStorage.setting
        .putAll({
          SettingBoxKey.prismPalette: 0,
          SettingBoxKey.prismColorStyle: 0,
          SettingBoxKey.prismTapTarget: 0,
          SettingBoxKey.appFontWeightV2: _normalWeightIndex,
          SettingBoxKey.defaultTextScale: 1.0,
        })
        .whenComplete(_apply);
    GStorage.setting.delete(SettingBoxKey.appFont);
  }

  TextStyle _captionStyle(BuildContext context, ColorScheme scheme) =>
      prism.AppTextStyle.footnote
          .of(context)
          .copyWith(color: scheme.onSurfaceVariant);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return SimpleScaffold(
      appBar: widget.showAppBar ? AppBar(title: const Text('Prism UI 设置')) : null,
      body: ListView(
        padding: EdgeInsets.only(bottom: bottom + 100),
        children: [
          const SizedBox(height: 4),
          // ── 预设色板 ──
          const prism.ListHeader(
            title: '预设色板',
            caption: '与 FlClash 相同的取色与四档表面层级，点击立即生效',
            atTop: true,
          ),
          Padding(
            padding: const .symmetric(horizontal: 16),
            child: prism.Card(
              radius: prism.AppCorner.xl,
              padding: const .all(16),
              child: PrismPalettePicker(
                selected: _palette,
                onSelected: _onPalette,
              ),
            ),
          ),
          if (_dynamicColor)
            Padding(
              padding: const .fromLTRB(20, 10, 20, 0),
              child: Text(
                '当前开启了「壁纸动态取色」，预设色板暂未生效；点选任意色板会自动切换为预设方案。',
                style: _captionStyle(context, scheme),
              ),
            ),
          // ── 色彩风格 ──
          const prism.ListHeader(
            title: '色彩风格',
            caption: '控制主色明度与表面是否带色相，对应 prism_ui 的 ColorStyle',
          ),
          Padding(
            padding: const .symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                prism.SegmentedControl<int>(
                  segments: [
                    for (var i = 0; i < PrismTheme.colorStyleLabels.length; i++)
                      (i, PrismTheme.colorStyleLabels[i]),
                  ],
                  value: _colorStyle,
                  onChanged: _onColorStyle,
                ),
                const SizedBox(height: 10),
                Text(
                  PrismTheme.colorStyleDescriptions[_colorStyle],
                  style: _captionStyle(context, scheme),
                ),
              ],
            ),
          ),
          // ── 字体样式 ──
          const prism.ListHeader(
            title: '字体样式',
            caption: '全局字体、字重与字号；内置主流开源字体，修改后立即生效',
          ),
          Padding(
            padding: const .symmetric(horizontal: 16),
            child: _buildFontCard(context, scheme),
          ),
          // ── 控件密度 ──
          const prism.ListHeader(
            title: '控件密度',
            caption: '调整按钮、开关等组件的触控目标大小',
          ),
          Padding(
            padding: const .symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                prism.SegmentedControl<int>(
                  segments: [
                    for (var i = 0; i < PrismTheme.tapTargetLabels.length; i++)
                      (i, PrismTheme.tapTargetLabels[i]),
                  ],
                  value: _tapTarget,
                  onChanged: _onTapTarget,
                ),
                const SizedBox(height: 10),
                Text(
                  switch (_tapTarget) {
                    1 => '标准：至少 48dp 触控目标，移动端默认',
                    2 => '紧凑：缩小点击热区，桌面端默认',
                    _ => '自动：桌面端紧凑、移动端标准',
                  },
                  style: _captionStyle(context, scheme),
                ),
              ],
            ),
          ),
          // ── 实时预览 ──
          const prism.ListHeader(title: '实时预览', caption: '下方控件随上方选项即时变化'),
          Padding(
            padding: const .symmetric(horizontal: 16),
            child: _buildPreview(theme),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              prism.TonalButton(
                glyph: AppGlyphs.reset,
                label: '恢复默认',
                onPressed: _reset,
              ),
              prism.TonalButton(
                glyph: AppGlyphs.palette,
                label: '更多主题设置（深浅模式 / 动态取色）',
                onPressed: () => Get.toNamed('/colorSetting'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFontCard(BuildContext context, ColorScheme scheme) {
    final captionStyle = _captionStyle(context, scheme);
    final weightValue = (_weightIndex + 1) * 100;
    return prism.Card(
      radius: prism.AppCorner.xl,
      padding: const .all(14),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 10.0;
              final tileWidth = (constraints.maxWidth - spacing) / 2;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final option in FontUtils.fontStyleOptions)
                    SizedBox(
                      width: tileWidth,
                      child: _buildFontTile(context, scheme, option),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          _buildFontSlider(
            context,
            scheme,
            title: '字重',
            value: 'w$weightValue · ${_weightLabels[_weightIndex]}',
            slider: prism.Slider(
              value: _weightIndex.toDouble(),
              min: 0,
              max: 8,
              divisions: 8,
              label: 'w$weightValue',
              onChanged: _onWeightChanged,
              onChangeEnd: _onWeightCommit,
            ),
          ),
          const SizedBox(height: 6),
          _buildFontSlider(
            context,
            scheme,
            title: '字号',
            value: _scale == 1.0
                ? '100% · 默认'
                : '${(_scale * 100).round()}%',
            slider: prism.Slider(
              value: _scale,
              min: 0.85,
              max: 1.6,
              divisions: 15,
              label: '${(_scale * 100).round()}%',
              onChanged: _onScaleChanged,
              onChangeEnd: _onScaleCommit,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '苹方为 Apple 系统字体：iOS / macOS 直接调用系统苹方，Android 与桌面端自动回退到内置开源的思源黑体（Noto Sans SC）。内置字体已按常用字集精简，生僻字由系统字体补齐；字重按所选字体支持的档位就近匹配。',
            style: captionStyle,
          ),
          const SizedBox(height: 10),
          Align(
            alignment: .centerLeft,
            child: prism.TonalButton(
              glyph: AppGlyphs.font,
              label: '系统字体 / 导入字体',
              onPressed: _openSystemFonts,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFontTile(
    BuildContext context,
    ColorScheme scheme,
    FontStyleOption option,
  ) {
    final selected = _appFont.fontFamily == option.family;
    final previewStyle = prism.AppTextStyle.subheadline
        .of(context)
        .copyWith(
          fontFamily: option.resolvedFamily,
          fontSize: 17,
          height: 1.3,
          fontWeight: FontWeight.w500,
          color: selected ? scheme.primary : scheme.onSurface,
        );
    final noteStyle = prism.AppTextStyle.caption1
        .of(context)
        .copyWith(color: scheme.onSurfaceVariant, fontSize: 11, height: 1.35);
    return prism.PressSurface(
      fill: selected
          ? scheme.primary.withValues(alpha: 0.12)
          : scheme.surfaceContainerHighest.withValues(alpha: 0.55),
      shape: prism.AppShape.all(prism.AppCorner.md),
      side: BorderSide(
        color: selected
            ? scheme.primary.withValues(alpha: 0.75)
            : scheme.outlineVariant.withValues(alpha: 0.55),
        width: selected ? 1.4 : 1,
      ),
      onPressed: () => _onFont(option),
      padding: const .fromLTRB(12, 10, 10, 10),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  option.label,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: previewStyle,
                ),
              ),
              if (selected)
                prism_icons.GlyphIcon(
                  prism_icons.Glyphs.check,
                  size: 16,
                  color: scheme.primary,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            option.note,
            maxLines: 1,
            overflow: .ellipsis,
            style: noteStyle,
          ),
        ],
      ),
    );
  }

  Widget _buildFontSlider(
    BuildContext context,
    ColorScheme scheme, {
    required String title,
    required String value,
    required Widget slider,
  }) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Padding(
          padding: const .symmetric(horizontal: 2),
          child: Row(
            children: [
              Text(
                title,
                style: prism.AppTextStyle.subheadline
                    .of(context, emphasized: true)
                    .copyWith(color: scheme.onSurface),
              ),
              const Spacer(),
              Text(
                value,
                style: prism.AppTextStyle.footnote
                    .of(context)
                    .copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        slider,
      ],
    );
  }

  Widget _buildPreview(ThemeData theme) {
    final scheme = theme.colorScheme;
    return prism.Card(
      radius: prism.AppCorner.xl,
      padding: const .all(16),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Row(
            children: [
              prism_icons.GlyphIcon(
                AppGlyphs.sparkle,
                size: 22,
                color: scheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: .min,
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      '组件预览',
                      style: prism.AppTextStyle.headline
                          .of(context, emphasized: true)
                          .copyWith(color: scheme.onSurface),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '卡片、开关、进度条、标签与按钮',
                      style: _captionStyle(context, scheme),
                    ),
                  ],
                ),
              ),
              prism.Switch(
                value: _previewOn,
                onChanged: (v) => setState(() => _previewOn = v),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const prism.LinearProgressIndicator(value: 0.62, minHeight: 5),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              prism.Chip(label: '首页', selected: true, onPressed: () {}),
              prism.Chip(label: '动态', onPressed: () {}),
              prism.Chip(label: '我的', onPressed: () {}),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              prism.FilledButton(
                onPressed: () {},
                child: const Text('主要操作'),
              ),
              prism.TextButton(
                onPressed: () {},
                child: const Text('次要操作'),
              ),
              prism.TonalButton(
                glyph: AppGlyphs.search,
                label: '胶囊按钮',
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
