import 'package:PiliPlus/prism/l10n.dart';
import 'package:PiliPlus/prism/palette.dart';
import 'package:PiliPlus/prism/theme.dart';
import 'package:PiliPlus/prism/widgets/prism_immersive_scope.dart';
import 'package:PiliPlus/prism/widgets/prism_segmented_tab_bar.dart';
import 'package:PiliPlus/prism/widgets/prism_palette_picker.dart';
import 'package:PiliPlus/prism/widgets/prism_search_entry.dart';
import 'package:PiliPlus/prism/widgets/prism_stat_row.dart';
import 'package:PiliPlus/prism/widgets/prism_tab_bar.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

Widget _app(Widget child) => prism.PrismApp(
  theme: prism.ThemeData(
    colorScheme: prism.seededColorScheme(
      seedColor: const Color(0xFFF04D13),
      brightness: Brightness.light,
      style: prism.ColorStyle.vivid,
    ),
  ),
  localizationsDelegates: const [PrismLocalizationsDelegate()],
  builder: (context, c) => prism.MeasureScope(
    measure: prism.Measure.of(context, 1.0),
    child: prism.ViewScope(
      size: MediaQuery.sizeOf(context),
      isMobile: true,
      child: c!,
    ),
  ),
  home: Center(child: child),
);

void main() {
  testWidgets('FlClash 预设色板渲染 10 个预设并可回调', (tester) async {
    int? picked;
    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          child: PrismPalettePicker(
            selected: 0,
            onSelected: (i) => picked = i,
          ),
        ),
      ),
    );
    expect(PrismPalette.values.length, 10);
    for (final p in PrismPalette.values) {
      expect(find.text(p.label), findsOneWidget);
    }
    // 点击第一个色块
    final swatch = find.byType(prism.PressSurface).first;
    await tester.tap(swatch);
    await tester.pump();
    expect(picked, 0);
  });

  testWidgets('PrismTabBar 渲染分类并响应点击', (tester) async {
    final selected = ValueNotifier<int>(0);
    int? tapped;
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 360,
          child: PrismTabBar(
            labels: const ['直播', '推荐', '热门'],
            animation: selected,
            selectedIndex: () => selected.value,
            onSelected: (i) => tapped = i,
          ),
        ),
      ),
    );
    expect(find.text('直播'), findsOneWidget);
    expect(find.text('推荐'), findsOneWidget);
    await tester.tap(find.text('热门'));
    await tester.pumpAndSettle();
    expect(tapped, 2);
  });

  testWidgets('PrismSearchEntry 与 PrismStatRow 可交互', (tester) async {
    var taps = 0;
    int? statTap;
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 320,
              child: PrismSearchEntry(
                hint: const Text('搜索'),
                onTap: () => taps++,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: 320,
              child: PrismStatRow(
                items: [
                  (value: '3', label: '动态', onTap: () => statTap = 0),
                  (value: '22', label: '关注', onTap: null),
                  (value: '0', label: '粉丝', onTap: null),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    expect(find.text('动态'), findsOneWidget);
    await tester.tap(find.byType(PrismSearchEntry));
    await tester.pump();
    expect(taps, 1);
    await tester.tap(find.text('3'));
    await tester.pump();
    expect(statTap, 0);
  });

  test('PrismTheme 色彩风格与控件密度映射', () {
    expect(
      PrismTheme.colorStyles.length,
      PrismTheme.colorStyleLabels.length,
    );
    expect(PrismTheme.styleOf(1), prism.ColorStyle.tinted);
    expect(PrismTheme.styleOf(3), prism.ColorStyle.monochrome);
    expect(PrismTheme.styleOf(99), prism.ColorStyle.vivid);
    expect(PrismTheme.tapTargetOf(0), isNull);
    expect(PrismTheme.tapTargetOf(1), prism.TapTargetSize.padded);
    expect(PrismTheme.tapTargetOf(2), prism.TapTargetSize.shrinkWrap);
  });

  testWidgets('PrismSegmentedTabBar 长条分类栏渲染并响应点击', (tester) async {
    PrismTheme.build(seedColor: const Color(0xFFF04D13));
    int? tapped;
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 360,
          child: PrismSegmentedTabBar(
            labels: const ['直播', '推荐', '热门'],
            animation: ValueNotifier(1),
            selectedIndex: () => 1,
            onSelected: (i) => tapped = i,
          ),
        ),
      ),
    );
    expect(find.text('直播'), findsOneWidget);
    expect(find.text('推荐'), findsOneWidget);
    expect(find.text('热门'), findsOneWidget);
    await tester.tap(find.text('热门'));
    await tester.pump(const Duration(seconds: 1));
    expect(tapped, 2);
  });

  testWidgets('PrismImmersiveScope 仅在沉浸式布局下暴露状态栏高度', (tester) async {
    late double outside;
    late double immersive;
    late double normal;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(padding: EdgeInsets.only(top: 36)),
        child: Builder(
          builder: (context) {
            outside = PrismImmersiveScope.topInsetOf(context);
            return PrismImmersiveScope(
              immersive: true,
              child: Builder(
                builder: (context) {
                  immersive = PrismImmersiveScope.topInsetOf(context);
                  return PrismImmersiveScope(
                    immersive: false,
                    child: Builder(
                      builder: (context) {
                        normal = PrismImmersiveScope.topInsetOf(context);
                        return const SizedBox.shrink();
                      },
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );

    expect(outside, 0);
    expect(immersive, 36);
    expect(normal, 0);
  });
}
