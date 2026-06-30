# Flutter rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Flutter engine references Play Core for deferred components — not used in this app
-dontwarn com.google.android.play.core.**

# Syncfusion PDF
-keep class com.syncfusion.** { *; }
-dontwarn com.syncfusion.**

# flutter_native_splash — keeps the splash dismiss channel handler alive
-keep class net.jonhanson.flutter_native_splash.** { *; }

# ffmpeg_kit_flutter_new
-keep class com.antonkarpenko.ffmpegkit.** { *; }
-dontwarn com.antonkarpenko.**

# pdfx (PDF page rendering)
-keep class io.scer.pdfx.** { *; }
-dontwarn io.scer.pdfx.**

# record (microphone / voice recorder)
-keep class com.llfbandit.record.** { *; }
-dontwarn com.llfbandit.**

# jni / jni_flutter (used by pdfx and others)
-keep class com.github.dart_lang.jni.** { *; }
-keep class com.github.dart_lang.jni_flutter.** { *; }
-dontwarn com.github.dart_lang.**

# file_picker
-keep class com.mr.flutter.plugin.filepicker.** { *; }

# share_plus
-keep class dev.fluttercommunity.plus.share.** { *; }

# permission_handler
-keep class com.baseflow.permissionhandler.** { *; }

# Keep native crash symbols for debugging
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
