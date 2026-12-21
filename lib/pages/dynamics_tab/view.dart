import 'dart:async';

import 'package:PiliPlus/common/skeleton/dynamic_card.dart';
import 'package:PiliPlus/common/sliver_single_child_delegate.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/common/dynamic/dynamics_type.dart';
import 'package:PiliPlus/models/common/dynamic/up_panel_position.dart';
import 'package:PiliPlus/models/dynamics/result.dart';
import 'package:PiliPlus/pages/dynamics/controller.dart';
import 'package:PiliPlus/pages/dynamics/widgets/dynamic_panel.dart';
import 'package:PiliPlus/pages/dynamics_tab/controller.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/global_data.dart';
import 'package:PiliPlus/utils/grid.dart';
import 'package:PiliPlus/utils/waterfall.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class DynamicsTabPage extends StatefulWidget {
  const DynamicsTabPage({super.key, required this.dynamicsType});

  final DynamicsTabType dynamicsType;

  @override
  State<DynamicsTabPage> createState() => _DynamicsTabPageState();
}

class _DynamicsTabPageState extends State<DynamicsTabPage>
    with AutomaticKeepAliveClientMixin, DynMixin {
  final dynamicsController = Get.putOrFind(DynamicsController.new);
  late final DynamicsTabController controller;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    controller = Get.putOrFind(
      () => DynamicsTabController(dynamicsType: widget.dynamicsType),
      tag: widget.dynamicsType.name,
    );
    super.initState();
  }

  Future<void> onRefresh() {
    dynamicsController.singleRefresh();
    return controller.onRefresh();
  }

  /// 固定侧栏占据 64dp，卡片栅格需要略收窄留白；其余位置保持 16dp 页面留白
  double get _gutter {
    final pos = dynamicsController.upPanelPosition;
    return pos == UpPanelPosition.leftFixed || pos == UpPanelPosition.rightFixed
        ? 12.0
        : Style.pageGutter;
  }

  late final _cardSkeletonDelegate = SliverGridDelegateWithExtentAndRatio(
    crossAxisSpacing: Style.cardGap,
    mainAxisSpacing: Style.cardGap,
    maxCrossAxisExtent: Grid.smallCardWidth * 2,
    childAspectRatio: Style.aspectRatio,
    mainAxisExtent: 330,
  );

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return refreshIndicator(
      key: controller.refreshKey,
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        controller: controller.scrollController,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 100),
            sliver: buildPage(
              Obx(() => _buildBody(controller.loadingState.value)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeleton() {
    final gutter = _gutter;
    const placeholder = Padding(
      padding: EdgeInsets.only(bottom: Style.cardGap),
      child: DynamicCardSkeleton(card: true),
    );
    if (GlobalData().dynamicsWaterfallFlow) {
      return SliverPadding(
        padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 0),
        sliver: SliverGrid(
          gridDelegate: _cardSkeletonDelegate,
          delegate: const SliverSingleChildDelegate(
            count: 8,
            child: DynamicCardSkeleton(card: true),
          ),
        ),
      );
    }
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 0),
      sliver: const SliverPrototypeExtentList(
        prototypeItem: placeholder,
        delegate: SliverSingleChildDelegate(
          count: 8,
          child: placeholder,
        ),
      ),
    );
  }

  Widget _buildBody(LoadingState<List<DynamicItemModel>?> loadingState) {
    final gutter = _gutter;
    final waterfall = GlobalData().dynamicsWaterfallFlow;
    return switch (loadingState) {
      Loading() => _buildSkeleton(),
      Success(:final response) =>
        response != null && response.isNotEmpty
            ? waterfall
                  ? SliverPadding(
                      padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 0),
                      sliver: SliverMasonryGrid(
                        crossAxisSpacing: Style.cardGap,
                        gridDelegate: dynGridDelegate,
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _itemBuilder(response, index),
                          childCount: response.length,
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 0),
                      sliver: SliverList.builder(
                        itemBuilder: (context, index) => Padding(
                          padding: const EdgeInsets.only(bottom: Style.cardGap),
                          child: _itemBuilder(response, index),
                        ),
                        itemCount: response.length,
                      ),
                    )
            : HttpError(onReload: controller.onReload),
      Error(:final errMsg) => HttpError(
        errMsg: errMsg,
        onReload: controller.onReload,
      ),
    };
  }

  Widget _itemBuilder(List<DynamicItemModel> list, int index) {
    if (index == list.length - 1) {
      controller.onLoadMore();
    }
    final item = list[index];
    return DynamicPanel(
      item: item,
      card: true,
      onRemove: (idStr) => controller.onRemove(index, idStr),
      onBlock: () => controller.onBlock(index),
      onUnfold: () => controller.onUnfold(item, index),
    );
  }
}
