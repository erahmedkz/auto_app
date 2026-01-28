# 🚀 Release Checklist (Auto Marketplace)

Последняя проверка: `2025-10-10`

## 1. Code Quality

- [x] `flutter analyze` (warnings only about optional `const` – можно игнорировать перед релизом)
- [ ] `flutter test` (прогоните перед выкладкой — в репозитории нет UI-тестов)
- [ ] Smoke-тесты вручную: логин → поиск → карточка авто → чат → избранное → профиль

## 2. Supabase & Config

- [x] Переменные окружения: `SUPABASE_URL`, `SUPABASE_ANON_KEY`
- [x] Проверка backend’а (`SupabaseVerification`, `check_db.sh`)
- [ ] Продовые политики RLS перепроверены после миграций
- [ ] Storage bucket `car-images` наполнен продовыми изображениями

## 3. Скриншоты & Маркетинговые материалы

- [ ] Обновлены PNG/JPG в `assets/images/screenshots/`
- [ ] README содержит свежие превью экранов
- [ ] Обновлен changelog (опционально: `PHASE_2_PROGRESS.md`)

## 4. Сборки

| Платформа | Команда | Статус | Артефакт |
|-----------|---------|--------|----------|
| Android APK | `flutter build apk --release --dart-define=...` | ⚠️ Android SDK не установлен (см. README) | `build/app/outputs/flutter-apk/app-release.apk` |
| Android AAB | `flutter build appbundle --release --dart-define=...` | ⚠️ Android SDK не установлен | `build/app/outputs/bundle/release/app-release.aab` |
| Windows | `flutter build windows --release --dart-define=...` | ⬜ Не запускалось | `build/windows/runner/Release` |
| Linux/macOS | `flutter build <platform> --release ...` | ⬜ По необходимости | -- |

> После установки Android SDK повторите сборку и подпишите APK/AAB keystore'ом.

## 5. Подписание и выкладка

- [ ] Android keystore добавлен в `android/key.properties` (НЕ коммитится)
- [ ] iOS: актуальные сертификаты и provisioning profile
- [ ] CI/CD обновлён командами сборки из README
- [ ] Настроены маркеты (Google Play / App Store) и метаданные

## 6. Post-release

- [ ] Мониторинг Supabase (Logs, Realtime)
- [ ] Crash/analytics (опционально: Firebase Crashlytics/Sentry)
- [ ] План обновлений (см. `DEVELOPMENT_PLAN.md`, Недельный бэклог)

---

> При дальнейших проверках обновляйте дату вверху файла, отмечайте завершённые пункты и добавляйте ссылки на артефакты (Google Drive, S3, CI).***
