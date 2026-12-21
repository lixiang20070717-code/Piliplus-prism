import 'package:PiliPlus/common/skeleton/skeleton.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/prism/theme.dart';
import 'package:PiliPlus/utils/global_data.dart';
import 'package:material_ui/material_ui.dart';

class DynamicCardSkeleton extends StatelessWidget {
  const DynamicCardSkeleton({super.key, this.card = false});

  /// 圆角卡片样式，供动态页使用；其余页面保持原有通栏骨架
  final bool card;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final color = theme.colorScheme.onInverseSurface;
    final buttonStyle = TextButton.styleFrom(
      tapTargetSize: .padded,
      padding: const .symmetric(horizontal: 15),
      foregroundColor: theme.colorScheme.outline.withValues(alpha: 0.2),
    );
    final content = Container(
      padding: card
          ? const EdgeInsets.fromLTRB(12, 12, 12, 8)
          : const EdgeInsets.only(left: 12, right: 12, top: 12),
      decoration: card
          ? null
          : BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  width: 8,
                  color: theme.dividerColor.withValues(alpha: 0.05),
                ),
              ),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.all(Radius.circular(20)),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    color: color,
                    width: 100,
                    height: 13,
                    margin: const EdgeInsets.only(bottom: 5),
                  ),
                  Container(color: color, width: 50, height: 11),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            color: color,
            width: double.infinity,
            height: 13,
            margin: const EdgeInsets.only(bottom: 7),
          ),
          Container(
            color: color,
            width: double.infinity,
            height: 13,
            margin: const EdgeInsets.only(bottom: 7),
          ),
          Container(
            color: color,
            width: 300,
            height: 13,
            margin: const EdgeInsets.only(bottom: 7),
          ),
          Container(
            color: color,
            width: 250,
            height: 13,
            margin: const EdgeInsets.only(bottom: 7),
          ),
          Container(
            color: color,
            width: 100,
            height: 13,
            margin: const EdgeInsets.only(bottom: 7),
          ),
          if (GlobalData().dynamicsWaterfallFlow) const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const ['转发', '评论', '点赞']
                .map(
                  (e) => TextButton.icon(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.radio_button_unchecked_outlined,
                      size: 20,
                    ),
                    style: buttonStyle,
                    label: Text(e),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
    if (!card) {
      return Skeleton(child: content);
    }
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      color: PrismTheme.cardColorOf(theme.brightness),
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: Style.feedCardBorderRadius,
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: isDark ? 0.32 : 0.5,
          ),
          width: 0.7,
        ),
      ),
      child: Skeleton(child: content),
    );
  }
}
