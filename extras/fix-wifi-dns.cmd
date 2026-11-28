@echo off
net session >nul 2>&1
if %errorlevel% neq 0 (
  echo This script must be run as Administrator.
  echo Right-click the file and choose "Run as administrator".
  pause
  exit /b 1
)

echo Setting Wi-Fi IPv4 DNS servers...
netsh interface ipv4 set dnsservers name="Wi-Fi" static 192.168.1.1 primary
netsh interface ipv4 add dnsservers name="Wi-Fi" 8.8.8.8 index=2
netsh interface ipv4 add dnsservers name="Wi-Fi" 8.8.4.4 index=3

echo Removing IPv6 DNS servers...
netsh interface ipv6 delete dnsservers name="Wi-Fi" all

ipconfig /flushdns

echo.
echo Current IPv4 DNS:
netsh interface ipv4 show dnsservers name="Wi-Fi"
echo.
echo Current IPv6 DNS:
netsh interface ipv6 show dnsservers name="Wi-Fi"
echo.
echo Done. You can close this window.
pause
