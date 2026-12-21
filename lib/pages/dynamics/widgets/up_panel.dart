import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/models/common/dynamic/up_panel_position.dart';
import 'package:PiliPlus/models/dynamics/up.dart';
import 'package:PiliPlus/pages/dynamics/controller.dart';
import 'package:PiliPlus/pages/live_follow/view.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class UpPanel extends StatefulWidget {
  const UpPanel({
    super.key,
    required this.upData,
    required this.dynamicsController,
  });

  final FollowUpModel upData;
  final DynamicsController dynamicsController;

  @override
  State<UpPanel> createState() => _UpPanelState();
}

class _UpPanelState extends State<UpPanel> {
  late final controller = widget.dynamicsController;
  late final isTop = controller.upPanelPosition == UpPanelPosition.top;

  void toFollowPage() => Get.to(const LiveFollowPage());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final upData = widget.upData;
    final upList = upData.upList;
    final liveList = upData.liveUsers?.items;
    final primary = theme.colorScheme.primary;
    final liveChild = isTop
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: .min,
              children: [
                Text(
                  'Live(${upData.liveUsers?.count ?? 0})',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.1,
                    color: primary,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  controller.showLiveUp
                      ? Icons.chevron_right_rounded
                      : Icons.chevron_left_rounded,
                  size: 16,
                  color: primary,
                ),
              ],
            ),
          )
        : Column(
            mainAxisSize: .min,
            mainAxisAlignment: .center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Live(${upData.liveUsers?.count ?? 0})',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    height: 1.1,
                    color: primary,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Icon(
                controller.showLiveUp
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                size: 14,
                color: primary,
              ),
            ],
          );
    return CustomScrollView(
      scrollDirection: isTop ? .horizontal : .vertical,
      physics: const AlwaysScrollableScrollPhysics(),
      controller: controller.scrollController,
      slivers: [
        SliverToBoxAdapter(
          child: InkWell(
            onTap: () => setState(() {
              controller.showLiveUp = !controller.showLiveUp;
            }),
            onLongPress: toFollowPage,
            onSecondaryTap: PlatformUtils.isMobile ? null : toFollowPage,
            child: Container(
              alignment: .center,
              height: isTop ? 72 : 60,
              padding: isTop ? const .symmetric(horizontal: 10) : null,
              child: liveChild,
            ),
          ),
        ),
        if (controller.showLiveUp && liveList != null && liveList.isNotEmpty)
          SliverList.builder(
            itemCount: liveList.length,
            itemBuilder: (context, index) {
              return upItemBuild(theme, liveList[index]);
            },
          ),
        SliverToBoxAdapter(
          child: upItemBuild(theme, UpItem(face: '', uname: '全部动态', mid: -1)),
        ),
        SliverToBoxAdapter(
          child: Obx(
            () => upItemBuild(
              theme,
              UpItem(
                uname: '我',
                face: controller.accountService.face.value,
                mid: Accounts.main.mid,
              ),
            ),
          ),
        ),
        if (upList != null && upList.isNotEmpty)
          SliverList.builder(
            itemCount: upList.length,
            itemBuilder: (context, index) {
              return upItemBuild(theme, upList[index]);
            },
          ),
        if (!isTop) const SliverToBoxAdapter(child: SizedBox(height: 200)),
      ],
    );
  }

  void _onSelect(UpItem item) {
    item.hasUpdate = false;
    controller.onSelectUp(item.mid);
    setState(() {});
  }

  Widget upItemBuild(ThemeData theme, UpItem item) {
    final colorScheme = theme.colorScheme;
    final currentMid = controller.currentMid;
    final isLive = item is LiveUserItem;
    final isCurrent = isLive || currentMid == item.mid || currentMid == -1;
    final isAll = item.mid == -1;
    final selected =
        !isLive && (currentMid == item.mid || (isAll && currentMid == -1));
    void toMemberPage() => Get.toNamed('/member?mid=${item.mid}');

    Widget base;
    if (isAll) {
      base = DecoratedBox(
        decoration: const BoxDecoration(
          shape: .circle,
          color: Color(0xFF5CB67B),
        ),
        child: Image.asset(
          width: 38,
          height: 38,
          cacheWidth: 38.cacheSize(context),
          Assets.logo2,
          color: Colors.white,
        ),
      );
    } else {
      base = NetworkImgLayer(
        width: 38,
        height: 38,
        src: item.face,
        type: .avatar,
      );
    }

    Widget avatar = Container(
      width: 44,
      height: 44,
      alignment: .center,
      decoration: BoxDecoration(
        shape: .circle,
        color: selected
            ? colorScheme.primary.withValues(alpha: 0.12)
            : Colors.transparent,
      ),
      child: base,
    );

    if (isLive) {
      avatar = Stack(
        clipBehavior: .none,
        children: [
          avatar,
          Positioned(
            top: isLive && !isTop ? -4 : 0,
            right: -8,
            child: Badge(
              label: const Text(' Live '),
              textColor: colorScheme.onSecondaryContainer,
              backgroundColor: colorScheme.secondaryContainer.withValues(
                alpha: 0.9,
              ),
            ),
          ),
        ],
      );
    } else if (item.hasUpdate ?? false) {
      avatar = Stack(
        clipBehavior: .none,
        children: [
          avatar,
          Positioned(
            top: 2,
            right: 2,
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                shape: .circle,
                color: colorScheme.primary,
                border: Border.all(
                  color: theme.brightness == Brightness.dark
                      ? const Color(0xFF232325)
                      : const Color(0xFFF1EFEE),
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return SizedBox(
      height: 76,
      width: isTop ? 70 : null,
      child: InkWell(
        onTap: () {
          feedBack();
          if (isLive) {
            PageUtils.toLiveRoom(item.roomId);
          } else {
            _onSelect(item);
          }
        },
        // onDoubleTap: isLive ? () => _onSelect(data) : null,
        onLongPress: !isAll ? toMemberPage : null,
        onSecondaryTap: !isAll && !PlatformUtils.isMobile ? toMemberPage : null,
        child: Column(
          spacing: 3,
          mainAxisSize: .min,
          mainAxisAlignment: .center,
          children: [
            Opacity(
              opacity: isCurrent ? 1 : 0.72,
              child: avatar,
            ),
            Padding(
              padding: const .symmetric(horizontal: 4),
              child: Text(
                isTop ? '${item.uname}\n' : item.uname!,
                maxLines: 2,
                textAlign: .center,
                overflow: .ellipsis,
                style: TextStyle(
                  color: selected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  height: 1.15,
                  fontSize: 11.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
