@echo off
echo ========================================
echo Fixing and building Flutter project
echo ========================================

echo.
echo Step 1: Cleaning project...
flutter clean

echo.
echo Step 2: Getting dependencies...
flutter pub get

echo.
echo Step 3: Generating code with build_runner...
flutter pub run build_runner build --delete-conflicting-outputs

echo.
echo Step 4: Generating localizations...
flutter gen-l10n

echo.
echo Step 5: Analyzing code...
flutter analyze

echo.
echo ========================================
echo Build process completed!
echo ========================================
echo.
echo You can now run the project with:
echo   flutter run -d windows
echo   or
echo   flutter run -d [your-android-device-id]
echo.
pause
