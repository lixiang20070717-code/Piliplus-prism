import 'package:PiliPlus/prism/palette.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/icons/icons.dart';
import 'package:prism_ui/prism_ui.dart';

/// FlClash 预设色板选择器：色块 + 标签，选中项带对勾。
class PrismPalettePicker extends StatelessWidget {
  const PrismPalettePicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    const checkColor = Color(0xFFFFFFFF);
    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: [
        for (final (index, palette) in PrismPalette.values.indexed)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PressSurface(
                fill: palette.color,
                shape: AppShape.all(AppCorner.full),
                onPressed: () => onSelected(index),
                child: SizedBox.square(
                  dimension: 40,
                  child: index == selected
                      ? const Center(
                          child: GlyphIcon(
                            Glyphs.check,
                            size: 18,
                            color: checkColor,
                            fill: 1,
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                palette.label,
                style: AppTextStyle.caption1.of(context).copyWith(
                  color: index == selected
                      ? colorScheme.onSurface
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
