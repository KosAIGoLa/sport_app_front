# Patched wakelock_plus (local)

Vendored from `wakelock_plus` **1.6.1** (pub.dev).

## Why

Flutter warns:

> Your app uses plugins that apply Kotlin Gradle Plugin (KGP): wakelock_plus

`media_kit_video` depends on `wakelock_plus`, which applied `kotlin-android` in its Android Gradle file. Future Flutter / AGP versions reject that.

## Change

`android/build.gradle`:

- Removed `apply plugin: 'kotlin-android'`
- Removed `kotlinOptions` block
- Keep Kotlin sources under `src/main/kotlin` (compiled via app/AGP Built-in Kotlin + stdlib)

## Remove this patch when

Upstream publishes a release that no longer applies KGP:

- https://github.com/fluttercommunity/wakelock_plus/issues/135

Then delete `packages/wakelock_plus` and the `dependency_overrides` entry in the app `pubspec.yaml`.
