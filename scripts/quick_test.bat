@echo off
chcp 65001 >nul
title Flutter Quick Test
cls

echo ========================================
echo     FLUTTER QUICK TEST
echo ========================================
echo.

echo [1] Flutter Version:
echo ----------------------------------------
C:\src\flutter\bin\flutter --version
echo.

echo [2] Flutter Doctor:
echo ----------------------------------------
C:\src\flutter\bin\flutter doctor -v
echo.

echo [3] Available Devices:
echo ----------------------------------------
C:\src\flutter\bin\flutter devices
echo.

echo [4] Project Dependencies Status:
echo ----------------------------------------
cd /d C:\Users\user\auto_app
C:\src\flutter\bin\flutter pub deps
echo.

echo [5] Android SDK Check:
echo ----------------------------------------
if exist "%LOCALAPPDATA%\Android\Sdk" (
    echo ✅ Android SDK found at: %LOCALAPPDATA%\Android\Sdk
    dir "%LOCALAPPDATA%\Android\Sdk" /b
) else (
    echo ❌ Android SDK not found!
    echo Please install Android Studio from:
    echo https://developer.android.com/studio
)
echo.

echo ========================================
echo     TEST COMPLETE
echo ========================================
echo.
echo Please run this batch file and send me the output!
echo You can copy all text from this window.
echo.
pause
