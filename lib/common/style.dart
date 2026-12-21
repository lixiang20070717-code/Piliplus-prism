import 'package:material_ui/material_ui.dart'
    show BorderRadius, Radius, BoxConstraints, ButtonStyle, VisualDensity;

abstract final class Style {
  static const cardSpace = 8.0;
  static const feedCardRadius = 20.0;
  static const feedCardBorderRadius = BorderRadius.all(
    Radius.circular(feedCardRadius),
  );
  static const safeSpace = 12.0;

  /// 统一布局规范（ui-ux-pro-max）：页面左右留白 16、卡片间距 12、
  /// 最小触控目标 44，避免各页面 12/14/16 混用
  static const double pageGutter = 16.0;
  static const double cardGap = 12.0;
  static const double minTouchTarget = 44.0;
  static const double listRowPadding = 14.0;
  static const mdRadius = BorderRadius.all(imgRadius);
  static const imgRadius = Radius.circular(10);
  static const borderRadius6 = BorderRadius.all(.circular(6));
  static const aspectRatio = 16 / 10;
  static const aspectRatio16x9 = 16 / 9;
  static const aspectRatio3x4 = 3 / 4;
  static const imgMaxRatio = 2.6;
  static const bottomSheetRadius = BorderRadius.vertical(top: .circular(28));
  static const dialogRadius = BorderRadius.all(Radius.circular(24));
  static const popupMenuRadius = BorderRadius.all(Radius.circular(16));
  static const listCardRadius = BorderRadius.all(Radius.circular(20));
  static const dialogFixedConstraints = BoxConstraints.tightFor(width: 420);
  static const topBarHeight = 52.0;
  static const buttonStyle = ButtonStyle(
    visualDensity: VisualDensity(horizontal: -2, vertical: -1.25),
    tapTargetSize: .shrinkWrap,
  );
  static const placeHolder = '\uFFFC';
}
