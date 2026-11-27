@echo off
title CASE//ZERO - Forensic Science Learning System
color 0A

echo =======================================================================
echo          CASE//ZERO: FORENSIC SCIENCE LEARNING SYSTEM
echo =======================================================================
echo.
echo [1/3] Starting LocalDB SQL Server instance...
sqllocaldb start MSSQLLocalDB >nul 2>&1
if %ERRORLEVEL% equ 0 (
    echo       LocalDB instance (MSSQLLocalDB) is active.
) else (
    echo       Note: If LocalDB is not installed, you can run setup_database.sql
    echo             in SQL Server Management Studio (SSMS).
)
echo.

echo [2/3] Locating IIS Express web server...
set IISEXPRESS_EXE=""
if exist "C:\Program Files\IIS Express\iisexpress.exe" (
    set IISEXPRESS_EXE="C:\Program Files\IIS Express\iisexpress.exe"
) else if exist "C:\Program Files (x86)\IIS Express\iisexpress.exe" (
    set IISEXPRESS_EXE="C:\Program Files (x86)\IIS Express\iisexpress.exe"
)

if %IISEXPRESS_EXE%=="" (
    echo [ERROR] IIS Express was not found on your PC.
    echo.
    echo Easy Alternative:
    echo 1. Open 'ProjectLocard.sln' in Visual Studio.
    echo 2. Press F5 (or click green Play IIS Express button).
    echo.
    pause
    exit /b 1
)

echo       Found IIS Express: %IISEXPRESS_EXE%
echo.

echo [3/3] Launching web application on http://localhost:51829 ...
start "" "http://localhost:51829/Default.aspx"

echo.
echo =======================================================================
echo  Server is RUNNING!
echo  URL: http://localhost:51829/
echo.
echo  Demo Credentials:
echo    * Cadet: trainee1 / pass123 (or click 'Sign In as Cadet Detective' on Login page)
echo    * Admin: admin1   / admin123 (or click 'Sign In as Administrator' on Login page)
echo.
echo  Keep this window open while testing. Press CTRL+C to stop.
echo =======================================================================
echo.

%IISEXPRESS_EXE% /path:"%~dp0." /port:51829
