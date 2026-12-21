import 'package:PiliPlus/common/style.dart' show Style;
import 'package:PiliPlus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/common/dynamic/dynamics_type.dart';
import 'package:PiliPlus/models/common/dynamic/up_panel_position.dart';
import 'package:PiliPlus/models/dynamics/up.dart';
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/dynamics/controller.dart';
import 'package:PiliPlus/pages/dynamics/widgets/up_panel.dart';
import 'package:PiliPlus/pages/dynamics_create/view.dart';
import 'package:PiliPlus/pages/dynamics_tab/view.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/prism/theme.dart';
import 'package:PiliPlus/prism/widgets/prism_immersive_scope.dart';
import 'package:PiliPlus/prism/widgets/prism_segmented_tab_bar.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide DraggableScrollableSheet;
import 'package:prism_ui/prism_ui.dart' as prism;

class DynamicsPage extends StatefulWidget {
  const DynamicsPage({super.key});

  @override
  State<DynamicsPage> createState() => _DynamicsPageState();
}

class _DynamicsPageState extends CommonPageState<DynamicsPage>
    with AutomaticKeepAliveClientMixin {
  final _dynamicsController = Get.putOrFind(DynamicsController.new);
  UpPanelPosition get upPanelPosition => _dynamicsController.upPanelPosition;
  late final MainController _mainController = Get.find<MainController>();

  @override
  bool get wantKeepAlive => true;

  Widget _createDynamicBtn(ColorScheme colorScheme, {bool isRight = true}) =>
      Padding(
        padding: isRight ? const .only(right: 8) : const .only(left: 8),
        child: SizedBox(
          width: Style.minTouchTarget,
          height: Style.minTouchTarget,
          child: Tooltip(
            message: '发布动态',
            child: Center(
              child: Material(
                color: colorScheme.primary,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => CreateDynPanel.onCreateDyn(context),
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      Icons.add_rounded,
                      size: 22,
                      color: colorScheme.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget upPanelPart(ColorScheme colorScheme) {
    final isTop = upPanelPosition == .top;
    final needBg = upPanelPosition.index > 2;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final content = SizedBox(
      width: isTop ? null : 64,
      height: isTop ? 76 : null,
      child: NotificationListener<ScrollEndNotification>(
        onNotification: (notification) {
          final metrics = notification.metrics;
          if (metrics.pixels >= metrics.maxScrollExtent - 300) {
            _dynamicsController.onLoadMore();
          }
          return false;
        },
        child: Obx(
          () => _buildUpPanel(_dynamicsController.loadingState.value),
        ),
      ),
    );
    if (isTop) {
      // 顶部横向 UP 主栏：收进圆角卡片，与首页/我的页的卡片层级保持一致
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          Style.pageGutter,
          4,
          Style.pageGutter,
          4,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: PrismTheme.cardColorOf(theme.brightness),
            borderRadius: Style.feedCardBorderRadius,
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(
                alpha: isDark ? 0.32 : 0.5,
              ),
              width: 0.7,
            ),
          ),
          child: ClipRRect(
            borderRadius: Style.feedCardBorderRadius,
            child: content,
          ),
        ),
      );
    }
    return Material(
      type: needBg ? .canvas : .transparency,
      color: needBg ? colorScheme.surface : null,
      child: content,
    );
  }

  Widget _buildUpPanel(LoadingState<FollowUpModel> upState) {
    return switch (upState) {
      Loading() => const SizedBox.shrink(),
      Success(:final response) => UpPanel(
        upData: response,
        dynamicsController: _dynamicsController,
      ),
      Error() => Center(
        child: IconButton(
          icon: const Icon(Icons.refresh_rounded),
          onPressed: _dynamicsController.onReload,
        ),
      ),
    };
  }

  bool get checkPage =>
      _mainController.navigationBars[0] != .dynamics &&
      _mainController.selectedIndex.value == 0;

  @override
  bool onNotificationType1(UserScrollNotification notification) {
    if (checkPage) {
      return false;
    }
    return super.onNotificationType1(notification);
  }

  @override
  bool onNotificationType2(ScrollNotification notification) {
    if (checkPage) {
      return false;
    }
    return super.onNotificationType2(notification);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colorScheme = ColorScheme.of(context);
    final topInset = PrismImmersiveScope.topInsetOf(context);
    final tabController = _dynamicsController.tabController;
    const tabs = DynamicsTabType.values;

    int currentTab() {
      if (tabController.indexIsChanging) {
        return tabController.index;
      }
      final value = tabController.animation?.value;
      if (value == null) {
        return tabController.index;
      }
      return value.round().clamp(0, tabs.length - 1);
    }

    Widget? drawer;
    Widget? endDrawer;

    Widget? leading;
    Widget actions;

    Widget child = tabBarView(
      controller: tabController,
      children: tabs.map((e) => DynamicsTabPage(dynamicsType: e)).toList(),
    );

    switch (upPanelPosition) {
      case .top:
        child = Column(
          children: [
            upPanelPart(colorScheme),
            Expanded(child: child),
          ],
        );
        actions = _createDynamicBtn(colorScheme);
      case .leftFixed:
        child = Row(
          children: [
            upPanelPart(colorScheme),
            Expanded(child: child),
          ],
        );
        actions = _createDynamicBtn(colorScheme);
      case .rightFixed:
        child = Row(
          children: [
            Expanded(child: child),
            upPanelPart(colorScheme),
          ],
        );
        actions = _createDynamicBtn(colorScheme);
      case .leftDrawer:
        drawer = upPanelPart(colorScheme);
        actions = _createDynamicBtn(colorScheme);
        leading = const DrawerButton();
      case .rightDrawer:
        endDrawer = upPanelPart(colorScheme);
        leading = _createDynamicBtn(colorScheme, isRight: false);
        actions = const EndDrawerButton();
    }

    if (topInset > 0) {
      // 沉浸式状态下抽屉会延伸到状态栏下方，需自行避让
      if (drawer != null) {
        drawer = SafeArea(top: true, bottom: false, child: drawer);
      }
      if (endDrawer != null) {
        endDrawer = SafeArea(top: true, bottom: false, child: endDrawer);
      }
    }

    return Scaffold(
      primary: false,
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.transparent,
      appBar: PreferredSize(
        preferredSize: .fromHeight(104 + topInset),
        child: Padding(
          padding: EdgeInsets.only(top: topInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 52,
                child: Row(
                  children: [
                    ?leading,
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: leading == null ? 16 : 4,
                        ),
                        child: Text(
                          '动态',
                          maxLines: 1,
                          overflow: .ellipsis,
                          style: prism.AppTextStyle.pageTitle
                              .of(context)
                              .copyWith(color: colorScheme.onSurface),
                        ),
                      ),
                    ),
                    actions,
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: PrismSegmentedTabBar(
                  labels: tabs.map((e) => e.label).toList(),
                  animation: tabController.animation ?? tabController,
                  selectedIndex: currentTab,
                  onSelected: (index) {
                    if (index != tabController.index) {
                      tabController.animateTo(index);
                    }
                  },
                  onReselect: _dynamicsController.animateToTop,
                ),
              ),
            ],
          ),
        ),
      ),
      drawer: drawer,
      endDrawer: endDrawer,
      body: onBuild(child),
    );
  }
}
