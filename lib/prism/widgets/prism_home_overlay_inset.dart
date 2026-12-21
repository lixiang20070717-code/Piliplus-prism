import 'package:flutter/widgets.dart';

/// 首页竖屏悬浮顶栏（搜索胶囊 + 分类条）占用的高度。
///
/// 首页以 [Stack] 让顶栏浮在内容之上，各 Tab 的滚动内容通过读取本值
/// 在滚动区域内部预留等高的顶部留白，这样初始内容不被遮挡、滚动时
/// 内容又能从悬浮栏下方穿过。非悬浮模式下取值为 0。
class PrismHomeOverlayInset extends InheritedWidget {
  const PrismHomeOverlayInset({
    super.key,
    required this.inset,
    required super.child,
  });

  final double inset;

  static double of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<PrismHomeOverlayInset>()
          ?.inset ??
      0;

  @override
  bool updateShouldNotify(PrismHomeOverlayInset oldWidget) =>
      inset != oldWidget.inset;
}
