@echo off
net session >nul 2>&1
if %errorlevel% neq 0 (
  echo Run this file as Administrator.
  pause
  exit /b 1
)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0rollback-bluetooth-service-logon.ps1"
pause
