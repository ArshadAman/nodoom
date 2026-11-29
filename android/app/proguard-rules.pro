# Keep Flutter embedding & platform plugins
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep No Doom services, receivers, widget provider, and native bridge
-keep class com.nodoom.no_doom.** { *; }

# Keep SQLite / Drift native classes if referenced
-keep class org.sqlite.** { *; }
-dontwarn org.sqlite.**

# Ignore optional Play Core deferred component classes not bundled in APK
-dontwarn com.google.android.play.core.**
