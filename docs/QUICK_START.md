# 🚀 Auto Marketplace - Quick Start Guide

## Операция "НЕЗАВИСИМОСТЬ" - Свой PostgreSQL Backend

---

## 📋 Требования

- **Docker** и **Docker Compose** (для backend)
- **Flutter SDK** 3.9+ (для frontend)
- **Node.js** 18+ (опционально, для локальной разработки backend)

---

## 🏁 Быстрый Старт

### 1. Запуск Backend (Docker)

```bash
# Перейдите в папку проекта
cd c:\Users\user\Downloads\auto_app

# Запустите PostgreSQL + API
docker-compose up -d postgres backend

# Проверьте что всё работает
curl http://localhost:3000/health
```

### 2. Запуск Frontend (Flutter Web)

```bash
# В новом терминале
cd c:\Users\user\Downloads\auto_app

# Установите зависимости
flutter pub get

# Запустите в браузере
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000
```

---

## 🐳 Docker Команды

```bash
# Запустить всё (PostgreSQL + API)
docker-compose up -d

# Запустить с pgAdmin (для управления БД)
docker-compose --profile admin up -d

# Посмотреть логи
docker-compose logs -f backend

# Остановить всё
docker-compose down

# Полный сброс (удалить данные)
docker-compose down -v
```

---

## 🌐 Endpoints

| Сервис | URL | Описание |
|--------|-----|----------|
| **API** | http://localhost:3000 | REST API |
| **API Health** | http://localhost:3000/health | Проверка здоровья |
| **pgAdmin** | http://localhost:5050 | Управление БД |
| **Flutter Web** | http://localhost:8080 | Фронтенд |

---

## 🔐 Тестовые Данные

После запуска Docker доступен тестовый пользователь:

- **Email:** demo@automarket.kz
- **Password:** Demo123456!

---

## 📁 Структура Проекта

```
auto_app/
├── backend/              # Node.js API
│   ├── src/
│   │   ├── index.js      # Главный файл
│   │   ├── db.js         # PostgreSQL подключение
│   │   ├── routes/       # API маршруты
│   │   └── middleware/   # JWT и др.
│   ├── Dockerfile
│   └── package.json
├── docker/
│   ├── init.sql          # Схема БД
│   └── nginx.conf        # Конфиг для production
├── lib/                  # Flutter код
│   ├── core/
│   │   ├── config/       # API конфигурация
│   │   ├── services/     # API сервис
│   │   └── providers/    # Riverpod провайдеры
│   └── features/         # Фичи (auth, cars, chat...)
├── docker-compose.yml    # Docker оркестрация
├── Dockerfile            # Flutter Web build
└── .env                  # Переменные окружения
```

---

## 🛠️ Разработка

### Локальный Backend (без Docker)

```bash
cd backend
npm install
npm run dev
```

### Flutter с Hot Reload

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000
```

---

## 📊 API Endpoints

### Auth
- `POST /api/auth/register` - Регистрация
- `POST /api/auth/login` - Вход
- `GET /api/auth/me` - Текущий пользователь
- `POST /api/auth/logout` - Выход

### Cars
- `GET /api/cars` - Список авто (с фильтрами)
- `GET /api/cars/featured` - Рекомендуемые
- `GET /api/cars/recent` - Последние
- `GET /api/cars/:id` - Детали авто
- `GET /api/cars/search/query?q=...` - Поиск

### Favorites
- `GET /api/favorites` - Избранное
- `POST /api/favorites/:carId` - Добавить
- `DELETE /api/favorites/:carId` - Удалить

### Chats
- `GET /api/chats` - Список чатов
- `GET /api/chats/:id/messages` - Сообщения
- `POST /api/chats/:id/messages` - Отправить

### Users
- `GET /api/users/:id` - Профиль
- `GET /api/users/:id/cars` - Авто пользователя
- `PATCH /api/users/me` - Обновить профиль

---

## ✅ Готово!

Армия "auto_app" теперь независима от Supabase!
Используется собственный PostgreSQL Backend.

**Главнокомандующий, операция завершена!** 🎖️
