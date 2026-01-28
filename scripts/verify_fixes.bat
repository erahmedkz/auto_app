@echo off
echo ========================================
echo Verifying Flutter Project Fixes
echo ========================================

echo.
echo Checking Flutter installation...
flutter --version

echo.
echo ========================================
echo Checking for syntax errors...
echo ========================================
flutter analyze --no-fatal-infos --no-fatal-warnings

echo.
echo ========================================
echo Attempting to build for Windows...
echo ========================================
flutter build windows --debug

echo.
echo ========================================
if %ERRORLEVEL% EQU 0 (
    echo BUILD SUCCESSFUL! Project is ready.
    echo You can now run: flutter run -d windows
) else (
    echo BUILD FAILED. Please check the errors above.
)
echo ========================================
pause
