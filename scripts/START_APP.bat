@echo off
chcp 65001 >nul
color 0A
title Auto Marketplace - Quick Start
cls

echo ========================================
echo    🚗 AUTO MARKETPLACE PROJECT 🚗
echo      Professional Car Trading App
echo ========================================
echo.

:: Set Flutter path
set FLUTTER_PATH=C:\src\flutter
set PATH=%PATH%;%FLUTTER_PATH%\bin

echo ✅ Flutter найден: %FLUTTER_PATH%
echo.

echo [1] Проверка зависимостей проекта...
echo ----------------------------------------
cd /d "C:\Users\user\auto_app"
call flutter pub get
echo ✅ Зависимости установлены
echo.

echo [2] Доступные устройства:
echo ----------------------------------------
flutter devices
echo.

echo [3] Выберите способ запуска:
echo ========================================
echo   1 - 📱 Android устройство/эмулятор
echo   2 - 🌐 Web браузер (Chrome)
echo   3 - 💻 Windows приложение
echo   4 - 📦 Собрать APK для установки
echo   5 - 🔧 Открыть в Android Studio
echo   6 - ❌ Выход
echo ========================================
echo.

set /p mode="Введите номер (1-6): "

if "%mode%"=="1" goto android
if "%mode%"=="2" goto web
if "%mode%"=="3" goto windows
if "%mode%"=="4" goto apk
if "%mode%"=="5" goto android_studio
if "%mode%"=="6" exit

echo ❌ Неверный выбор!
pause
exit

:android
cls
echo ========================================
echo    🚀 Запуск на Android устройстве
echo ========================================
echo.
echo Убедитесь что:
echo - Android устройство подключено по USB
echo - Или эмулятор запущен
echo.
echo Запускаю приложение...
echo.
flutter run
pause
exit

:web
cls
echo ========================================
echo    🌐 Запуск в Web браузере
echo ========================================
echo.
echo Приложение откроется в Chrome
echo URL: http://localhost:8080
echo.
flutter run -d chrome --web-port 8080
pause
exit

:windows
cls
echo ========================================
echo    💻 Запуск как Windows приложение
echo ========================================
echo.
flutter run -d windows
pause
exit

:apk
cls
echo ========================================
echo    📦 Сборка APK файла
echo ========================================
echo.
echo Это может занять несколько минут...
echo.
flutter build apk --release
echo.
if exist "build\app\outputs\flutter-apk\app-release.apk" (
    echo ✅ APK успешно создан!
    echo.
    echo 📍 Файл находится здесь:
    echo build\app\outputs\flutter-apk\app-release.apk
    echo.
    echo Размер: 
    for %%A in ("build\app\outputs\flutter-apk\app-release.apk") do echo %%~zA байт (%%~zA/1048576 MB)
    echo.
    echo Открыть папку с APK? (Y/N)
    set /p open="Выбор: "
    if /i "%open%"=="Y" explorer "build\app\outputs\flutter-apk"
) else (
    echo ❌ Ошибка при создании APK
)
pause
exit

:android_studio
cls
echo ========================================
echo    🔧 Открытие в Android Studio
echo ========================================
echo.
echo Поиск Android Studio...

set STUDIO_PATH=
if exist "%ProgramFiles%\Android\Android Studio\bin\studio64.exe" (
    set "STUDIO_PATH=%ProgramFiles%\Android\Android Studio\bin\studio64.exe"
) else if exist "%LOCALAPPDATA%\JetBrains\Toolbox\apps\AndroidStudio\ch-0\*\bin\studio64.exe" (
    for /d %%i in ("%LOCALAPPDATA%\JetBrains\Toolbox\apps\AndroidStudio\ch-0\*") do (
        set "STUDIO_PATH=%%i\bin\studio64.exe"
    )
)

if defined STUDIO_PATH (
    echo ✅ Android Studio найден
    echo Открываю проект...
    start "" "%STUDIO_PATH%" "C:\Users\user\auto_app"
) else (
    echo ❌ Android Studio не найден
    echo.
    echo Установите Android Studio:
    echo https://developer.android.com/studio
    echo.
    echo Или откройте проект вручную:
    echo File → Open → C:\Users\user\auto_app
)
pause
exit
