@echo off
title TeamMatch - Jalankan Mobile di Google Chrome
echo ========================================================
echo   MENJALANKAN APLIKASI MOBILE FLUTTER DI GOOGLE CHROME
echo ========================================================
echo.
cd /d "%~dp0team_match_mobile"
echo Memulai Flutter Web di Google Chrome...
echo Tekan 'r' di terminal ini untuk Hot Reload, 'R' untuk Hot Restart.
echo.
flutter run -d chrome
pause
