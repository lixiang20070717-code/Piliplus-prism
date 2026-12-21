import 'package:prism_ui/icons/icons.dart';

export 'package:prism_ui/icons/icons.dart';

export 'package:PiliPlus/prism/app_glyphs.dart';

/// PiliPlus 导航所需的额外 Glyph（AppGlyphs 中没有 home / 动态 语义）。
abstract final class PiliGlyphs {
  static const home = Glyph([
    GlyphPolyline([
      GlyphVertex(3.2, 11.2, 1.2),
      GlyphVertex(12, 3.6, 1.4),
      GlyphVertex(20.8, 11.2, 1.2),
    ]),
    GlyphPolyline([
      GlyphVertex(5.4, 9.6, 1),
      GlyphVertex(5.4, 19.6, 2.2),
      GlyphVertex(18.6, 19.6, 2.2),
      GlyphVertex(18.6, 9.6, 1),
    ]),
    GlyphPolyline([
      GlyphVertex(9.8, 20, 1.4),
      GlyphVertex(9.8, 14.4, 1.2),
      GlyphVertex(14.2, 14.4, 1.2),
      GlyphVertex(14.2, 20, 1.4),
    ], role: GlyphRole.detail),
  ]);

  static const dynamics = Glyph([
    GlyphCircle(12, 12, 8.6),
    GlyphCircle(12, 12, 4.8, role: GlyphRole.detail),
    GlyphCircle(12, 12, 1.4, role: GlyphRole.detail),
  ]);

  // ── 「我的」页头部与消息入口的线性圆角图标（SF Symbols / Material 圆角风格）──

  /// 消息通知：圆角线性铃铛 + 底部铃舌。
  static const bell = Glyph([
    GlyphPath(
      'M 5.2 16.8 C 6.3 15.7 6.9 14.4 6.9 12.6 L 6.9 11 C 6.9 7.6 9.1 5.1 12 5.1 C 14.9 5.1 17.1 7.6 17.1 11 L 17.1 12.6 C 17.1 14.4 17.7 15.7 18.8 16.8 Z',
    ),
    GlyphPath(
      'M 10.2 19 C 10.6 19.9 11.2 20.4 12 20.4 C 12.8 20.4 13.4 19.9 13.8 19',
      role: GlyphRole.detail,
    ),
  ]);

  /// 评论记录：圆角对话气泡 + 左下尾巴 + 两行文本线。
  static const comment = Glyph([
    GlyphBox(3.6, 4.4, 20.4, 17.3, 4.2),
    GlyphPath(
      'M 8.4 17.2 L 6.5 20.4 C 6.2 20.95 6.7 21.35 7.25 21.05 L 11.6 17.2',
    ),
    GlyphPolyline([
      GlyphVertex(7.7, 8.9),
      GlyphVertex(16.3, 8.9),
    ], role: GlyphRole.detail),
    GlyphPolyline([
      GlyphVertex(7.7, 12.3),
      GlyphVertex(13.3, 12.3),
    ], role: GlyphRole.detail),
  ]);

  static const _incognitoShapes = <GlyphShape>[
    // 礼帽帽冠与微微上翘的帽檐
    GlyphPath('M 7.5 10.1 C 8 7.1 9.6 4.8 12 4.8 C 14.4 4.8 16 7.1 16.5 10.1'),
    GlyphPath('M 4.2 11.2 C 7 10.4 17 10.4 19.8 11.2'),
    // 圆框眼镜与鼻梁
    GlyphCircle(8.4, 15.9, 2.5),
    GlyphCircle(15.6, 15.9, 2.5),
    GlyphPath('M 10.9 15.5 C 11.3 15.1 12.7 15.1 13.1 15.5'),
  ];

  /// 无痕模式：礼帽 + 圆框眼镜。
  static const incognito = Glyph(_incognitoShapes);

  /// 退出无痕：无痕图标加一条斜杠。
  static const incognitoOff = Glyph([
    ..._incognitoShapes,
    GlyphPolyline([
      GlyphVertex(4.4, 19.8),
      GlyphVertex(19.6, 4.2),
    ], role: GlyphRole.line),
  ]);

  /// 切换账号：两个错落的人物剪影（SF Symbols person.2 风格）。
  static const switchAccount = Glyph([
    GlyphCircle(9.2, 8.3, 3.2),
    GlyphPath(
      'M 3.6 19.4 C 3.6 16.1 6 13.9 9.2 13.9 C 12.4 13.9 14.8 16.1 14.8 19.4',
    ),
    GlyphCircle(16.4, 8.8, 2.5, role: GlyphRole.detail),
    GlyphPath(
      'M 16.4 13.9 C 18.6 14.3 20.1 16.2 20.4 18.8',
      role: GlyphRole.detail,
    ),
  ]);

  /// 深色主题：线性新月。
  static const moon = Glyph([
    GlyphPath(
      'M 12 3 C 7.03 3 3 7.03 3 12 C 3 16.97 7.03 21 12 21 C 16.97 21 21 16.97 21 12 C 21 11.54 20.96 11.08 20.9 10.64 C 19.92 12.01 18.32 12.9 16.5 12.9 C 13.52 12.9 11.1 10.48 11.1 7.5 C 11.1 5.69 11.99 4.08 13.36 3.1 C 12.92 3.04 12.46 3 12 3 Z',
    ),
  ]);

  /// 跟随系统：圆环内右半实心（明暗各半）。
  static const themeAuto = Glyph([
    GlyphCircle(12, 12, 8.8),
    GlyphPath(
      'M 12 3.2 C 16.86 3.2 20.8 7.14 20.8 12 C 20.8 16.86 16.86 20.8 12 20.8 Z',
      role: GlyphRole.line,
      solid: true,
    ),
  ]);
}
