@echo off
chcp 65001 >nul
color 0B
title Flutter Auto Installer
cls

echo ========================================
echo     FLUTTER AUTO INSTALLER
echo     for Auto Marketplace Project
echo ========================================
echo.

:: Check for admin rights
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo ⚠️ Требуются права администратора!
    echo Перезапустите с правами администратора.
    pause
    exit /b 1
)

set FLUTTER_VERSION=stable
set FLUTTER_PATH=C:\flutter
set ANDROID_SDK_PATH=%LOCALAPPDATA%\Android\Sdk

echo [1] Установка Flutter SDK...
echo ----------------------------------------

:: Check if Flutter already exists
if exist "%FLUTTER_PATH%\bin\flutter.bat" (
    echo ✅ Flutter уже установлен в %FLUTTER_PATH%
    goto :update_flutter
)

echo 📥 Загрузка Flutter SDK...
echo Это может занять несколько минут...

:: Download Flutter using PowerShell
powershell -Command "& { $ProgressPreference = 'SilentlyContinue'; Invoke-WebRequest -Uri 'https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.16.5-stable.zip' -OutFile '%TEMP%\flutter.zip' }"

if not exist "%TEMP%\flutter.zip" (
    echo ❌ Ошибка загрузки Flutter SDK
    pause
    exit /b 1
)

echo 📦 Распаковка Flutter SDK...
powershell -Command "Expand-Archive -Path '%TEMP%\flutter.zip' -DestinationPath 'C:\' -Force"

if not exist "%FLUTTER_PATH%\bin\flutter.bat" (
    echo ❌ Ошибка распаковки Flutter SDK
    pause
    exit /b 1
)

echo ✅ Flutter SDK установлен в %FLUTTER_PATH%
del "%TEMP%\flutter.zip" 2>nul

:update_flutter
echo.
echo [2] Обновление Flutter...
echo ----------------------------------------
cd /d "%FLUTTER_PATH%"
call bin\flutter upgrade --force
echo.

echo [3] Настройка переменных окружения...
echo ----------------------------------------

:: Add Flutter to PATH
powershell -Command "[Environment]::SetEnvironmentVariable('Path', [Environment]::GetEnvironmentVariable('Path', 'User') + ';%FLUTTER_PATH%\bin', 'User')"
echo ✅ Flutter добавлен в PATH

:: Set FLUTTER_HOME
powershell -Command "[Environment]::SetEnvironmentVariable('FLUTTER_HOME', '%FLUTTER_PATH%', 'User')"
echo ✅ FLUTTER_HOME установлен

:: Refresh environment variables
set "PATH=%PATH%;%FLUTTER_PATH%\bin"
echo.

echo [4] Установка Android SDK (если требуется)...
echo ----------------------------------------
if not exist "%ANDROID_SDK_PATH%" (
    echo ⚠️ Android SDK не найден
    echo Рекомендуется установить Android Studio
    echo https://developer.android.com/studio
) else (
    echo ✅ Android SDK найден
    powershell -Command "[Environment]::SetEnvironmentVariable('ANDROID_HOME', '%ANDROID_SDK_PATH%', 'User')"
    powershell -Command "[Environment]::SetEnvironmentVariable('ANDROID_SDK_ROOT', '%ANDROID_SDK_PATH%', 'User')"
)
echo.

echo [5] Принятие лицензий Android...
echo ----------------------------------------
if exist "%ANDROID_SDK_PATH%\tools\bin\sdkmanager.bat" (
    call "%ANDROID_SDK_PATH%\tools\bin\sdkmanager.bat" --licenses
) else if exist "%ANDROID_SDK_PATH%\cmdline-tools\latest\bin\sdkmanager.bat" (
    call "%ANDROID_SDK_PATH%\cmdline-tools\latest\bin\sdkmanager.bat" --licenses
) else (
    echo ⚠️ sdkmanager не найден
)
echo.

echo [6] Настройка Flutter...
echo ----------------------------------------
call "%FLUTTER_PATH%\bin\flutter" config --enable-web
call "%FLUTTER_PATH%\bin\flutter" config --enable-windows-desktop
call "%FLUTTER_PATH%\bin\flutter" config --android-sdk "%ANDROID_SDK_PATH%"
echo.

echo [7] Установка необходимых компонентов...
echo ----------------------------------------
call "%FLUTTER_PATH%\bin\flutter" doctor --android-licenses
echo.

echo [8] Финальная проверка...
echo ----------------------------------------
call "%FLUTTER_PATH%\bin\flutter" doctor
echo.

echo [9] Установка зависимостей проекта...
echo ----------------------------------------
cd /d "C:\Users\user\auto_app"
if exist pubspec.yaml (
    echo 📦 Устанавливаю зависимости проекта...
    call "%FLUTTER_PATH%\bin\flutter" pub get
    echo ✅ Зависимости установлены
) else (
    echo ❌ Проект не найден в C:\Users\user\auto_app
)
echo.

echo ========================================
echo     ✅ УСТАНОВКА ЗАВЕРШЕНА!
echo ========================================
echo.
echo Что дальше:
echo 1. Перезапустите командную строку или IDE
echo 2. Запустите check_flutter_setup.bat для проверки
echo 3. Откройте проект в Android Studio
echo.
echo Полезные команды:
echo - flutter doctor          (проверка установки)
echo - flutter devices         (список устройств)
echo - flutter run            (запуск приложения)
echo - flutter pub get        (установка зависимостей)
echo.
pause
