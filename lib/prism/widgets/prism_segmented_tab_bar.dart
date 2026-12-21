import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// 竖屏首页分类条：使用 prism_ui 的 [SegmentedControl]，
/// 所有分类整合进一条长条栏，选中项为轨道内滑动的主色胶囊。
class PrismSegmentedTabBar extends StatelessWidget {
  const PrismSegmentedTabBar({
    super.key,
    required this.labels,
    required this.animation,
    required this.selectedIndex,
    required this.onSelected,
    this.onReselect,
  });

  final List<String> labels;
  final Listenable animation;
  final int Function() selectedIndex;
  final ValueChanged<int> onSelected;

  /// 再次点击当前选中项时触发（例如滚动回顶部）。
  final VoidCallback? onReselect;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: animation,
      builder: (context, _) {
        final current = selectedIndex().clamp(0, labels.length - 1);
        final control = SegmentedControl<int>(
          segments: [
            for (var i = 0; i < labels.length; i++) (i, labels[i]),
          ],
          value: current,
          onChanged: onSelected,
        );
        final reselect = onReselect;
        if (reselect == null) {
          return control;
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            return Listener(
              behavior: HitTestBehavior.translucent,
              onPointerUp: (event) {
                final width = constraints.maxWidth;
                if (width <= 0) {
                  return;
                }
                final dx = event.localPosition.dx;
                if (dx < 0 || dx > width) {
                  return;
                }
                final index = (dx / (width / labels.length)).floor().clamp(
                  0,
                  labels.length - 1,
                );
                if (index == current) {
                  reselect();
                }
              },
              child: control,
            );
          },
        );
      },
    );
  }
}
