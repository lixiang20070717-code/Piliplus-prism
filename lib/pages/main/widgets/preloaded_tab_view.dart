import 'dart:async';

import 'package:flutter/widgets.dart';

/// 预加载主 Tab 容器：先只挂载当前页，首帧完成后短暂延迟把其余页面在后台挂载并
/// 完成布局（含 Sliver 列表与图片请求），切换时直接显示已就绪的页面，避免首次
/// 进入出现闪白或骨架屏跳动。
///
/// 未选中的页面保持挂载（滚动位置、数据状态不丢失），但禁用绘制、命中测试、
/// 焦点、语义与动画；[animate] 为 true 时提供原 TabBarView 类似的横向滑入动画。
class PreloadedTabView extends StatefulWidget {
  const PreloadedTabView({
    super.key,
    required this.index,
    required this.children,
    this.animate = false,
    this.preloadDelay = const Duration(milliseconds: 60),
    this.preloadStagger = const Duration(milliseconds: 80),
    this.transitionDuration = const Duration(milliseconds: 280),
  });

  final int index;
  final List<Widget> children;

  /// 对应设置项「首页切换页面动画」。
  final bool animate;

  /// 首帧后等待多久开始预加载第一个未挂载页面。
  final Duration preloadDelay;

  /// 每个待预加载页面之间的间隔，避免同一帧集中构建造成掉帧。
  final Duration preloadStagger;

  final Duration transitionDuration;

  @override
  State<PreloadedTabView> createState() => _PreloadedTabViewState();
}

class _PreloadedTabViewState extends State<PreloadedTabView>
    with SingleTickerProviderStateMixin {
  final Set<int> _mounted = {};
  final List<Timer> _timers = [];
  late final AnimationController _controller;
  late final CurvedAnimation _curve;
  int? _fromIndex;
  int _direction = 1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.transitionDuration,
      value: 1,
    );
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);
    // 首帧只构建当前页，首页先完成首屏渲染与网络请求
    _mounted.add(widget.index);
    WidgetsBinding.instance.addPostFrameCallback((_) => _schedulePreload());
  }

  void _schedulePreload() {
    if (!mounted) return;
    final pending = [
      for (var i = 0; i < widget.children.length; i++)
        if (i != widget.index) i,
    ];
    var delay = widget.preloadDelay;
    for (final i in pending) {
      _timers.add(
        Timer(delay, () {
          if (!mounted || _mounted.contains(i)) return;
          setState(() => _mounted.add(i));
        }),
      );
      delay += widget.preloadStagger;
    }
  }

  @override
  void didUpdateWidget(covariant PreloadedTabView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.children.length != oldWidget.children.length) {
      _mounted.removeWhere((i) => i >= widget.children.length);
    }
    if (oldWidget.index != widget.index) {
      _mounted.add(widget.index);
      if (widget.animate) {
        _direction = widget.index > oldWidget.index ? 1 : -1;
        _fromIndex = oldWidget.index;
        _controller
          ..duration = widget.transitionDuration
          ..forward(from: 0);
      } else {
        _fromIndex = null;
        _controller
          ..stop()
          ..value = 1;
      }
    } else if (!widget.animate && _fromIndex != null) {
      _fromIndex = null;
      _controller
        ..stop()
        ..value = 1;
    }
  }

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.children.length;
    return ClipRect(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final animating =
              widget.animate && _fromIndex != null && _controller.isAnimating;
          final t = _curve.value;
          return Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.hardEdge,
            children: [
              for (var i = 0; i < count; i++)
                Positioned.fill(
                  key: ValueKey(i),
                  child: _buildSlot(i, animating: animating, t: t),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSlot(int index, {required bool animating, required double t}) {
    if (!_mounted.contains(index)) {
      return const SizedBox.shrink();
    }
    final isCurrent = index == widget.index;
    final isLeaving = animating && index == _fromIndex;
    final visible = isCurrent || isLeaving;
    final dx = animating && visible
        ? (isCurrent ? _direction * (1 - t) : -_direction * t)
        : 0.0;
    // 包装层级保持不变，切换/动画只改变属性，避免页面 Element 被重建而丢失状态
    return FractionalTranslation(
      translation: Offset(dx, 0),
      child: Opacity(
        opacity: visible ? 1 : 0,
        child: IgnorePointer(
          ignoring: !isCurrent,
          child: ExcludeFocus(
            excluding: !visible,
            child: ExcludeSemantics(
              excluding: !visible,
              child: TickerMode(
                enabled: visible,
                child: widget.children[index],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
