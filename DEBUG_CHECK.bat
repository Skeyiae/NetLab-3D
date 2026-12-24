@echo off
echo ========================================
echo NetLab3D - Debug Check
echo ========================================
echo.
echo Checking file structure...
echo.
echo === Shared Modules ===
dir /b "src\simulation-topologi\shared"
echo.
echo === Client Scripts ===
dir /b "src\simulation-topologi\client" | findstr /i "luau"
echo.
echo === Server Scripts ===
dir /b "src\simulation-topologi\server" | findstr /i "luau"
echo.
echo ========================================
echo If files are missing above, there's a problem!
echo ========================================
pause
