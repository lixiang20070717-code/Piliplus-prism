import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/models_new/sub/sub/list.dart';
import 'package:PiliPlus/pages/subscription/widgets/item.dart' show onPushSub;
import 'package:PiliPlus/utils/utils.dart';
import 'package:material_ui/material_ui.dart';

class MineSubItem extends StatelessWidget {
  const MineSubItem({
    super.key,
    required this.item,
    required this.onPop,
    this.width = 180,
    this.height = 110,
  });

  final SubItemModel item;
  final VoidCallback onPop;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final heroTag = Utils.makeHeroTag(item.id);
    final label = item.type2Label;
    return GestureDetector(
      onTap: () => onPushSub(label, heroTag, item)?.whenComplete(onPop),
      behavior: .opaque,
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Stack(
            clipBehavior: .none,
            children: [
              Hero(
                tag: heroTag,
                child: NetworkImgLayer(
                  src: item.cover,
                  width: width,
                  height: height,
                  borderRadius: Style.feedCardBorderRadius,
                ),
              ),
              PBadge(right: 6, top: 6, text: label),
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
