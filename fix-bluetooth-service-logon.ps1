$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "This must be run as Administrator."
    Read-Host "Press Enter to close"
    exit 1
}

$services = @('bthserv', 'BTAGService')

# 1. Backup current values before touching the registry
$backupDir = Join-Path $PSScriptRoot 'backups'
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupFile = Join-Path $backupDir "ObjectName-backup-$stamp.txt"

$backupLines = @()
foreach ($name in $services) {
    $key = "HKLM:\SYSTEM\CurrentControlSet\Services\$name"
    $old = (Get-ItemProperty -Path $key -Name 'ObjectName' -ErrorAction SilentlyContinue).ObjectName
    if (-not $old) { $old = '(missing)' }
    $backupLines += "$name=$old"
}
Set-Content -Path $backupFile -Value $backupLines -Encoding UTF8 -ErrorAction Stop
if (-not (Test-Path $backupFile)) {
    Write-Host "ERROR: backup could not be created. The fix was NOT applied." -ForegroundColor Red
    Read-Host "Press Enter to close"
    exit 1
}
Write-Host ("Backup saved: {0}" -f $backupFile)

# 2. Apply the fix
foreach ($name in $services) {
    $key = "HKLM:\SYSTEM\CurrentControlSet\Services\$name"
    Set-ItemProperty -Path $key -Name 'ObjectName' -Value 'NT AUTHORITY\LocalService' -Type String
    Stop-Service -Name $name -Force -ErrorAction SilentlyContinue
    Start-Service -Name $name -ErrorAction SilentlyContinue
}

# 3. Verify with a properly filtered query
Write-Host ""
Write-Host "Verification:"
foreach ($name in $services) {
    Get-CimInstance Win32_Service -Filter "Name='$name'" |
        Select-Object Name, StartName, State | Format-Table -AutoSize | Out-Host
}

Write-Host "To undo, run rollback-bluetooth-service-logon.cmd"
Write-Host "Now RESTART the laptop fully, then pair the device again."
Read-Host "Press Enter to close"
