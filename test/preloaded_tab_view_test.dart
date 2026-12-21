import 'package:PiliPlus/pages/main/widgets/preloaded_tab_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final _created = <String, int>{};
final _disposed = <String, int>{};

class _Probe extends StatefulWidget {
  const _Probe(this.label);

  final String label;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  int _count = 0;

  @override
  void initState() {
    super.initState();
    _created.update(widget.label, (v) => v + 1, ifAbsent: () => 1);
  }

  @override
  void dispose() {
    _disposed.update(widget.label, (v) => v + 1, ifAbsent: () => 1);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: Column(
        children: [
          Text('${widget.label}:$_count'),
          GestureDetector(
            onTap: () => setState(() => _count++),
            child: Text('${widget.label}+'),
          ),
        ],
      ),
    );
  }
}

Widget _tabs(int index, {bool animate = false}) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(
    child: SizedBox(
      width: 400,
      height: 600,
      child: PreloadedTabView(
        index: index,
        animate: animate,
        preloadDelay: const Duration(milliseconds: 100),
        preloadStagger: const Duration(milliseconds: 50),
        children: const [_Probe('A'), _Probe('B'), _Probe('C')],
      ),
    ),
  ),
);

void main() {
  setUp(() {
    _created.clear();
    _disposed.clear();
  });

  testWidgets('先只构建当前页，随后按延迟依次预加载并保留各页状态', (tester) async {
    await tester.pumpWidget(_tabs(0));
    // 首帧只构建首页
    expect(_created, {'A': 1});
    expect(find.text('A:0'), findsOneWidget);
    expect(find.text('B:0'), findsNothing);
    expect(find.text('C:0'), findsNothing);

    // 延迟后挂载第二个页面，第三个页面再等一个间隔
    await tester.pump(const Duration(milliseconds: 120));
    expect(_created, {'A': 1, 'B': 1});
    expect(find.text('B:0'), findsOneWidget);
    expect(find.text('C:0'), findsNothing);

    await tester.pump(const Duration(milliseconds: 60));
    expect(_created, {'A': 1, 'B': 1, 'C': 1});

    // 操作 A 页状态，再切到已预加载的 B：不应重新创建，A 状态保留
    await tester.tap(find.text('A+'));
    await tester.pump();
    expect(find.text('A:1'), findsOneWidget);

    await tester.pumpWidget(_tabs(1));
    await tester.pump();
    expect(_created, {'A': 1, 'B': 1, 'C': 1});
    expect(_disposed, isEmpty);
    expect(find.text('A:1'), findsOneWidget);
    expect(find.text('B:0'), findsOneWidget);

    // 切回 A 也不重建
    await tester.pumpWidget(_tabs(0));
    await tester.pump();
    expect(_created, {'A': 1, 'B': 1, 'C': 1});
    expect(_disposed, isEmpty);
    expect(find.text('A:1'), findsOneWidget);
  });

  testWidgets('开启切换动画时新旧页面同时参与过渡，结束后恢复单页', (tester) async {
    await tester.pumpWidget(_tabs(0, animate: true));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_created, {'A': 1, 'B': 1, 'C': 1});

    await tester.pumpWidget(_tabs(1, animate: true));
    await tester.pump(const Duration(milliseconds: 100));
    // 过渡中：新旧两页带非零横向位移（隐藏页位移为 0）
    final moving = tester
        .widgetList<FractionalTranslation>(find.byType(FractionalTranslation))
        .where((e) => e.translation.dx != 0)
        .length;
    expect(moving, 2);
    await tester.pump(const Duration(milliseconds: 300));
    final stillMoving = tester
        .widgetList<FractionalTranslation>(find.byType(FractionalTranslation))
        .where((e) => e.translation.dx != 0)
        .length;
    expect(stillMoving, 0);
    expect(_created, {'A': 1, 'B': 1, 'C': 1});
    expect(_disposed, isEmpty);
  });

  testWidgets('预加载完成前切页也会立即挂载目标页且不会重复构建', (tester) async {
    await tester.pumpWidget(_tabs(0));
    expect(_created, {'A': 1});
    // 预加载定时器尚未触发就切到 C
    await tester.pumpWidget(_tabs(2));
    await tester.pump();
    expect(_created.containsKey('C'), isTrue);
    expect(find.text('C:0'), findsOneWidget);
    // 定时器触发后只补挂载 B，不会重复创建 C
    await tester.pump(const Duration(milliseconds: 500));
    expect(_created, {'A': 1, 'B': 1, 'C': 1});
  });
}
