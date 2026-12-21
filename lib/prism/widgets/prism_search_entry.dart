import 'package:flutter/widgets.dart';
import 'package:prism_ui/icons/icons.dart';
import 'package:prism_ui/prism_ui.dart';

/// 仿 FlClash SearchField 外形的胶囊搜索入口（点击跳转，不直接输入）。
class PrismSearchEntry extends StatelessWidget {
  const PrismSearchEntry({
    super.key,
    required this.hint,
    required this.onTap,
    this.height = 44,
    this.glyph = Glyphs.search,
    this.fill,
  });

  final Widget hint;
  final VoidCallback onTap;
  final double height;
  final Glyph glyph;

  /// 为空时使用上一档表面色；传入透明色可嵌在其它悬浮胶囊内部。
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return SizedBox(
      height: height,
      child: PressSurface(
        fill: fill ?? context.raisedSurfaceLevel.colorOf(colorScheme),
        shape: AppShape.all(AppCorner.full),
        onPressed: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            GlyphIcon(glyph, size: 20, color: colorScheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(child: hint),
          ],
        ),
      ),
    );
  }
}
