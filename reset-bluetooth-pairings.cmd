@echo off
net session >nul 2>&1
if %errorlevel% neq 0 (
  echo Run this file as Administrator.
  pause
  exit /b 1
)

echo ============================================================
echo WARNING: This removes ALL Bluetooth pairings from this PC.
echo You will need to pair every device again.
echo ============================================================
pause

echo Stopping Bluetooth service...
net stop bthserv >nul 2>&1

echo Clearing pairing keys and paired-device records...
takeown /f "HKLM\SYSTEM\CurrentControlSet\Services\BTHPORT\Parameters\Keys" /r /d y >nul 2>&1
icacls "HKLM\SYSTEM\CurrentControlSet\Services\BTHPORT\Parameters\Keys" /grant administrators:F /t >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\BTHPORT\Parameters\Keys" /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\BTHPORT\Parameters\Devices" /f >nul 2>&1

echo Starting Bluetooth service...
net start bthserv

echo.
echo Done. RESTART the PC, then pair your devices again.
echo Turn Bluetooth OFF on the phone while pairing.
pause
