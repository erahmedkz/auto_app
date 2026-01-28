@echo off
chcp 65001 >nul
color 0E
title Auto Marketplace - Flutter Runner
cls

echo ========================================
echo     AUTO MARKETPLACE PROJECT RUNNER
echo ========================================
echo.

cd /d "C:\Users\user\auto_app"

echo [1] Проверка Flutter...
echo ----------------------------------------
where flutter >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Flutter не найден в PATH
    echo Попытка использовать локальный путь...
    
    if exist "C:\flutter\bin\flutter.bat" (
        set "PATH=%PATH%;C:\flutter\bin"
        echo ✅ Flutter найден в C:\flutter
    ) else (
        echo ❌ КРИТИЧЕСКАЯ ОШИБКА: Flutter не установлен!
        echo Запустите install_flutter.bat для установки
        pause
        exit /b 1
    )
) else (
    echo ✅ Flutter найден
)
echo.

echo [2] Очистка кэша проекта...
echo ----------------------------------------
flutter clean 2>nul
echo ✅ Кэш очищен
echo.

echo [3] Получение зависимостей...
echo ----------------------------------------
flutter pub get
if %errorlevel% neq 0 (
    echo ❌ Ошибка при загрузке зависимостей
    echo Попытка исправить...
    flutter pub cache repair
    flutter pub get --force-upgrade
)
echo.

echo [4] Генерация необходимых файлов...
echo ----------------------------------------
:: Generate freezed files
flutter pub run build_runner build --delete-conflicting-outputs 2>nul
echo ✅ Файлы сгенерированы
echo.

echo [5] Проверка доступных устройств...
echo ----------------------------------------
flutter devices
echo.

echo [6] Выберите режим запуска:
echo ----------------------------------------
echo 1. Запустить на подключенном устройстве/эмуляторе
echo 2. Запустить в Chrome (Web версия)
echo 3. Запустить в Windows (Desktop версия)
echo 4. Показать список устройств
echo 5. Запустить Android эмулятор
echo 6. Сборка APK файла
echo 7. Выход
echo.

set /p choice="Выберите опцию (1-7): "

if "%choice%"=="1" goto :run_mobile
if "%choice%"=="2" goto :run_web
if "%choice%"=="3" goto :run_windows
if "%choice%"=="4" goto :show_devices
if "%choice%"=="5" goto :start_emulator
if "%choice%"=="6" goto :build_apk
if "%choice%"=="7" exit

echo ❌ Неверный выбор
pause
goto :end

:run_mobile
echo.
echo 🚀 Запуск на мобильном устройстве...
echo ----------------------------------------
flutter run --verbose
goto :end

:run_web
echo.
echo 🌐 Запуск Web версии...
echo ----------------------------------------
flutter run -d chrome --web-port 8080
goto :end

:run_windows
echo.
echo 💻 Запуск Windows версии...
echo ----------------------------------------
flutter run -d windows
goto :end

:show_devices
echo.
echo 📱 Доступные устройства:
echo ----------------------------------------
flutter devices -v
pause
goto :end

:start_emulator
echo.
echo 📱 Запуск Android эмулятора...
echo ----------------------------------------
echo Доступные эмуляторы:
flutter emulators
echo.
set /p emulator_name="Введите имя эмулятора: "
flutter emulators --launch %emulator_name%
timeout /t 30
flutter run
goto :end

:build_apk
echo.
echo 📦 Сборка APK файла...
echo ----------------------------------------
flutter build apk --release
if %errorlevel% equ 0 (
    echo.
    echo ✅ APK успешно собран!
    echo 📍 Расположение: build\app\outputs\flutter-apk\app-release.apk
    echo.
    explorer "build\app\outputs\flutter-apk"
) else (
    echo ❌ Ошибка при сборке APK
)
pause
goto :end

:end
echo.
echo ========================================
echo Нажмите любую клавишу для выхода...
pause >nul
