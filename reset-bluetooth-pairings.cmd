@echo off
net session >nul 2>&1
if %errorlevel% neq 0 (
  echo Run this file as Administrator.
  pause
  exit /b 1
)

echo ============================================================
echo WARNING: This removes ALL Bluetooth pairings from this PC.
echo Not just the broken device: phones, headphones, speakers...
echo You will need to pair EVERY device again.
echo A .reg backup is saved first, so it can be restored later.
echo ============================================================
set /p CONFIRM=Type YES to continue:
if /I not "%CONFIRM%"=="YES" (
  echo Cancelled.
  pause
  exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0reset-bluetooth-pairings.ps1"
pause
