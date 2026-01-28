# 🚀 Руководство по запуску Auto Marketplace

Это краткая инструкция, как развернуть и запустить проект на локальной машине (Linux, Windows, macOS) и проверить ключевые сценарии.

---

## 1. Пререквизиты

| Инструмент | Версия/примечание |
|------------|-------------------|
| Flutter    | ≥ 3.22 (проверьте `flutter --version`) |
| Dart       | ≥ 3.4 (в комплекте с Flutter) |
| Git        | для клонирования репозитория |
| Supabase   | созданный проект + доступ к Dashboard |
| Android SDK (опционально) | для мобильных сборок |

### Linux Desktop (Ubuntu/Debian)

```bash
sudo apt update
sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev
```

---

## 2. Клонирование и подготовка кода

```bash
git clone <repo-url>
cd auto_app

flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter gen-l10n
```

---

## 3. Настройка Supabase

1. **Создайте проект** в [Supabase](https://supabase.com/dashboard).
2. Выполните SQL-скрипт `SUPABASE_DATABASE_SETUP.sql` (SQL Editor).
3. Создайте public bucket `car-images` (Storage).
4. Отключите подтверждение email (`DISABLE_EMAIL_CONFIRMATION.md`).
5. (Опционально) импортируйте `TEST_DATA.sql`.

### Переменные окружения

Создайте `.env` в корне проекта:

```dotenv
SUPABASE_URL=https://<project-ref>.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOi...
```

> **Важно:** используйте **anon key**, service_role никогда не добавляйте в клиент.

---

## 4. Запуск приложения

### Linux / macOS

```bash
export $(grep SUPABASE_URL .env)
export $(grep SUPABASE_ANON_KEY .env)

flutter run -d linux \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
```

### Windows

```powershell
$env:SUPABASE_URL = "https://<project-ref>.supabase.co"
$env:SUPABASE_ANON_KEY = "eyJhbGciOi..."

flutter run -d windows `
  --dart-define=SUPABASE_URL=$env:SUPABASE_URL `
  --dart-define=SUPABASE_ANON_KEY=$env:SUPABASE_ANON_KEY
```

### Android (по желанию)

```bash
flutter run -d <android-device-id> \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
```

---

## 5. Проверка подключения

- `check_db.sh` — скрипт для быстрой проверки API.
- `dart run test_connection.dart` — гарантирует, что Supabase отвечает.
- `lib/core/utils/supabase_verification.dart` — комплексная проверка колонок, storage и CRUD.

> Если Supabase недоступен, проект автоматически покажет набор демонстрационных объявлений (`lib/core/data/demo_data.dart`), что позволит оценить UI/UX.

---

## 6. Рекомендуемый сценарий smoke-теста

1. **Авторизация**: регистрация → вход → выход.
2. **Главная**: проверка карточек, избранного, сохранённых поисков.
3. **Поиск/фильтры**: измените параметры, проверьте сохранение фильтра.
4. **Карточка автомобиля**: галерея, характеристики, кнопка “Написать”.
5. **Чат**: отправка сообщения, отметка прочтения.
6. **Профиль**: просмотр статистики, мои объявления.

---

## 7. Полезные команды

```bash
flutter analyze             # статический анализ
flutter test                # (если добавите тесты)
flutter build linux --release \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
```

---

🔥 Всё готово — после прохождения smoke-теста приложение можно презентовать или собирать релизные артефакты (см. `RELEASE_CHECKLIST.md`). Удачного запуска! 
