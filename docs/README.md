# Auto Marketplace App 🚗

Кроссплатформенный маркетплейс автомобилей на Flutter с backend’ом на Supabase, реализованный по принципам Clean Architecture.

## 📱 Возможности (текущий статус)

- 🔐 Авторизация/регистрация через Supabase (email/password) + заготовки под OAuth (Google/Apple).
- 🚗 Управление объявлениями, поиск и фильтрация (доменная логика готова, UI постепенно подключается к Supabase).
- 💬 Чаты продавцов и покупателей, избранное, профиль и статистика (backend-слой реализован, UI в разработке).
- 🌐 Локализация: RU / KK / EN, тёмная и светлая темы, премиальный Material 3 дизайн.
- 🗺️ Интеграция с картами (Google Maps), поддержка загрузки фото в Supabase Storage.

## 🛠️ Технологический стек

| Слой/задача        | Технологии и пакеты                                                                 |
|--------------------|--------------------------------------------------------------------------------------|
| UI                 | Flutter 3.22+, Material 3, Riverpod 2.x, GoRouter, Google Fonts, premium widgets     |
| Backend (BaaS)     | Supabase (PostgreSQL, Auth, Storage, Realtime), собственные SQL-сценарии             |
| Генерация кода     | freezed, json_serializable, build_runner                                             |
| Утилиты            | linting (flutter_lints), intl, cached_network_image, shimmer, carousel_slider и др.  |

## 🧱 Архитектура и структура

- Clean Architecture + feature-first.
- `core/` — инфраструктура (config, router, theme, localization, providers, utils).
- `features/` — фичи (auth, car_listing, chat, favorites, profile, home и т.д.).
- `shared/` — переиспользуемые UI-компоненты (glass card, premium button и т.п.).
- SQL и документация по Supabase в корне репозитория (`SUPABASE_DATABASE_SETUP.sql`, `TEST_DATA.sql`, `SUPABASE_SETUP_GUIDE.md` и др.).

```
lib/
├── core/                # Конфигурация, тема, локализация, router, utils
├── features/            # Функциональные модули по принципу feature-first
├── shared/              # Общие презентационные компоненты и виджеты
└── main.dart            # Точка входа, инициализация Supabase и провайдеров
```

## ⚙️ Настройка окружения

### 1. Пререквизиты

- Flutter SDK ≥ 3.22 (`flutter --version`)
- Dart SDK ≥ 3.4
- Аккаунт в [Supabase](https://supabase.com) и созданный проект
- Android Studio / VS Code (по желанию) с Flutter-плагинами
- Android SDK 21+ / iOS 12+

### 2. Настройка Supabase

1. Создайте новый проект в Supabase Console.
2. Выполните SQL-скрипт `SUPABASE_DATABASE_SETUP.sql` через **SQL Editor**.
3. Создайте public bucket `car-images` (раздел **Storage**).
4. Отключите подтверждение email в **Authentication → Providers → Email** (см. `DISABLE_EMAIL_CONFIRMATION.md`).
5. (Опционально) Сгенерируйте тестовые объявления скриптом `TEST_DATA.sql` (замените `USER_ID_HERE` на реальный `auth.users.id`).

Подробные инструкции: `SUPABASE_SETUP_GUIDE.md`, `SUPABASE_SETUP_QUICK.md`, `BACKEND_VERIFICATION_GUIDE.md`, `RUN_COMMANDS.md`, `QUICK_START.md`.

### 3. Переменные окружения / `--dart-define`

Проект не хранит ключи в репозитории. Для запуска и сборок передавайте Supabase URL и anon key:

```powershell
# PowerShell (Windows)
$env:SUPABASE_URL = "https://<your-project-ref>.supabase.co"
$env:SUPABASE_ANON_KEY = "eyJhbGciOi..."

flutter run -d windows `
  --dart-define=SUPABASE_URL=$env:SUPABASE_URL `
  --dart-define=SUPABASE_ANON_KEY=$env:SUPABASE_ANON_KEY
```

```bash
# macOS / Linux
export SUPABASE_URL="https://<your-project-ref>.supabase.co"
export SUPABASE_ANON_KEY="eyJhbGciOi..."

flutter run -d macos \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY

flutter run -d linux \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
```

> Настройте `--dart-define` в IDE/CI run configuration. Service role ключ **никогда** не используйте в клиентском коде.

## 🚀 Первый запуск

```bash
cd auto_app

flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter gen-l10n

flutter run -d windows \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY

# Linux desktop (Ubuntu/Debian)
sudo apt update
sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev

flutter run -d linux \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
```

Проверить подключение можно:
- `check_db.sh` (запустить с `SUPABASE_URL`/`SUPABASE_ANON_KEY` в окружении);
- `dart run test_connection.dart` (использует переменные окружения);
- `SupabaseVerification` (`lib/core/utils/supabase_verification.dart`).

### 🔁 Демо-режим без бэкенда

Если Supabase временно недоступен или таблицы пустые, приложение автоматически подставляет демонстрационные объявления, изображения и сохранённые поиски (см. `lib/core/data/demo_data.dart`). Это позволяет прогонять UI/UX и презентовать функционал без реального бэкенда. После появления данных в Supabase мок-контент скрывается.

## 🧪 Тестирование и качество

```bash
flutter analyze
flutter test
flutter test --coverage     # отчёт покрытия
```

## 📦 Сборки

```bash
# Windows
flutter build windows --release \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY

# Android
flutter build apk --release \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY

flutter build appbundle --release \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY

# iOS
flutter build ios --release \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
```

> **Важно.** На CI/локальной машине должен быть установлен Android SDK (`sdkmanager`, `ANDROID_HOME`). Если `flutter build` завершается ошибкой `No Android SDK found`, установите [Android Commandline Tools](https://developer.android.com/studio#command-tools), скачайте нужные платформы (`sdkmanager "platform-tools" "platforms;android-33"`), пропишите `ANDROID_HOME` и добавьте `sdkmanager`/`adb` в `PATH`.

## 🔐 Безопасность

- Не коммитьте реальные Supabase ключи (anon/service role) и другие секреты.
- Используйте переменные окружения, менеджеры секретов, `.env` (локально) или CI Secrets.
- При утечке ключей сразу перевыпускайте их в Supabase Console.
- Логируйте только безопасные данные, не выводите токены в консоль.

## 📚 Полезные документы

- `ARCHITECTURE_PLAN.md` — архитектура приложения и дорожная карта.
- `DEVELOPMENT_PLAN.md`, `PLAN_RAZVITIYA.md`, `PHASE_2_PROGRESS.md` — план доработок.
- `PROJECT_READY.md`, `PHASE_1_COMPLETE.md` — отчёты о статусе.
- `RUN_COMMANDS.md`, `QUICK_START.md`, `FINAL_SETUP_STEPS.md`, `SETUP_STATUS.md` — пошаговые инструкции.
- `IMAGES_GUIDE.md` — работа с ассетами/фото.

## 📸 Скриншоты

Перед релизом обновите папку `assets/images/screenshots/` актуальными изображениями экранов (минимум 1242×2688 для iOS, 1080×2400 для Android) и подключите их в README:

- `assets/images/screenshots/login_dark.png` — экран входа
- `assets/images/screenshots/home_dashboard.png` — главная
- `assets/images/screenshots/search_results.png` — поиск
- `assets/images/screenshots/chat_thread.png` — чат
- `assets/images/screenshots/profile_stats.png` — профиль

```markdown
![Главная](assets/images/screenshots/home_dashboard.png)
```

## ✅ Релизный чеклист

- [ ] `flutter clean && flutter pub get`
- [ ] `flutter analyze` без предупреждений/ошибок
- [ ] `flutter test` + smoke-гонки ключевых сценариев (логин → поиск → чат)
- [ ] Обновлены скриншоты, версии (`pubspec.yaml` → `version:`) и changelog
- [ ] Собраны релизные артефакты:
  - `build/app/outputs/flutter-apk/app-release.apk`
  - `build/app/outputs/bundle/release/app-release.aab`
  - (опционально) `build/windows/runner/Release`
- [ ] Проверена работа релизной сборки с боевым Supabase (anon key)
- [ ] Подготовлена подпись (Android keystore / iOS certificates) и инструкции по деплою

## 🤝 Участие

1. Fork → `git checkout -b feature/my-feature`.
2. Внесите изменения, добавьте тесты.
3. Убедитесь, что `flutter analyze` и `flutter test` успешно проходят.
4. Откройте Pull Request с описанием изменений.

## 📄 Лицензия

Проект распространяется по лицензии MIT — см. [LICENSE](../LICENSE).

---

Auto Marketplace развивается — присоединяйтесь, создавайте задачи и предлагайте улучшения. Связь: issues/PR или Telegram @automarketplace. 🚀
