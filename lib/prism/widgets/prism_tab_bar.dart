import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// 用 prism_ui [Chip] 实现的横向可滚动分类条，替代 Material TabBar。
///
/// [animation] 传 `TabController`，[selectedIndex] 读取当前索引，[onSelected]
/// 调用 `TabController.animateTo`，与原有 TabBarView 联动。
class PrismTabBar extends StatelessWidget {
  const PrismTabBar({
    super.key,
    required this.labels,
    required this.animation,
    required this.selectedIndex,
    required this.onSelected,
    this.height = 40,
    this.padding = const EdgeInsets.symmetric(horizontal: 14),
  });

  final List<String> labels;
  final Listenable animation;
  final int Function() selectedIndex;
  final ValueChanged<int> onSelected;
  final double height;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: animation,
      builder: (context, _) {
        final current = selectedIndex();
        return SizedBox(
          height: height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: padding,
            itemCount: labels.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              return Center(
                child: Chip(
                  label: labels[index],
                  selected: current == index,
                  onPressed: () => onSelected(index),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
