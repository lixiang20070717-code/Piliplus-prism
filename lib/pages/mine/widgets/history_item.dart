import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/models_new/history/list.dart';
import 'package:PiliPlus/pages/history/widgets/item.dart' show onPushHistory;
import 'package:material_ui/material_ui.dart';

class MineHistoryItem extends StatelessWidget {
  const MineHistoryItem({
    super.key,
    required this.item,
    required this.onPop,
    this.width = 180,
    this.height = 110,
  });

  final HistoryItemModel item;
  final VoidCallback onPop;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasDuration = item.hasDuration;
    return GestureDetector(
      onTap: () => onPushHistory(item).whenComplete(onPop),
      behavior: .opaque,
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Stack(
            clipBehavior: .none,
            children: [
              NetworkImgLayer(
                src: item.cover,
                width: width,
                height: height,
                borderRadius: Style.feedCardBorderRadius,
              ),
              if (hasDuration)
                ...item.progressIndicator(ColorScheme.of(context)),
              ?item.label,
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.title ?? '',
            maxLines: 2,
            overflow: .ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.35,
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
