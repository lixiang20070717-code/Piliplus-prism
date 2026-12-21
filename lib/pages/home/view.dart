import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/custom_height_widget.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/home/controller.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/prism/glyphs.dart';
import 'package:PiliPlus/prism/theme.dart';
import 'package:PiliPlus/models/common/home_tab_type.dart';
import 'package:PiliPlus/prism/widgets/prism_segmented_tab_bar.dart';
import 'package:PiliPlus/prism/widgets/prism_home_overlay_inset.dart';
import 'package:PiliPlus/prism/widgets/prism_immersive_scope.dart';
import 'package:PiliPlus/prism/widgets/prism_search_entry.dart';
import 'package:PiliPlus/prism/widgets/prism_tab_bar.dart';
import 'package:prism_ui/prism_ui.dart' as prism;
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends CommonPageState<HomePage>
    with AutomaticKeepAliveClientMixin {
  late ColorScheme _colorScheme;
  final _homeController = Get.putOrFind(HomeController.new);
  final _mainController = Get.find<MainController>();

  @override
  bool get needsCorrection => _homeController.hideTopBar;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colorScheme = ColorScheme.of(context);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isPortraitHome =
        !_mainController.useSideBar && MediaQuery.isPortraitOf(context);
    Widget tabBar;
    if (_homeController.tabs.length > 1) {
      final labels = _homeController.tabs.map((e) => e.label).toList();
      final tabController = _homeController.tabController;
      // 监听 animation 而非 TabController：直接拖动内容页时 TabController 只在
      // 滑动结束才通知，而 animation 每帧更新，标签能跟随手指越过相邻项中点即时切换
      final animation = tabController.animation ?? tabController;
      int current() {
        if (tabController.indexIsChanging) {
          return tabController.index;
        }
        final value = tabController.animation?.value;
        if (value == null) {
          return tabController.index;
        }
        return value.round().clamp(0, labels.length - 1);
      }

      void onSelected(int index) => tabController.animateTo(index);
      if (isPortraitHome) {
        // 竖屏：分类按钮首尾相连成一条胶囊
        // 竖屏：分类选项整合进一条长条分段栏（SegmentedControl，高 44）
        tabBar = Padding(
          padding: const EdgeInsets.fromLTRB(
            Style.pageGutter,
            6,
            Style.pageGutter,
            2,
          ),
          child: PrismSegmentedTabBar(
            labels: labels,
            animation: animation,
            selectedIndex: current,
            onSelected: onSelected,
          ),
        );
      } else {
        tabBar = Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 2),
          child: PrismTabBar(
            labels: labels,
            animation: animation,
            selectedIndex: current,
            onSelected: onSelected,
          ),
        );
        if (_homeController.hideTopBar &&
            _mainController.barHideType == .instant) {
          tabBar = ColoredBox(color: _colorScheme.surface, child: tabBar);
        }
      }
    } else {
      tabBar = const SizedBox(height: 6);
    }
    // 竖屏悬浮模式：顶栏浮在内容之上，内容从下方滚过；
    // 手机端同时启用沉浸式状态栏，顶栏整体下移避开状态栏，内容可延伸到状态栏下方
    final overlayMode = isPortraitHome;
    if (overlayMode) {
      final statusBarInset = PrismImmersiveScope.topInsetOf(context);
      final tabsHeight = _homeController.tabs.length > 1 ? 52.0 : 6.0;
      final headerHeight = Style.topBarHeight + tabsHeight;
      final overlayHeight = statusBarInset + headerHeight;
      // 搜索胶囊与分类标签栏作为同一组顶栏，收起时一起滑出
      final header = SizedBox(
        width: double.infinity,
        height: headerHeight,
        child: Column(
          children: [
            SizedBox(height: Style.topBarHeight, child: _searchCapsule()),
            tabBar,
          ],
        ),
      );
      final overlay = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: statusBarInset),
          _buildCollapsibleHeader(header, headerHeight),
        ],
      );
      return PrismHomeOverlayInset(
        inset: overlayHeight,
        child: Stack(
          children: [
            Positioned.fill(
              child: onBuild(
                tabBarView(
                  controller: _homeController.tabController,
                  children: [
                    for (final tab in _homeController.tabs)
                      if (tab == HomeTabType.live)
                        // 直播页有吸顶头，保留外边距避免吸顶头被悬浮栏盖住
                        Padding(
                          padding: EdgeInsets.only(top: overlayHeight),
                          child: tab.page,
                        )
                      else
                        tab.page,
                  ],
                ),
              ),
            ),
            if (statusBarInset > 0)
              // 顶部渐变遮罩：保证滚动内容经过时状态栏图标依然清晰可读
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: statusBarInset + 10,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          _colorScheme.surface.withValues(alpha: 0.94),
                          _colorScheme.surface.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: overlay,
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        if (!_mainController.useSideBar && MediaQuery.isPortraitOf(context))
          customAppBar(),
        tabBar,
        Expanded(
          child: onBuild(
            tabBarView(
              controller: _homeController.tabController,
              children: _homeController.tabs.map((e) => e.page).toList(),
            ),
          ),
        ),
      ],
    );
  }

  /// 滑动收起顶栏：搜索胶囊与分类标签栏整体上滑并裁掉，两种收起模式共用同一组顶栏
  Widget _buildCollapsibleHeader(Widget header, double totalHeight) {
    if (!_homeController.hideTopBar) {
      return SizedBox(height: totalHeight, child: header);
    }
    if (_mainController.barOffset case final barOffset?) {
      // 同步模式：随滚动偏移线性收起，底部导航仍使用原始偏移范围
      return Obx(() {
        final progress = (barOffset.value / Style.topBarHeight).clamp(
          0.0,
          1.0,
        );
        final hidden = totalHeight * progress;
        return ClipRect(
          child: CustomHeightWidget(
            height: totalHeight - hidden,
            offset: Offset(0, -hidden),
            child: header,
          ),
        );
      });
    }
    if (_homeController.showTopBar case final showTopBar?) {
      // 即时模式：整体平滑滑出/滑入
      return Obx(() {
        final showHeader = showTopBar.value;
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(end: showHeader ? 1.0 : 0.0),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeInOutCubicEmphasized,
          builder: (context, factor, child) {
            final hidden = totalHeight * (1 - factor);
            return ClipRect(
              child: CustomHeightWidget(
                height: totalHeight * factor,
                offset: Offset(0, -hidden),
                child: child!,
              ),
            );
          },
          child: header,
        );
      });
    }
    return SizedBox(height: totalHeight, child: header);
  }

  Widget customAppBar() {
    // 竖屏悬浮顶栏：搜索栏、消息、头像收进同一颗带阴影的胶囊
    final child = _searchCapsule();
    if (_homeController.hideTopBar) {
      if (_mainController.barOffset case final barOffset?) {
        return Obx(() {
          final offset = barOffset.value;
          return CustomHeightWidget(
            offset: Offset(0, -offset),
            height: Style.topBarHeight - offset,
            child: child,
          );
        });
      }
      if (_homeController.showTopBar case final showTopBar?) {
        return Obx(() {
          final showSearchBar = showTopBar.value;
          return AnimatedOpacity(
            opacity: showSearchBar ? 1 : 0,
            duration: const Duration(milliseconds: 300),
            child: AnimatedContainer(
              curve: Curves.easeInOutCubicEmphasized,
              duration: const Duration(milliseconds: 500),
              height: showSearchBar ? Style.topBarHeight : 0,
              child: child,
            ),
          );
        });
      }
    }
    return SizedBox(height: Style.topBarHeight, child: child);
  }

  Widget _searchCapsule() {
    final pScheme = PrismTheme.schemeOf(_colorScheme.brightness);
    final floatingFill = prism.SurfaceLevel.floatingOf(
      pScheme,
    ).colorOf(pScheme);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Style.pageGutter,
        3,
        Style.pageGutter,
        3,
      ),
      child: prism.Surface(
        color: floatingFill,
        shape: prism.AppShape.all(prism.AppCorner.full),
        elevation: 3,
        shadowColor: _colorScheme.shadow.withValues(alpha: 0.16),
        child: SizedBox(
          height: 46,
          child: Row(
            children: [
              Expanded(child: searchBar()),
              const SizedBox(width: 2),
              msgBadge(_mainController),
              const SizedBox(width: 2),
              Padding(
                padding: const EdgeInsets.only(right: 2),
                child: userAvatar(
                  colorScheme: _colorScheme,
                  mainController: _mainController,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget searchBar() {
    return Expanded(
      child: Obx(
        () => PrismSearchEntry(
          height: 46,
          fill: const Color(0x00000000),
          hint: Text(
            _homeController.defaultSearch.value,
            maxLines: 1,
            overflow: .ellipsis,
            style: prism.AppTextStyle.subheadline
                .of(context)
                .copyWith(color: _colorScheme.onSurfaceVariant),
          ),
          onTap: () => Get.toNamed(
            '/search',
            parameters: _homeController.enableSearchWord
                ? {'hintText': _homeController.defaultSearch.value}
                : null,
          ),
        ),
      ),
    );
  }
}

Widget userAvatar({
  required ColorScheme colorScheme,
  required MainController mainController,
}) {
  return Semantics(
    label: "我的",
    child: Obx(
      () {
        if (mainController.accountService.isLogin.value) {
          // 44dp 最小触控区域，视觉头像保持 34dp
          return SizedBox.square(
            dimension: Style.minTouchTarget,
            child: Stack(
              alignment: Alignment.center,
              children: [
                NetworkImgLayer(
                  type: .avatar,
                  width: 34,
                  height: 34,
                  src: mainController.accountService.face.value,
                ),
                Positioned.fill(
                  child: Material(
                    type: .transparency,
                    child: InkWell(
                      onTap: mainController.toMinePage,
                      splashColor: colorScheme.primaryContainer.withValues(
                        alpha: 0.3,
                      ),
                      customBorder: const CircleBorder(),
                    ),
                  ),
                ),
                Positioned(
                  right: 1,
                  bottom: 1,
                  child: Obx(
                    () => MineController.anonymity.value
                        ? IgnorePointer(
                            child: Container(
                              padding: const .all(2),
                              decoration: BoxDecoration(
                                shape: .circle,
                                color: colorScheme.secondaryContainer,
                              ),
                              child: Icon(
                                size: 14,
                                MdiIcons.incognito,
                                color: colorScheme.onSecondaryContainer,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          );
        }
        return SizedBox.square(
          dimension: Style.minTouchTarget,
          child: IconButton(
            tooltip: '点击登录',
            style: IconButton.styleFrom(
              padding: .zero,
              backgroundColor: colorScheme.onInverseSurface,
            ),
            onPressed: mainController.toMinePage,
            icon: Icon(
              Icons.person_rounded,
              size: 22,
              color: colorScheme.primary,
            ),
          ),
        );
      },
    ),
  );
}

Widget msgBadge(
  MainController mainController, {
  double? iconSize,
  EdgeInsetsGeometry? padding,
  ButtonStyle? style,
}) {
  return Obx(
    () {
      if (mainController.accountService.isLogin.value) {
        final count = mainController.msgUnReadCount.value;
        final isNumBadge = mainController.msgBadgeMode == .number;
        return IconButton(
          tooltip: '消息',
          iconSize: iconSize,
          padding: padding,
          style: style,
          onPressed: () {
            mainController
              ..clearUnreadMsg()
              ..lastCheckUnreadAt = DateTime.now().millisecondsSinceEpoch;
            Get.toNamed('/whisper');
          },
          icon: Badge(
            isLabelVisible:
                mainController.msgBadgeMode != .hidden && count != null,
            alignment: isNumBadge
                ? const Alignment(0.0, -0.85)
                : const Alignment(1.0, -0.85),
            label: isNumBadge && count != null ? Text(count) : null,
            child: GlyphIcon(PiliGlyphs.bell, size: iconSize ?? 24),
          ),
        );
      }
      return const SizedBox.shrink();
    },
  );
}
