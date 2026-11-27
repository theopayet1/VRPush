@echo off
title VRPush - mode chaine
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0src\Chaine.ps1" %*
echo.
pause
