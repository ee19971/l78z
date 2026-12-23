# 本项目 Android 混淆（R8）补充规则
#
# shared_preferences_android 2.5.x 的 Dart 端经 jnigen（JNI 直连）按精确
# JVM 签名查找 Kotlin suspend 方法，其第三参数类型是
# kotlin.coroutines.Continuation。R8 默认会把 kotlin.coroutines 类改名
# （实测混淆成 y4），运行时按原名查找导致启动即
# NoSuchMethodError: SharedPreferencesApiRegistrar.getAll。
# Flutter 自带的 flutter_proguard_rules 只 keep 了 io.flutter.* 类，
# 管不到 kotlin.coroutines，这里补上。
-keep class kotlin.coroutines.** { *; }
