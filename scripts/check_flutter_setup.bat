@echo off
chcp 65001 >nul
color 0A
title Flutter Setup Diagnostic Tool
cls

echo ========================================
echo     FLUTTER DIAGNOSTIC TOOL
echo     Auto Marketplace Project Setup
echo ========================================
echo.

echo [1] Проверка переменных окружения...
echo ----------------------------------------
echo PATH: %PATH%
echo.
echo FLUTTER_HOME: %FLUTTER_HOME%
echo ANDROID_HOME: %ANDROID_HOME%
echo ANDROID_SDK_ROOT: %ANDROID_SDK_ROOT%
echo JAVA_HOME: %JAVA_HOME%
echo.

echo [2] Проверка установки Flutter...
echo ----------------------------------------
where flutter 2>nul
if %errorlevel% neq 0 (
    echo ❌ Flutter НЕ НАЙДЕН в PATH!
    echo.
    echo Попытка найти Flutter в стандартных местах...
    if exist "C:\flutter\bin\flutter.bat" (
        echo ✓ Найден в C:\flutter
        set "PATH=%PATH%;C:\flutter\bin"
    ) else if exist "C:\src\flutter\bin\flutter.bat" (
        echo ✓ Найден в C:\src\flutter
        set "PATH=%PATH%;C:\src\flutter\bin"
    ) else if exist "%USERPROFILE%\flutter\bin\flutter.bat" (
        echo ✓ Найден в %USERPROFILE%\flutter
        set "PATH=%PATH%;%USERPROFILE%\flutter\bin"
    ) else (
        echo ❌ Flutter не найден. Требуется установка!
        echo.
        echo Скачайте Flutter SDK с: https://flutter.dev/docs/get-started/install/windows
        goto :check_dart
    )
) else (
    echo ✅ Flutter найден в PATH
)
echo.

flutter --version 2>nul
echo.

echo [3] Проверка установки Dart...
echo ----------------------------------------
where dart 2>nul
if %errorlevel% neq 0 (
    echo ❌ Dart НЕ НАЙДЕН в PATH!
) else (
    echo ✅ Dart найден
    dart --version
)
echo.

:check_dart
echo [4] Проверка Java...
echo ----------------------------------------
where java 2>nul
if %errorlevel% neq 0 (
    echo ❌ Java НЕ НАЙДЕНА!
) else (
    echo ✅ Java найдена
    java -version 2>&1 | findstr "version"
)
echo.

echo [5] Проверка Android SDK...
echo ----------------------------------------
if exist "%ANDROID_HOME%" (
    echo ✅ Android SDK найден: %ANDROID_HOME%
) else if exist "%ANDROID_SDK_ROOT%" (
    echo ✅ Android SDK найден: %ANDROID_SDK_ROOT%
) else if exist "%LOCALAPPDATA%\Android\Sdk" (
    echo ✅ Android SDK найден: %LOCALAPPDATA%\Android\Sdk
) else (
    echo ❌ Android SDK НЕ НАЙДЕН!
)
echo.

echo [6] Flutter Doctor (полная диагностика)...
echo ----------------------------------------
flutter doctor -v 2>nul
if %errorlevel% neq 0 (
    echo.
    echo ❌ Flutter doctor не может запуститься
)
echo.

echo [7] Проверка проекта...
echo ----------------------------------------
cd /d "C:\Users\user\auto_app"
if exist pubspec.yaml (
    echo ✅ Проект найден в C:\Users\user\auto_app
    echo.
    echo Попытка получить зависимости...
    flutter pub get 2>nul
    if %errorlevel% equ 0 (
        echo ✅ Зависимости успешно загружены
    ) else (
        echo ❌ Ошибка при загрузке зависимостей
    )
) else (
    echo ❌ Файл pubspec.yaml не найден!
)
echo.

echo [8] Список доступных устройств...
echo ----------------------------------------
flutter devices 2>nul
echo.

echo [9] Версии пакетов проекта...
echo ----------------------------------------
flutter pub deps 2>nul | findstr "^|--"
echo.

echo ========================================
echo     ИТОГОВЫЕ РЕКОМЕНДАЦИИ
echo ========================================

if not defined FLUTTER_HOME (
    echo ⚠️ Установите переменную FLUTTER_HOME
)

if not defined ANDROID_HOME (
    if not defined ANDROID_SDK_ROOT (
        echo ⚠️ Установите ANDROID_HOME или ANDROID_SDK_ROOT
    )
)

if not defined JAVA_HOME (
    echo ⚠️ Установите переменную JAVA_HOME
)

echo.
echo Нажмите любую клавишу для выхода...
pause >nul
