@echo off
title TeamMatch - Upgrade & Jalankan Sistem Terpadu
:MENU
cls
echo ========================================================
echo       TEAMMATCH - UPGRADE & JALANKAN SEMUA APLIKASI
echo ========================================================
echo.
echo Pilih opsi yang ingin Anda jalankan:
echo [1] Jalankan Portal Web (Web Mahasiswa 5173 + Web Admin 5174)
echo [2] Jalankan Mobile (Google Chrome / HP Android USB)
echo [3] Jalankan Backend Laravel (Port 8000)
echo [4] Bangun Berkas APK Baru (Release APK untuk HP)
echo [5] Jalankan SEMUANYA Sekaligus (Web + Backend + Mobile USB)
echo [0] Keluar
echo.
set /p pilihan="Masukkan pilihan Anda (1/2/3/4/5/0): "

if "%pilihan%"=="1" goto RUN_WEB
if "%pilihan%"=="2" goto RUN_MOBILE
if "%pilihan%"=="3" goto RUN_LARAVEL
if "%pilihan%"=="4" goto BUILD_APK
if "%pilihan%"=="5" goto RUN_ALL
if "%pilihan%"=="0" goto EXIT
goto MENU

:RUN_WEB
call "%~dp0jalankan_web_react.bat"
goto MENU

:RUN_MOBILE
call "%~dp0jalankan_mobile.bat"
goto MENU

:RUN_LARAVEL
call "%~dp0jalankan_web_laravel.bat"
goto MENU

:BUILD_APK
echo.
echo Sedang membangun APK Android release...
cd /d "%~dp0team_match_mobile"
call flutter build apk --release
echo.
echo Berkas APK tersimpan di:
echo team_match_mobile\build\app\outputs\flutter-apk\app-release.apk
pause
goto MENU

:RUN_ALL
echo.
echo Menjalankan Web, Backend, dan Mobile bersamaan...
start "TeamMatch - Web React" cmd /c "%~dp0jalankan_web_react.bat"
start "TeamMatch - Laravel" cmd /c "%~dp0jalankan_web_laravel.bat"
start "TeamMatch - Mobile USB" cmd /c "%~dp0jalankan_mobile_usb.bat"
pause
goto MENU

:EXIT
exit
