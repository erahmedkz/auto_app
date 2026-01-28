---
description: How to run the Auto Marketplace application
---

# Running Auto Marketplace

## Prerequisites
- Docker Desktop installed and running
- Flutter SDK installed
- Node.js 20+ installed

## Quick Start

// turbo-all

### 1. Start Database and Backend
```bash
cd c:\Users\user\Downloads\auto_app
docker-compose up -d
```

### 2. Wait for containers to be healthy
```bash
docker-compose ps
```
You should see both `auto-marketplace-db` and `auto-marketplace-api` running.

### 3. Run Flutter App
```bash
flutter run -d chrome --web-port=8080
```

### 4. Access the Application
Open http://localhost:8080 in your browser.

## Test Credentials
- Email: demo@automarket.kz
- Password: Demo123456!

## Stopping the Application

### Stop Flutter
Press `q` in the Flutter terminal.

### Stop Backend and Database
```bash
docker-compose down
```

## Database Migration (if needed)
If you add new columns to the database schema:
```bash
docker exec auto-marketplace-db psql -U postgres -d auto_marketplace -c "YOUR_SQL_COMMAND"
```

## Rebuilding Backend
After changing backend code:
```bash
docker-compose up -d --build backend
```

## Troubleshooting

### Backend not responding
```bash
docker-compose logs backend
```

### Database issues
```bash
docker-compose logs postgres
```

### Reset everything
```bash
docker-compose down -v
docker-compose up -d
```
