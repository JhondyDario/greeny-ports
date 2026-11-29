@echo off
rem Greeny - crea un port para Switch con logros. Doble clic.
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0crear_port.ps1"
echo.
pause
