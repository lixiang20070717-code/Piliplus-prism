import 'package:material_ui/material_ui.dart';

/// 标记当前子树位于竖屏主导航内：顶部状态栏区域已交给页面自行处理。
///
/// 主导航在竖屏下不再统一预留状态栏高度，让内容可以延伸到状态栏下方；
/// 页面通过 [topInset] 获取状态栏高度，为顶部栏留出避让空间。
class PrismImmersiveScope extends InheritedWidget {
  const PrismImmersiveScope({
    super.key,
    required this.immersive,
    required super.child,
  });

  final bool immersive;

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<PrismImmersiveScope>()
          ?.immersive ??
      false;

  /// 沉浸式布局下返回状态栏高度，否则为 0（状态栏高度已由外层预留）。
  static double topInsetOf(BuildContext context) {
    if (!of(context)) {
      return 0;
    }
    return MediaQuery.paddingOf(context).top;
  }

  @override
  bool updateShouldNotify(PrismImmersiveScope oldWidget) =>
      immersive != oldWidget.immersive;
}
