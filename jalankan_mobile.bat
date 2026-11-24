@echo off
title TeamMatch - Jalankan Aplikasi Mobile (Flutter)
echo ========================================================
echo       TEAMMATCH - JALANKAN APLIKASI MOBILE FLUTTER
echo ========================================================
echo.
echo Pilih perangkat / platform tujuan:
echo.
echo   [1] Google Chrome (Web Browser - Cepat ^& Praktis)
echo   [2] HP Android via USB (Infinix / Perangkat Terhubung)
echo   [3] Periksa Daftar Perangkat (flutter devices)
echo   [0] Keluar
echo.
set /p pilihan="Pilihan Anda (1/2/3/0) [Tekan Enter untuk Chrome]: "
if "%pilihan%"=="" set pilihan=1

if "%pilihan%"=="1" goto RUN_CHROME
if "%pilihan%"=="2" goto RUN_USB
if "%pilihan%"=="3" goto CHECK_DEVICES
if "%pilihan%"=="0" goto EXIT
goto RUN_CHROME

:RUN_CHROME
echo.
echo ========================================================
echo   Menjalankan Flutter Mobile di Google Chrome...
echo ========================================================
cd /d "%~dp0team_match_mobile"
echo.
echo Tekan 'r' di terminal ini untuk Hot Reload, 'R' untuk Hot Restart.
echo.
flutter run -d chrome
pause
goto EXIT

:RUN_USB
echo.
echo ========================================================
echo   Menjalankan Flutter Mobile di HP USB (Infinix)...
echo ========================================================
set "JAVA_HOME=C:\Program Files\Java\jdk-23"
set "PATH=%JAVA_HOME%\bin;%PATH%"
cd /d "%~dp0team_match_mobile"
echo Memeriksa perangkat Android terhubung via USB...
flutter devices
echo.
echo Menjalankan aplikasi ke HP Infinix...
echo (Pastikan layar HP menyala dan konfirmasi "Izinkan/Install" jika muncul di layar)
echo.
flutter run -d infinix
pause
goto EXIT

:CHECK_DEVICES
echo.
echo Memeriksa daftar perangkat yang terhubung...
cd /d "%~dp0team_match_mobile"
flutter devices
echo.
pause
goto EXIT

:EXIT
