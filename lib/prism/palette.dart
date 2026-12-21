import 'package:flutter/widgets.dart';

/// FlClash 风格预设色板。
///
/// 前 9 个来自 FlClash 官方 `defaultPrimaryColors`（默认主色为暖橙 0xFFF04D13），
/// 最后一项保留 B 站品牌粉。
class PrismPalette {
  final String label;
  final Color color;

  const PrismPalette(this.label, this.color);

  static const List<PrismPalette> values = [
    PrismPalette('暖橙', Color(0xFFF04D13)),
    PrismPalette('晴空蓝', Color(0xFF007AFF)),
    PrismPalette('紫罗兰', Color(0xFFCB30E0)),
    PrismPalette('玫红', Color(0xFFFF2D55)),
    PrismPalette('绯红', Color(0xFFFF383C)),
    PrismPalette('杏橙', Color(0xFFFF8D28)),
    PrismPalette('明黄', Color(0xFFFFCC00)),
    PrismPalette('青草绿', Color(0xFF34C759)),
    PrismPalette('石墨灰', Color(0xFF8E8E93)),
    PrismPalette('B站粉', Color(0xFFFB7299)),
  ];

  static PrismPalette of(int index) =>
      values.elementAtOrNull(index) ?? values.first;
}
