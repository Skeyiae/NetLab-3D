@echo off
echo ========================================
echo   NetLab 3D - Starting Rojo Server
echo ========================================
echo.
echo Checking Rojo version...

REM Check if local rojo.exe exists, if not use system rojo
if exist rojo.exe (
    echo [Using LOCAL rojo.exe]
    .\rojo.exe --version
) else (
    echo [Using SYSTEM rojo]
    rojo --version
    echo.
    echo WARNING: No local rojo.exe found!
    echo Run INSTALL_ROJO_LOCAL.bat to install Rojo 7.8.1 locally
    echo.
)

echo.
echo ========================================
echo Server akan start di port 34872
echo Jangan tutup window ini!
echo.
echo TROUBLESHOOTING:
echo - Kalau gagal connect, update Rojo plugin di Studio
echo - Plugins tab ^> Manage Plugins ^> Rojo ^> Update
echo - Atau download dari: rojo.space/docs/installation
echo.
echo Tekan Ctrl+C untuk stop server
echo ========================================
echo.

REM Use local rojo.exe if exists, otherwise use system rojo
if exist rojo.exe (
    .\rojo.exe serve
) else (
    rojo serve
)

pause
