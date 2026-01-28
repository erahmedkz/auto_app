@echo off
chcp 65001 >nul
color 0C
title Flutter Problem Solver
cls

echo ========================================
echo     FLUTTER PROBLEM SOLVER
echo     Автоматическое решение проблем
echo ========================================
echo.

cd /d "C:\Users\user\auto_app"

echo Выберите проблему для решения:
echo ----------------------------------------
echo 1. Flutter/Dart не найден
echo 2. Ошибки с зависимостями (pub get)
echo 3. Ошибки сборки (build errors)
echo 4. Android SDK/Gradle проблемы
echo 5. Полная переустановка зависимостей
echo 6. Ошибки с generated файлами
echo 7. Проблемы с эмулятором
echo 8. Все исправления сразу
echo 9. Выход
echo.

set /p problem="Выберите проблему (1-9): "

if "%problem%"=="1" goto :fix_flutter
if "%problem%"=="2" goto :fix_dependencies
if "%problem%"=="3" goto :fix_build
if "%problem%"=="4" goto :fix_android
if "%problem%"=="5" goto :reinstall_deps
if "%problem%"=="6" goto :fix_generated
if "%problem%"=="7" goto :fix_emulator
if "%problem%"=="8" goto :fix_all
if "%problem%"=="9" exit

:fix_flutter
echo.
echo [FIX] Установка Flutter в переменные окружения...
echo ----------------------------------------

:: Try to find Flutter
set FLUTTER_FOUND=0
if exist "C:\flutter\bin\flutter.bat" (
    set "FLUTTER_PATH=C:\flutter"
    set FLUTTER_FOUND=1
) else if exist "C:\src\flutter\bin\flutter.bat" (
    set "FLUTTER_PATH=C:\src\flutter"
    set FLUTTER_FOUND=1
) else if exist "%USERPROFILE%\flutter\bin\flutter.bat" (
    set "FLUTTER_PATH=%USERPROFILE%\flutter"
    set FLUTTER_FOUND=1
)

if %FLUTTER_FOUND%==1 (
    echo ✅ Flutter найден в %FLUTTER_PATH%
    echo Добавляю в PATH...
    powershell -Command "[Environment]::SetEnvironmentVariable('Path', [Environment]::GetEnvironmentVariable('Path', 'User') + ';%FLUTTER_PATH%\bin;%FLUTTER_PATH%\bin\cache\dart-sdk\bin', 'User')"
    powershell -Command "[Environment]::SetEnvironmentVariable('FLUTTER_HOME', '%FLUTTER_PATH%', 'User')"
    set "PATH=%PATH%;%FLUTTER_PATH%\bin;%FLUTTER_PATH%\bin\cache\dart-sdk\bin"
    echo ✅ Переменные окружения обновлены
) else (
    echo ❌ Flutter не найден. Запустите install_flutter.bat
)
pause
goto :end

:fix_dependencies
echo.
echo [FIX] Исправление проблем с зависимостями...
echo ----------------------------------------
flutter clean
flutter pub cache repair
flutter pub get --force-upgrade
flutter pub upgrade --major-versions
echo ✅ Зависимости обновлены
pause
goto :end

:fix_build
echo.
echo [FIX] Исправление ошибок сборки...
echo ----------------------------------------
flutter clean
rd /s /q "build" 2>nul
rd /s /q ".dart_tool" 2>nul
rd /s /q "android\.gradle" 2>nul
rd /s /q "android\app\build" 2>nul
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
cd android
gradlew.bat clean 2>nul
cd ..
echo ✅ Кэш сборки очищен
pause
goto :end

:fix_android
echo.
echo [FIX] Исправление Android SDK/Gradle...
echo ----------------------------------------

:: Find Android SDK
if exist "%LOCALAPPDATA%\Android\Sdk" (
    set "ANDROID_SDK=%LOCALAPPDATA%\Android\Sdk"
) else if exist "%ANDROID_HOME%" (
    set "ANDROID_SDK=%ANDROID_HOME%"
) else if exist "%ANDROID_SDK_ROOT%" (
    set "ANDROID_SDK=%ANDROID_SDK_ROOT%"
) else (
    echo ❌ Android SDK не найден
    echo Установите Android Studio: https://developer.android.com/studio
    pause
    goto :end
)

echo ✅ Android SDK: %ANDROID_SDK%
powershell -Command "[Environment]::SetEnvironmentVariable('ANDROID_HOME', '%ANDROID_SDK%', 'User')"
powershell -Command "[Environment]::SetEnvironmentVariable('ANDROID_SDK_ROOT', '%ANDROID_SDK%', 'User')"

:: Accept licenses
if exist "%ANDROID_SDK%\cmdline-tools\latest\bin\sdkmanager.bat" (
    echo Y | "%ANDROID_SDK%\cmdline-tools\latest\bin\sdkmanager.bat" --licenses
)

:: Configure Flutter
flutter config --android-sdk "%ANDROID_SDK%"
flutter doctor --android-licenses

echo ✅ Android SDK настроен
pause
goto :end

:reinstall_deps
echo.
echo [FIX] Полная переустановка зависимостей...
echo ----------------------------------------
rd /s /q ".dart_tool" 2>nul
rd /s /q "build" 2>nul
del pubspec.lock 2>nul
del .packages 2>nul
flutter clean
flutter pub cache clean --force
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
echo ✅ Зависимости переустановлены
pause
goto :end

:fix_generated
echo.
echo [FIX] Генерация недостающих файлов...
echo ----------------------------------------
flutter pub get
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
echo ✅ Файлы сгенерированы
pause
goto :end

:fix_emulator
echo.
echo [FIX] Исправление проблем с эмулятором...
echo ----------------------------------------

:: Check Intel HAXM
if exist "%ProgramFiles%\Intel\HAXM\checktool.exe" (
    "%ProgramFiles%\Intel\HAXM\checktool.exe" -v
    echo.
    echo Если HAXM не установлен, скачайте с:
    echo https://github.com/intel/haxm/releases
) else (
    echo ⚠️ Intel HAXM не найден
    echo Для ускорения эмулятора установите HAXM
)

echo.
echo Проверка Hyper-V (должен быть выключен для эмулятора)...
powershell -Command "Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V"

echo.
echo Если эмулятор медленный:
echo 1. Отключите Hyper-V
echo 2. Установите Intel HAXM
echo 3. Используйте x86_64 образы вместо ARM
echo.
pause
goto :end

:fix_all
echo.
echo [FIX ALL] Запуск всех исправлений...
echo ----------------------------------------
call :fix_flutter
call :fix_android  
call :fix_dependencies
call :fix_generated
call :fix_build
echo.
echo ✅ Все исправления применены!
echo Перезапустите IDE и попробуйте снова
pause
goto :end

:end
exit
