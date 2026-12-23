//作者: ee && 3180749809@qq.com
//创建时间: 2026年 10月 13日
//RustRover: l78z
//作用: 应用级设置模型与首装时区探测的测试。

//Copyright (c) 2026 by ee19971 3180749809@qq.com, All Rights Reserved.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l78z/yemian/app_settings.dart';
import 'package:l78z/yemian/timezone_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // AppSettingsModel 是全局单例，跑之前把状态清回默认，避免上一个用例残留。
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final s = AppSettingsModel.instance;
    s.locale = null;
    s.fontScale = 1.0;
    s.fontFamily = kFontFamilyWenKai;
    s.customFontPath = null;
    s.customFontLoaded = false;
  });

  test('load：空 prefs 时保持默认（跟随系统 / 1.0 / 霞鹜文楷）', () async {
    await AppSettingsModel.instance.load();
    final s = AppSettingsModel.instance;
    expect(s.locale, isNull);
    expect(s.fontScale, 1.0);
    expect(s.fontFamily, kFontFamilyWenKai);
    expect(s.effectiveFontFamily, kFontFamilyWenKai);
  });

  test('load：zh_CN / en 与字号、字体族一起恢复', () async {
    SharedPreferences.setMockInitialValues({
      'app_locale': 'zh_CN',
      'app_font_scale': 1.2,
      'app_font_family': kFontFamilySerif,
    });
    await AppSettingsModel.instance.load();
    final s = AppSettingsModel.instance;
    expect(s.locale, const Locale('zh', 'CN'));
    expect(s.fontScale, closeTo(1.2, 1e-9));
    expect(s.fontFamily, kFontFamilySerif);
    expect(s.effectiveFontFamily, kFontFamilySerif);
  });

  test('setFontScale 夹在 0.85–1.4，防手滑拖出离谱值', () async {
    await AppSettingsModel.instance.setFontScale(0.5);
    expect(AppSettingsModel.instance.fontScale, closeTo(0.85, 1e-9));
    await AppSettingsModel.instance.setFontScale(2.0);
    expect(AppSettingsModel.instance.fontScale, closeTo(1.4, 1e-9));
  });

  test('setLocale 写回 prefs，load 后能还原', () async {
    await AppSettingsModel.instance.setLocale(const Locale('en'));
    // 清掉内存值模拟「重启后再读一次」；prefs 里已经有上次写入的 'en'。
    AppSettingsModel.instance.locale = null;
    await AppSettingsModel.instance.load();
    expect(AppSettingsModel.instance.locale, const Locale('en'));
  });

  test('kCountryCodeToLocation 关键国家映射到首都', () {
    expect(kCountryCodeToLocation['CN'], 'Asia/Shanghai');
    expect(kCountryCodeToLocation['JP'], 'Asia/Tokyo');
    expect(kCountryCodeToLocation['US'], 'America/New_York');
  });

  test('自定义字体：文件缺失时 effectiveFontFamily 回落系统默认', () async {
    final s = AppSettingsModel.instance;
    await s.setCustomFontPath('X:\\不存在\\nowhere.ttf');
    expect(s.fontFamily, kFontFamilyCustom);
    expect(s.customFontLoaded, isFalse);
    // 注册失败 → 主题拿不到族名，回退系统默认。
    expect(s.effectiveFontFamily, isNull);
    // prefs 里路径和档位都记下了，重启后按原路径再试一次。
    final sp = await SharedPreferences.getInstance();
    expect(sp.getString('app_custom_font_path'), 'X:\\不存在\\nowhere.ttf');
    expect(sp.getString('app_font_family'), kFontFamilyCustom);

    await s.clearCustomFontPath();
    expect(s.customFontPath, isNull);
    expect(s.fontFamily, 'system');
    expect(sp.getString('app_custom_font_path'), isNull);
  });

  test('主题色：默认朱砂，可切换并写回 prefs，脏 id 回落默认', () async {
    final s = AppSettingsModel.instance;
    expect(s.themeColorId, kThemeColorDefault);
    expect(s.themeColor, kThemeColors[kThemeColorDefault]);

    await s.setThemeColor('dailan');
    expect(s.themeColorId, 'dailan');
    expect(s.themeColor, kThemeColors['dailan']);

    // 脏 id 直接忽略，不改当前值。
    await s.setThemeColor('not-a-color');
    expect(s.themeColorId, 'dailan');

    // 写回 prefs，模拟重启后读回。
    s.themeColorId = kThemeColorDefault;
    await s.load();
    expect(s.themeColorId, 'dailan');
  });

  test('detectLocalCity：任何环境都返回一个真实存在的城市', () {
    final city = detectLocalCity();
    expect(city.location, isNotEmpty);
    expect(city.name, isNotEmpty);
  });
}
