import 'dart:io';

import 'package:PiliPlus/main.dart' show MyApp;
import 'package:PiliPlus/pages/setting/pages/prism_ui_setting.dart';
import 'package:PiliPlus/utils/font_utils.dart';
import 'package:PiliPlus/utils/path_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter/widgets.dart' show Builder, Scrollable, Widget;
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'package:prism_ui/prism_ui.dart' as prism;

Widget _host(Widget child) => GetMaterialApp(
  debugShowCheckedModeBanner: false,
  theme: material.ThemeData(
    colorScheme: material.ColorScheme.fromSeed(
      seedColor: const material.Color(0xFFF04D13),
    ),
  ),
  home: Builder(
    builder: (context) {
      final mq = material.MediaQuery.of(context);
      return prism.MeasureScope(
        measure: prism.Measure.of(context, 1.0),
        child: prism.Theme(
          data: prism.ThemeData(
            colorScheme: prism.seededColorScheme(
              seedColor: const material.Color(0xFFF04D13),
              brightness: material.Brightness.light,
              style: prism.ColorStyle.vivid,
            ),
          ),
          child: prism.ViewScope(
            size: mq.size,
            isMobile: false,
            child: child,
          ),
        ),
      );
    },
  ),
);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    appSupportDirPath = Directory.systemTemp.createTempSync('piliplus_ui_').path;
    tmpDirPath = appSupportDirPath;
    await GStorage.init();
  });

  testWidgets('Prism UI 设置页可调节色彩风格、字体样式与控件密度', (tester) async {
    await tester.pumpWidget(_host(const PrismUiSettingPage()));
    await tester.pump(const Duration(seconds: 1));

    // 区块与组件存在
    expect(find.text('Prism UI 设置'), findsOneWidget);
    expect(find.text('预设色板'), findsOneWidget);
    expect(find.text('色彩风格'), findsOneWidget);
    expect(find.text('暖橙'), findsOneWidget);
    expect(find.text('B站粉'), findsOneWidget);

    // 切换色彩风格 -> 柔和 (index 1)
    await tester.ensureVisible(find.text('柔和'));
    await tester.pump();
    await tester.tap(find.text('柔和'));
    await tester.pump(const Duration(seconds: 1));
    expect(GStorage.setting.get(SettingBoxKey.prismColorStyle), 1);
    expect(find.text('表面带一丝主色色相，整体更柔和'), findsOneWidget);

    // ── 字体样式：字体、字重、字号 ──
    await tester.scrollUntilVisible(
      find.text('字体样式'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(find.text('苹方'), findsOneWidget);
    expect(find.text('思源黑体'), findsOneWidget);
    expect(find.text('默认 · 系统苹方'), findsOneWidget);

    // 选择内置开源字体「霞鹜文楷」
    await tester.scrollUntilVisible(
      find.text('霞鹜文楷'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('霞鹜文楷'));
    await tester.pump();
    await tester.tap(find.text('霞鹜文楷'));
    await tester.pump(const Duration(seconds: 1));
    expect(GStorage.setting.get(SettingBoxKey.appFont), FontUtils.lxgwWenKaiFamily);
    expect(FontUtils.fontFamily, FontUtils.lxgwWenKaiFamily);
    expect(FontUtils.isCustom, isFalse);
    expect(find.text('思源宋体'), findsOneWidget);

    // 拖动字重滑块：默认 w400 之外应写入新档位
    final weightSlider = find.byType(prism.Slider).at(0);
    await tester.ensureVisible(weightSlider);
    await tester.pump();
    await tester.drag(weightSlider, const Offset(100, 0));
    await tester.pump(const Duration(milliseconds: 600));
    final weightIndex = GStorage.setting.get(SettingBoxKey.appFontWeightV2) as int?;
    expect(weightIndex, isNotNull);
    expect(weightIndex, isNot(3));
    expect(Pref.appFontWeight, material.FontWeight.values[weightIndex!]);

    // 拖动字号滑块：默认 1.0 之外应写入新倍率
    final scaleSlider = find.byType(prism.Slider).at(1);
    await tester.ensureVisible(scaleSlider);
    await tester.pump();
    await tester.drag(scaleSlider, const Offset(80, 0));
    await tester.pump(const Duration(milliseconds: 600));
    expect(Pref.defaultTextScale, greaterThan(1.0));

    // 切换控件密度 -> 紧凑 (index 2)
    await tester.scrollUntilVisible(
      find.text('控件密度'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.scrollUntilVisible(
      find.text('紧凑'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('紧凑'));
    await tester.pump();
    await tester.tap(find.text('紧凑'));
    await tester.pump(const Duration(seconds: 1));
    expect(GStorage.setting.get(SettingBoxKey.prismTapTarget), 2);

    // 实时预览区域在下方，滚动后应可见
    await tester.scrollUntilVisible(
      find.text('实时预览'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(find.text('实时预览'), findsOneWidget);
    expect(find.text('组件预览'), findsOneWidget);

    // 恢复默认：色板、色彩风格、字体、字重、字号、密度全部归位
    await tester.scrollUntilVisible(
      find.text('恢复默认'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('恢复默认'));
    await tester.pump();
    await tester.tap(find.text('恢复默认'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 200));
    expect(GStorage.setting.get(SettingBoxKey.prismColorStyle), 0);
    expect(GStorage.setting.get(SettingBoxKey.prismTapTarget), 0);
    expect(GStorage.setting.get(SettingBoxKey.appFont), isNull);
    expect(FontUtils.appFont.fontFamily, isNull);
    expect(FontUtils.isCustom, isFalse);
    expect(FontUtils.fontFamily, FontUtils.defaultFontFamily);
    expect(GStorage.setting.get(SettingBoxKey.appFontWeightV2), 3);
    expect(Pref.appFontWeight, material.FontWeight.normal);
    expect(Pref.defaultTextScale, 1.0);

    // 确保主题可重建
    expect(MyApp.getAllTheme, returnsNormally);
  });
}
