# Mindful new UI version

Updated 30 Nov 2026 from Mindful-updated_1__1_ldy8.zip (Mindful 1.2.0+120, com.mindful.android).

Only lib/ changed (about 33 files, plus new files bedtime_toggle_button.dart, lib/ui/features/blocking/, add_website_field.dart and websites_blocking_panel.dart).

The fixed build files from the mindful-apk-build branch were kept unchanged: .github/workflows/build.yml (release keystore step), android/build.gradle (compileSdk 36 fix for plugin libraries), android/settings.gradle (AGP 9.3.1 / Kotlin 2.4.20), android/app/build.gradle (NDK 28.2.13676358, Kotlin JVM target 17, resValues), android/gradle.properties (kotlin.jvm.target.validation.mode=warning) and android/gradle/wrapper/gradle-wrapper.properties (Gradle 9.5.0).
