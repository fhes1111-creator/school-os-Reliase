# School OS v1.0

Русскоязычный школьный дневник для Android на Flutter.

## Сборка APK через GitHub

1. Загрузите **содержимое** этой папки в корень нового репозитория GitHub (ветка `main`), сохранив пути `.github/workflows/build-apk.yml`, `lib/main.dart`, `lib/account.dart` и `pubspec.yaml`.
2. Откройте **Actions → Build School OS APK → Run workflow** (или дождитесь автоматического запуска после push).
3. После зелёной галочки откройте запуск и скачайте **School-OS-v1.0-APK** в разделе **Artifacts**.
4. Распакуйте ZIP и установите `app-release.apk` на Android.

Workflow генерирует стандартные Android-файлы командой `flutter create` и собирает release APK. Этот исходный архив **не содержит готовый APK**.

Исходный код основан на версии 0.4 School OS с исправленным `main.dart`. Сборка этого нового архива отдельно ещё не проверена.
