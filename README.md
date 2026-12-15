# Munzir HTML App Studio V1.0 — Basic
Flutter source starter for importing and running local HTML projects on Android and iOS. No account or backend. Light/dark/system theme, project list, delete, reload and full-screen preview.

**Status:** uncompiled prototype source. Flutter SDK was unavailable in the authoring environment. Do not use with untrusted HTML or confidential data until the security acceptance tests pass. Native platform scaffolding is generated locally, not included in this archive.

## Windows / Android
1. Install Flutter stable, Git, Android Studio and VS Code Flutter extension. Run `flutter doctor -v`, resolve Android issues and run `flutter doctor --android-licenses`.
2. Extract this repository. In PowerShell run `./bootstrap.ps1` (or manually run `flutter create --platforms=android,ios --org com.munzir --project-name munzir_html_app_studio .` then `flutter pub get`). Do not use `--overwrite`. Verify pubspec and lib remain unchanged.
3. If required by plugin versions, set Android minSdk to 23 or higher and compileSdk to the plugin requirement in android/app/build.gradle.kts. Check the generated settings against plugin docs.
4. Run `flutter analyze`, `flutter test`, `flutter devices`, `flutter run`. Import examples/index.html from device storage.
5. Build with `flutter build apk --debug`; install on a test device. Release signing is separate.

## macOS / iOS
Install Flutter, Xcode and CocoaPods as required. Run `bash bootstrap.sh`, `flutter doctor -v`, `flutter test`, `flutter run` on a simulator. Set iOS deployment target to at least 12 or the resolved plugin requirement, whichever is higher, in Xcode and Podfile if present. For a physical device configure a unique bundle ID and signing team in Xcode. Windows cannot locally compile iOS. CI provides an unsigned simulator build check, not a signed IPA.

## Import format
Single self-contained HTML, or ZIP containing index.html at the root plus relative CSS, JS and assets. No PHP, Python, Node server, external CDN or native app export. File size and declared expanded size limit 20 MiB, 500 ZIP entries. ES modules/fetch from file URLs may fail due to origin restrictions. Browser storage persistence is not promised.

## GitHub
Create an empty repository, then `git init`, `git add .`, `git commit -m "Initial Basic Edition"`, `git branch -M main`, `git remote add origin https://github.com/Munzir-Mdn/munzir-html-app-studio.git`, `git push -u origin main`. Review CI results before release. No repository was created or pushed by this delivery.

Docs: [PRD](docs/PRD.md), [Architecture](docs/ARCHITECTURE.md), [UI](docs/UI.md), [Security](docs/SECURITY.md), [Testing](docs/TESTING.md).

References: https://docs.flutter.dev/ ; https://inappwebview.dev/ ; https://developer.apple.com/app-store/review/guidelines/ ; https://developer.android.com/privacy-and-security/risks/webview-unsafe-file-inclusion
