import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// 个人卡片里的三列数据瓦片（动态 / 关注 / 粉丝）。
class PrismStatRow extends StatelessWidget {
  const PrismStatRow({super.key, required this.items});

  final List<({String value, String label, VoidCallback? onTap})> items;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Row(
      spacing: 10,
      children: [
        for (final item in items)
          Expanded(
            child: PressSurface(
              fill: context.raisedSurfaceLevel.colorOf(colorScheme),
              shape: AppShape.all(AppCorner.md),
              onPressed: item.onTap,
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.title3
                        .of(context, emphasized: true)
                        .copyWith(
                          color: colorScheme.onSurface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.footnote.of(context).copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
