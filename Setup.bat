@echo off
setlocal EnableExtensions
title EXPLOIT ARC - OpenCode persona kit

set "KIT_ROOT=%~dp0"
if "%KIT_ROOT:~-1%"=="\" set "KIT_ROOT=%KIT_ROOT:~0,-1%"

if not exist "%KIT_ROOT%\lib\install.ps1" (
    echo.
    echo  ERROR: Run this from the extracted kit folder ^(lib\ missing^).
    echo.
    pause
    exit /b 1
)

chcp 65001 >nul 2>&1
mode con: cols=100 lines=34 >nul 2>&1

powershell -NoProfile -ExecutionPolicy Bypass -File "%KIT_ROOT%\lib\menu.ps1" -KitRoot "%KIT_ROOT%"
endlocal
exit /b 0
