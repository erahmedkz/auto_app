# 📘 Документация проекта Auto Marketplace

## 1. Общая информация

| Раздел | Описание |
|--------|----------|
| Назначение | Кроссплатформенный маркетплейс по продаже автомобилей (аналог Kolesa.kz). |
| Платформы | Desktop (Windows, Linux, macOS), Android (при наличии SDK). |
| Стек | Flutter 3.22+, Dart 3.4+, Supabase (PostgreSQL, Auth, Storage, Realtime), Riverpod 2.x, GoRouter, freezed/json_serializable. |
| Архитектура | Clean Architecture + feature-first структура, разделение на `core`, `features`, `shared`. |
| Данные | Supabase (таблицы `cars`, `users`, `favorites`, `chats`, `messages`, `saved_searches`). При отсутствии данных — демо-набор (`lib/core/data/demo_data.dart`). |

---

## 2. Функциональные модули

| Модуль | Функции |
|--------|---------|
| Auth (`features/auth`) | Email/Password login/registration, OAuth-заготовки (Google/Apple), забыл пароль. |
| Home (`features/home`) | Категории, популярные бренды, избранные подборки, грид объявлений. |
| Search (`features/search`) | Фильтры (марка, город, цена, год), сохранённые поиски, поиск по тексту. |
| Listings (`features/car_listing`) | Детали объявления, добавление/редактирование авто, похожие машины, загрузка фото. |
| Favorites (`features/favorites`) | Поток избранных карточек, добавление/удаление, empty state. |
| Chat (`features/chat`) | Список диалогов, просмотр сообщений, отправка текста, отметка прочтения. |
| Profile (`features/profile`) | Статистика, мои объявления, настройки, выход. |
| Shared | Переиспользуемые виджеты: `CarCard`, премиум-кнопки, glassmorphism, bottom-nav и т.д. |

---

## 3. Архитектура и слои

```
lib/
├── core/        # Конфигурация, тема, локализация, маршрутизация, utils, demo-data
├── features/    # Изолированные фичи (presentation/domain/data внутри каждой)
├── shared/      # Общие UI-компоненты
└── main.dart    # Инициализация Supabase, ProviderScope, Router
```

### Потоки данных

1. **Presentation** (виджеты/экраны) → Riverpod providers.
2. **Domain** (репозитории, модели, бизнес-логика) → Supabase API.
3. **Data**: Supabase REST, Storage и Realtime + fallback данные из `DemoData`.
4. **State**: Riverpod (Provider/StateNotifier/StreamProvider).

### Маршрутизация

- GoRouter (`core/router/app_router.dart`).
- ShellRoute для нижней навигации (Home/Search/Add/Favorites/Profile).
- Отдельные маршруты для чатов, настроек, auth.

---

## 4. Supabase: сущности и политика безопасности

| Таблица | Назначение | Основные поля |
|---------|------------|---------------|
| `users` | Профили пользователей | `id`, `email`, `name`, `metadata`, `stats` |
| `cars` | Объявления | `brand`, `model`, `price`, `mileage`, `images`, `views_count`, `is_featured`, `is_active` |
| `favorites` | Избранные объявления | `user_id`, `car_id`, `car_*` denorm поля |
| `chats` | Диалоги | `participant_ids`, `last_message`, `unread_count`, `car_ref` |
| `messages` | Сообщения | `chat_id`, `sender_id`, `type`, `status`, `read_by`, `image_urls` |
| `saved_searches` | Сохранённые фильтры | `id`, `user_id`, `filters`, `created_at` |

### Рекомендации по безопасности

- Row Level Security включён для каждой таблицы (см. `SUPABASE_DATABASE_SETUP.sql`).
- Используется только `anon key`, сервисный ключ НЕ попадает в клиент.
- Storage bucket `car-images` публичен на чтение, загрузка только для авторизованных.

---

## 5. Темы и UI

- Тема оформлена в `core/theme/app_theme.dart`, цвета — `core/theme/app_colors.dart`.
- По умолчанию активна светлая тема; переключение хранится в SharedPreferences.
- Акценты: Electric Blue/Neon Cyan, стеклянные карточки, премиум-градиенты.
- Демо-данные содержат реальные изображения (с Unsplash) для полноценной презентации.

---

## 6. Конфигурация и переменные

| Файл/путь | Описание |
|-----------|----------|
| `.env` | `SUPABASE_URL`, `SUPABASE_ANON_KEY` |
| `lib/core/config/supabase_config.dart` | Читает значения из `const String.fromEnvironment` |
| `LAUNCH_GUIDE.md` | Пошаговый запуск на Linux/Windows/macOS |
| `RELEASE_CHECKLIST.md` | Чеклист перед публикацией |

---

## 7. CLI-команды

```bash
flutter analyze
flutter test
flutter run -d linux \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
flutter build linux --release --dart-define=...
flutter build apk --release --dart-define=...
```

---

## 8. Демо-режим

- Файл `lib/core/data/demo_data.dart` содержит 5 объявлений, сохранённые поиски.
- Репозитории (`car_repository`, `saved_search_providers`) автоматически возвращают демо-декоратор, если Supabase не отвечает/пустой.
- Это позволяет запускать UI без подготовки базы и презентовать функционал оффлайн.

---

## 9. План доработок (см. `DEVELOPMENT_PLAN.md`)

- Улучшения UX: onboarding, дополнительные анимации и пустые состояния.
- Валидация форм и уведомления.
- Расширенные возможности чата (вложения, reply, пуш-уведомления).
- Автотесты (unit/widget), аналитика и Crashlytics.

---

## 10. Материалы и ссылки

- `ARCHITECTURE_PLAN.md` — детальный план архитектуры.
- `PROJECT_READY.md`, `PHASE_1_COMPLETE.md`, `PHASE_2_PROGRESS.md` — отчётные документы.
- `RUN_COMMANDS.md`, `FINAL_SETUP_STEPS.md`, `SUPABASE_SETUP_GUIDE.md` — оригинальные инструкции по настройке.
- `IMAGES_GUIDE.md` — работа с ассетами и скриншотами.

---

💡 Используйте эту документацию вместе с `LAUNCH_GUIDE.md`, чтобы быстро развернуть проект, понять структуру и презентовать ключевые возможности Auto Marketplace. Информация регулярно обновляется по мере развития проекта. Если требуется более детальное или техническое описание, загляните в файлы `DEVELOPMENT_PLAN.md` и `PHASE_2_TESTING_GUIDE.md`. 
