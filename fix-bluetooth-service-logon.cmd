@echo off
net session >nul 2>&1
if %errorlevel% neq 0 (
  echo This must be run as Administrator.
  echo Right-click the file and choose "Run as administrator".
  pause
  exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0fix-bt-service-logon.ps1"
pause
