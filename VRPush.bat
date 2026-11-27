@echo off
rem Ouvre la fenetre VRPush (sans console).
start "" powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0src\VRPush.ps1"
