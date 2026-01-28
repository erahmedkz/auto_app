@echo off
chcp 65001 >nul
color 0A
title Подготовка проекта для Android Studio
cls

echo ╔════════════════════════════════════════════════════════╗
echo ║   ПОДГОТОВКА ПРОЕКТА ДЛЯ ANDROID STUDIO              ║
echo ╚════════════════════════════════════════════════════════╝
echo.

cd /d "C:\Users\user\auto_app"

echo [1/5] Проверка Flutter...
echo ════════════════════════════════════════════════════════
C:\src\flutter\bin\flutter --version
if %errorlevel% neq 0 (
    echo ❌ Flutter не найден!
    pause
    exit /b 1
)
echo ✅ Flutter найден
echo.

echo [2/5] Очистка проекта...
echo ════════════════════════════════════════════════════════
C:\src\flutter\bin\flutter clean
echo ✅ Проект очищен
echo.

echo [3/5] Установка зависимостей...
echo ════════════════════════════════════════════════════════
C:\src\flutter\bin\flutter pub get
if %errorlevel% neq 0 (
    echo ❌ Ошибка установки зависимостей
    pause
    exit /b 1
)
echo ✅ Зависимости установлены
echo.

echo [4/5] Генерация кода (freezed, json)...
echo ════════════════════════════════════════════════════════
C:\src\flutter\bin\flutter pub run build_runner build --delete-conflicting-outputs
echo ✅ Код сгенерирован
echo.

echo [5/5] Проверка устройств...
echo ════════════════════════════════════════════════════════
C:\src\flutter\bin\flutter devices
echo.

echo ╔════════════════════════════════════════════════════════╗
echo ║              ✅ ПРОЕКТ ГОТОВ!                         ║
echo ╚════════════════════════════════════════════════════════╝
echo.
echo 📝 Что делать дальше:
echo.
echo 1. Откройте Android Studio
echo 2. File → Open → C:\Users\user\auto_app
echo 3. Дождитесь индексации проекта
echo 4. Создайте эмулятор (Device Manager)
echo 5. Нажмите Run (зеленая стрелка)
echo.
echo 📖 Подробная инструкция: ANDROID_STUDIO_SETUP.md
echo ⚡ Быстрый старт: QUICK_START_ANDROID_STUDIO.md
echo.
pause
