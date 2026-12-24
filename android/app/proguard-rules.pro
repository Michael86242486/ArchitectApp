# Add project specific ProGuard rules here.
# By default, the flags in this file are appended to flags specified
# in /public/ArchitectApp/android/app/build.gradle
# You can control all options via the `proguardFiles` block in build.gradle.

-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }
-dontwarn io.flutter.embedding.**
