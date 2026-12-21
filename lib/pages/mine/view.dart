import 'dart:async';

import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/player_bar.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/common/mine_tab_type.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/models/common/theme/theme_type.dart';
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/home/view.dart';
import 'package:PiliPlus/pages/login/controller.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/pages/mine/widgets/fav_item.dart';
import 'package:PiliPlus/pages/mine/widgets/history_item.dart';
import 'package:PiliPlus/pages/mine/widgets/later_item.dart';
import 'package:PiliPlus/pages/mine/widgets/sub_item.dart';
import 'package:PiliPlus/prism/glyphs.dart';
import 'package:PiliPlus/prism/widgets/prism_immersive_scope.dart';
import 'package:PiliPlus/prism/widgets/prism_stat_row.dart';
import 'package:prism_ui/icons/icons.dart' as prism_icons;
import 'package:prism_ui/prism_ui.dart' as prism;
import 'package:PiliPlus/utils/bili_utils.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

class MinePage extends StatefulWidget {
  const MinePage({super.key, this.showBackBtn = false});

  final bool showBackBtn;

  @override
  State<MinePage> createState() => _MediaPageState();
}

class _MediaPageState extends CommonPageState<MinePage>
    with AutomaticKeepAliveClientMixin {
  final MineController controller = Get.putOrFind(MineController.new);
  late final MainController _mainController = Get.find<MainController>();
  late ThemeData theme;

  @override
  bool get wantKeepAlive => true;

  bool get checkPage =>
      _mainController.navigationBars[0] != NavigationBarType.mine &&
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
  void didChangeDependencies() {
    super.didChangeDependencies();
    theme = Theme.of(context);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final secondary = theme.colorScheme.secondary;
    final topInset = PrismImmersiveScope.topInsetOf(context);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(top: topInset + 8, bottom: 8),
          child: _buildHeaderActions,
        ),
        Expanded(
          child: Material(
            type: .transparency,
            child: refreshIndicator(
              onRefresh: controller.onRefresh,
              child: onBuild(
                ListView(
                  padding: const .only(bottom: 150),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Padding(
                      padding: const .symmetric(horizontal: Style.pageGutter),
                      child: _buildUserInfo(theme, secondary),
                    ),
                    const SizedBox(height: Style.cardGap),
                    Padding(
                      padding: const .symmetric(horizontal: Style.pageGutter),
                      child: _buildActions(),
                    ),
                    for (final tab in controller.mineTabs)
                      switch (tab) {
                        .favorite => Obx(_buildFav),
                        .history => Obx(_buildHistory),
                        .later => Obx(_buildLater),
                        .sub => Obx(_buildSub),
                      },
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 四个快捷入口：等宽小卡片（44+ 触控高度），线性图标统一风格
  Widget _buildActions() {
    final scheme = theme.colorScheme;
    return Row(
      spacing: 10,
      children: [
        for (final e in controller.list)
          Expanded(
            child: prism.Card(
              radius: prism.AppCorner.lg,
              padding: const .fromLTRB(4, 12, 4, 11),
              onPressed: e.onTap,
              child: Column(
                mainAxisSize: .min,
                children: [
                  prism_icons.GlyphIcon(
                    _actionGlyph(e.title),
                    size: 24,
                    color: scheme.onSurface,
                  ),
                  const SizedBox(height: 7),
                  Text(
                    e.title,
                    maxLines: 1,
                    overflow: .ellipsis,
                    textAlign: .center,
                    style: prism.AppTextStyle.footnote
                        .of(context)
                        .copyWith(color: scheme.onSurface),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  prism_icons.Glyph _actionGlyph(String title) => switch (title) {
    '离线缓存' => AppGlyphs.cloudDownload,
    '观看记录' => AppGlyphs.clock,
    '我的订阅' => AppGlyphs.star,
    '稍后再看' => AppGlyphs.pin,
    _ => AppGlyphs.appsList,
  };

  Widget get _buildHeaderActions {
    const iconSize = 22.0;
    // 22 + 11*2 = 44dp 最小触控目标
    const padding = EdgeInsets.all(11);
    const style = ButtonStyle(tapTargetSize: .shrinkWrap);
    return PlayerBar(
      left: widget.showBackBtn
          ? const Padding(
              padding: EdgeInsets.only(left: 8),
              child: BackButton(),
            )
          : const SizedBox.shrink(),
      // 主导航场景左侧补充页面标题，与右侧操作图标形成平衡；图标较多时自动让位
      title: _mainController.hasHome
          ? Padding(
              padding: EdgeInsets.only(
                left: widget.showBackBtn ? 4 : Style.pageGutter,
              ),
              child: Text(
                '我的',
                maxLines: 1,
                overflow: .ellipsis,
                style: prism.AppTextStyle.pageTitle
                    .of(context)
                    .copyWith(color: theme.colorScheme.onSurface),
              ),
            )
          : null,
      right: Row(
        spacing: 2,
        mainAxisSize: .min,
        children: [
          if (!_mainController.hasHome) ...[
            IconButton(
              iconSize: iconSize,
              padding: padding,
              style: style,
              tooltip: '搜索',
              onPressed: () => Get.toNamed('/search'),
              icon: const prism_icons.GlyphIcon(
                AppGlyphs.search,
                size: iconSize,
              ),
            ),
            msgBadge(
              _mainController,
              iconSize: iconSize,
              padding: padding,
              style: style,
            ),
          ],
          if (GStorage.reply != null)
            IconButton(
              iconSize: iconSize,
              padding: padding,
              style: style,
              tooltip: '评论记录',
              onPressed: () => Get.toNamed('/myReply'),
              icon: const prism_icons.GlyphIcon(
                PiliGlyphs.comment,
                size: iconSize,
              ),
            ),
          Obx(
            () {
              final anonymity = MineController.anonymity.value;
              return IconButton(
                iconSize: iconSize,
                padding: padding,
                style: style,
                tooltip: "${anonymity ? '退出' : '进入'}无痕模式",
                onPressed: MineController.onChangeAnonymity,
                icon: prism_icons.GlyphIcon(
                  anonymity ? PiliGlyphs.incognito : PiliGlyphs.incognitoOff,
                  size: iconSize,
                ),
              );
            },
          ),
          IconButton(
            iconSize: iconSize,
            padding: padding,
            style: style,
            tooltip: '切换账号',
            onPressed: () => LoginPageController.switchAccountDialog(context),
            icon: const prism_icons.GlyphIcon(
              PiliGlyphs.switchAccount,
              size: iconSize,
            ),
          ),
          Obx(
            () => IconButton(
              iconSize: iconSize,
              padding: padding,
              style: style,
              tooltip: '切换至${controller.nextThemeType.label}主题',
              onPressed: controller.onChangeTheme,
              icon: prism_icons.GlyphIcon(
                _themeGlyph(controller.themeType.value),
                size: iconSize,
              ),
            ),
          ),
          IconButton(
            iconSize: iconSize,
            padding: padding,
            style: style,
            tooltip: '设置',
            onPressed: () => Get.toNamed('/setting', preventDuplicates: false),
            icon: const prism_icons.GlyphIcon(
              AppGlyphs.settings,
              size: iconSize,
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
    );
  }

  prism_icons.Glyph _themeGlyph(ThemeType type) => switch (type) {
    .light => AppGlyphs.sun,
    .dark => PiliGlyphs.moon,
    .system => PiliGlyphs.themeAuto,
  };

  Widget _buildUserInfo(ThemeData theme, Color secondary) {
    final scheme = theme.colorScheme;
    return Obx(() {
      final userInfo = controller.userInfo.value;
      final levelInfo = userInfo.levelInfo;
      final hasLevel = levelInfo != null;
      final isVip = userInfo.vipStatus != null && userInfo.vipStatus! > 0;
      final userStat = controller.userStat.value;
      final currentExp = levelInfo?.currentExp ?? 0;
      final nextExp = levelInfo?.nextExp ?? 0;
      final expRatio = hasLevel && nextExp > 0
          ? (currentExp / nextExp).clamp(0.0, 1.0)
          : 0.0;
      final footnoteStyle = prism.AppTextStyle.footnote
          .of(context)
          .copyWith(color: scheme.onSurfaceVariant);
      return prism.Card(
        radius: prism.AppCorner.xl,
        padding: const .all(18),
        onPressed: controller.onLogin,
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Row(
              children: [
                userInfo.face != null
                    ? Stack(
                        clipBehavior: .none,
                        children: [
                          NetworkImgLayer(
                            src: userInfo.face,
                            type: .avatar,
                            width: 56,
                            height: 56,
                          ),
                          if (isVip)
                            Positioned(
                              right: -1,
                              bottom: -2,
                              child: SvgPicture.asset(
                                Assets.vipIcon,
                                height: 19,
                                semanticsLabel: "大会员",
                              ),
                            ),
                        ],
                      )
                    : ClipOval(
                        child: Image.asset(
                          width: 56,
                          height: 56,
                          cacheHeight: 56.cacheSize(context),
                          Assets.avatarPlaceHolder,
                          semanticLabel: "默认头像",
                        ),
                      ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisSize: .min,
                    crossAxisAlignment: .start,
                    children: [
                      Row(
                        spacing: 6,
                        children: [
                          Flexible(
                            child: Text(
                              userInfo.uname ?? '点击登录',
                              style: prism.AppTextStyle.headline
                                  .of(context, emphasized: true)
                                  .copyWith(
                                    color: isVip && userInfo.vipType == 2
                                        ? scheme.vipColor
                                        : scheme.onSurface,
                                  ),
                              maxLines: 1,
                              overflow: .ellipsis,
                            ),
                          ),
                          BiliUtils.levelPicture(
                            levelInfo?.currentLevel ?? 0,
                            isSeniorMember: userInfo.isSeniorMember == 1,
                            height: 10,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        controller.isLogin
                            ? (isVip ? '大会员 · 已登录' : '已登录')
                            : '登录后同步收藏、历史与动态',
                        style: footnoteStyle,
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                prism_icons.GlyphIcon(
                  prism_icons.Glyphs.chevronForward,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: 18),
            PrismStatRow(
              items: [
                (
                  value: userStat.dynamicCount?.toString() ?? '-',
                  label: '动态',
                  onTap: () => controller.push('memberDynamics'),
                ),
                (
                  value: userStat.following?.toString() ?? '-',
                  label: '关注',
                  onTap: () => controller.push('follow'),
                ),
                (
                  value: userStat.follower?.toString() ?? '-',
                  label: '粉丝',
                  onTap: () => controller.push('fan'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetaText(
                    context,
                    label: '硬币',
                    value: userInfo.money?.toString() ?? '-',
                    scheme: scheme,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetaText(
                    context,
                    label: '经验',
                    value: hasLevel ? '$currentExp/$nextExp' : '-',
                    scheme: scheme,
                    alignEnd: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            prism.LinearProgressIndicator(value: expRatio, minHeight: 5),
          ],
        ),
      );
    });
  }

  Widget _buildMetaText(
    BuildContext context, {
    required String label,
    required String value,
    required ColorScheme scheme,
    bool alignEnd = false,
  }) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: label,
            style: prism.AppTextStyle.footnote
                .of(context)
                .copyWith(color: scheme.onSurfaceVariant),
          ),
          const WidgetSpan(child: SizedBox(width: 6)),
          TextSpan(
            text: value,
            style: prism.AppTextStyle.subheadline
                .of(context, emphasized: true)
                .copyWith(
                  color: scheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
          ),
        ],
      ),
      maxLines: 1,
      overflow: .ellipsis,
      textAlign: alignEnd ? .right : .start,
    );
  }

  void _autoRefresh(MineRefreshMixin tabCtr) => Timer(
    const Duration(milliseconds: 150),
    () => tabCtr.onRefresh(isManual: false),
  );

  Widget _buildFav() {
    return _buildTab(
      .favorite,
      controller.favCtr!,
      itemBuilder: (element, width, height) => FavFolderItem(
        item: element,
        onPop: () => _autoRefresh(controller.favCtr!),
        width: width,
        height: height,
      ),
      onPushDetail: () => Get.toNamed(
        '/fav',
      )?.whenComplete(() => _autoRefresh(controller.favCtr!)),
    );
  }

  Widget _buildHistory() {
    return _buildTab(
      .history,
      controller.historyCtr!,
      itemBuilder: (element, width, height) => MineHistoryItem(
        item: element,
        onPop: () => _autoRefresh(controller.historyCtr!),
        width: width,
        height: height,
      ),
      onPushDetail: () => Get.toNamed(
        '/history',
      )?.whenComplete(() => _autoRefresh(controller.historyCtr!)),
    );
  }

  Widget _buildLater() {
    return _buildTab(
      .later,
      controller.laterCtr!,
      itemBuilder: (element, width, height) => MineLaterItem(
        item: element,
        onPop: () => _autoRefresh(controller.laterCtr!),
        width: width,
        height: height,
      ),
      onPushDetail: () => Get.toNamed(
        '/later',
      )?.whenComplete(() => _autoRefresh(controller.laterCtr!)),
    );
  }

  Widget _buildSub() {
    return _buildTab(
      .sub,
      controller.subCtr!,
      itemBuilder: (element, width, height) => MineSubItem(
        item: element,
        onPop: () => _autoRefresh(controller.subCtr!),
        width: width,
        height: height,
      ),
      onPushDetail: () => Get.toNamed(
        '/subscription',
      )?.whenComplete(() => _autoRefresh(controller.subCtr!)),
    );
  }

  Widget _buildTab<R, T>(
    MineTabType tab,
    MineRefreshMixin<R, T> tabCtr, {
    required Widget Function(T element, double width, double height) itemBuilder,
    required VoidCallback onPushDetail,
  }) {
    final scheme = theme.colorScheme;
    final Widget child;
    switch (tabCtr.loadingState.value) {
      case Loading():
        return const SizedBox.shrink();
      case Success(:final response):
        if (response == null || response.isEmpty) {
          return const SizedBox.shrink();
        }
        // 按屏宽计算卡片宽度：两张完整卡片 + 右侧露出下一张卡片的一角，
        // 既对齐 16dp 页边距，也给横向滑动留下自然的可滚动提示
        child = LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth =
                (constraints.maxWidth -
                    Style.pageGutter * 2 -
                    Style.cardGap * 2) /
                2;
            final coverHeight = cardWidth / Style.aspectRatio;
            final textScale = MediaQuery.textScalerOf(context).scale(1.0);
            final listHeight = coverHeight + 64 * textScale;
            return SizedBox(
              height: listHeight,
              child: ListView.separated(
                itemCount: response.length,
                controller: tabCtr.scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const .symmetric(horizontal: Style.pageGutter),
                itemBuilder: (context, index) {
                  if (index == response.length - 1) {
                    tabCtr.onLoadMore();
                  }
                  return SizedBox(
                    width: cardWidth,
                    child: itemBuilder(response[index], cardWidth, coverHeight),
                  );
                },
                scrollDirection: .horizontal,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: Style.cardGap),
              ),
            );
          },
        );
      case Error(:final errMsg):
        if (errMsg == null) return const SizedBox.shrink();
        child = SizedBox(
          height: 140,
          child: Center(
            child: Text(
              errMsg,
              textAlign: .center,
              style: prism.AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        );
    }
    return Column(
      children: [
        const SizedBox(height: 18),
        GestureDetector(
          behavior: .opaque,
          onTap: onPushDetail,
          child: prism.ListRow(
            minHeight: Style.minTouchTarget,
            title: Row(
              spacing: 6,
              children: [
                Flexible(
                  child: Text(
                    tab.label,
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: prism.AppTextStyle.title3
                        .of(context, emphasized: true)
                        .copyWith(color: scheme.onSurface),
                  ),
                ),
                if (tabCtr.count != null)
                  Container(
                    padding: const .symmetric(horizontal: 7, vertical: 1),
                    decoration: BoxDecoration(
                      color: scheme.onSurface.withValues(alpha: 0.06),
                      borderRadius: const BorderRadius.all(
                        Radius.circular(999),
                      ),
                    ),
                    child: Text(
                      '${tabCtr.count}',
                      style: prism.AppTextStyle.caption1
                          .of(context)
                          .copyWith(
                            color: scheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                  ),
                prism_icons.GlyphIcon(
                  prism_icons.Glyphs.chevronForward,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
            trailing: prism.IconButton(
              tooltip: '刷新',
              onPressed: tabCtr.onRefresh,
              icon: const prism_icons.GlyphIcon(AppGlyphs.sync, size: 20),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
