@echo off
title TeamMatch - Jalankan Mobile di HP USB (Infinix)
echo ========================================================
echo   MENJALANKAN APLIKASI MOBILE KE HP USB (INFINIX)
echo ========================================================
echo.

set "JAVA_HOME=C:\Program Files\Java\jdk-23"
set "PATH=%JAVA_HOME%\bin;%PATH%"

echo Memeriksa perangkat Android terhubung via USB...
cd /d "%~dp0team_match_mobile"
flutter devices
echo.
echo Menjalankan aplikasi ke HP Infinix...
echo (Pastikan layar HP menyala dan konfirmasi "Izinkan/Install" jika muncul di layar)
echo.
flutter run -d infinix
pause
