# R8 混淆规则（release）
#
# 背景：Flutter 3.50 起 Gradle 插件默认对 release 开启 R8 minify，而自带的
# flutter_proguard_rules.pro 只保留 io.flutter.*。
#
# shared_preferences_android 2.5.x 用 jnigen 生成 JNI 桥接：桥接代码编译在
# 预编译 .so 里，运行时用字符串 FindClass/GetMethodID 找类和方法
# （kotlin/Result、kotlin/coroutines/Continuation、getAll 的精确签名……）。
# R8 把这些类改名或裁剪后，.so 里的字符串对不上 → ClassNotFoundException /
# NoSuchMethodError → 应用启动即「初始化失败」（已实测踩过两次：
# kotlin/coroutines/Continuation→y4，kotlin/Result 被裁剪）。
#
# 因此凡是「原生代码按名字找 Java/Kotlin 类」的依赖（jnigen、flutter_rust_bridge、
# OCR 插件等）都必须按原名保留，逐个类打补丁会一直漏，直接整棵保留：
# - kotlin/kotlinx 标准库：jnigen 桥接的全部按名引用
# - com.example.l78z：本包类（MainActivity 之外的插件/生成类）防原生侧按名查找

-keep class kotlin.** { *; }
-keep class kotlinx.coroutines.** { *; }
-keep class com.example.l78z.** { *; }
-dontwarn kotlin.**
-dontwarn kotlinx.coroutines.**
