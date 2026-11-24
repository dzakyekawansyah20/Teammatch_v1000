@echo off
title TeamMatch - Jalankan Mobile (HP USB / Google Chrome)
echo ========================================================
echo   MENJALANKAN APLIKASI MOBILE (HP USB / CHROME)
echo ========================================================
echo.
echo Pilih target untuk menjalankan aplikasi:
echo   [1] HP Android via USB (Infinix)
echo   [2] Google Chrome (Web Browser)
echo.
set /p pilihan="Pilihan Anda (1/2) [Default: 1 - HP USB]: "
if "%pilihan%"=="2" goto RUN_CHROME

:RUN_USB
set "JAVA_HOME=C:\Program Files\Java\jdk-23"
set "PATH=%JAVA_HOME%\bin;%PATH%"

echo.
echo Memeriksa perangkat Android terhubung via USB...
cd /d "%~dp0team_match_mobile"
flutter devices
echo.
echo Menjalankan aplikasi ke HP Infinix...
echo (Pastikan layar HP menyala dan konfirmasi "Izinkan/Install" jika muncul di layar)
echo.
flutter run -d infinix
pause
goto EXIT

:RUN_CHROME
echo.
echo Menjalankan Flutter Mobile di Google Chrome...
echo Tekan 'r' di terminal untuk Hot Reload, 'R' untuk Hot Restart.
echo.
cd /d "%~dp0team_match_mobile"
flutter run -d chrome
pause
goto EXIT

:EXIT
