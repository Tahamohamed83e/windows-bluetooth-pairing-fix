@echo off
net session >nul 2>&1
if %errorlevel% neq 0 (
  echo Run this file as Administrator.
  pause
  exit /b 1
)

echo Disabling IPv6 on the Wi-Fi interface only...
netsh interface ipv6 set interface name="Wi-Fi" disabled
ipconfig /flushdns

echo.
echo IPv6 interface status:
netsh interface ipv6 show interface name="Wi-Fi"
echo.
echo DNS servers now:
netsh interface ipv4 show dnsservers name="Wi-Fi"
echo.
echo To undo later, run:
echo   netsh interface ipv6 set interface name="Wi-Fi" enabled
pause
