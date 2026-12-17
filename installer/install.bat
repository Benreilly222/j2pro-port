@echo off
rem Cheip OS for the Samsung Galaxy J2 Pro 2018 (SM-J250F, j2y18lte)
rem Run with the phone in lk2nd fastboot mode, from the unzipped folder.
cd /d "%~dp0"
echo.
echo  Cheip OS for Galaxy J2 Pro (SM-J250F)
echo  =====================================
echo  This ERASES the phone: Android or Linux and all files on it.
echo  EFS, modem and IMEI partitions are NOT touched.
echo.
where fastboot >nul 2>nul
if errorlevel 1 (
  if exist "%~dp0fastboot.exe" (set FB="%~dp0fastboot.exe") else (
    echo fastboot not found. Copy this folder next to fastboot.exe ^(Android platform-tools^) or add it to PATH.
    pause & exit /b 1 )
) else (set FB=fastboot)
echo Phone on the cable:
%FB% devices
%FB% getvar product 2>&1 | findstr /i "product"
echo.
set /p OK=Type YES to install Cheip OS: 
if /i not "%OK%"=="YES" (echo Cancelled. & pause & exit /b 1)
%FB% -S 100M flash cache cache.img || goto fail
%FB% -S 100M flash userdata samsung-j2y18lte.img || goto fail
%FB% flash boot lk2nd.img || goto fail
%FB% reboot
echo.
echo Done. The first start takes about a minute.
pause
exit /b 0
:fail
echo.
echo Something failed. Nothing is broken that a second run cannot fix:
echo keep the phone in lk2nd fastboot and run install.bat again.
pause
exit /b 1
