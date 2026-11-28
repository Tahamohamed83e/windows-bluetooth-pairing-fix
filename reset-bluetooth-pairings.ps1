$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "This must be run as Administrator."
    Read-Host "Press Enter to close"
    exit 1
}

$backupDir = Join-Path $PSScriptRoot 'backups'
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'

$targets = @(
    @{ Name = 'Keys'; Reg = 'HKLM\SYSTEM\CurrentControlSet\Services\BTHPORT\Parameters\Keys'; Ps = 'HKLM:\SYSTEM\CurrentControlSet\Services\BTHPORT\Parameters\Keys' },
    @{ Name = 'Devices'; Reg = 'HKLM\SYSTEM\CurrentControlSet\Services\BTHPORT\Parameters\Devices'; Ps = 'HKLM:\SYSTEM\CurrentControlSet\Services\BTHPORT\Parameters\Devices' }
)

$found = @($targets | Where-Object { Test-Path $_.Ps })
if (-not $found) {
    Write-Host "No pairing keys found. Nothing to do."
    Read-Host "Press Enter to close"
    exit 0
}

Write-Host "Stopping Bluetooth services..."
foreach ($service in @('bthserv', 'BTAGService')) {
    Write-Host ("  net stop {0}" -f $service)
    & net.exe stop $service 2>&1 | ForEach-Object { Write-Host "    $_" }
}

$failed = $false

# Registry permissions must NOT be handled with takeown/icacls (those are file/folder tools).
# Export first, delete second, and always show errors instead of hiding them with >nul 2>&1.
foreach ($target in $found) {
    $backupFile = Join-Path $backupDir ("pairings-{0}-{1}.reg" -f $target.Name, $stamp)
    Write-Host ""
    Write-Host ("Exporting {0}" -f $target.Reg)
    Write-Host ("  -> {0}" -f $backupFile)
    & reg.exe export $target.Reg $backupFile /y 2>&1 | ForEach-Object { Write-Host "  $_" }
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $backupFile)) {
        Write-Host "  ERROR: export failed. NOTHING was deleted for this key." -ForegroundColor Red
        $failed = $true
        continue
    }
    Write-Host ("  Backup OK ({0} bytes)" -f (Get-Item $backupFile).Length)

    Write-Host ("Deleting {0}" -f $target.Reg)
    & reg.exe delete $target.Reg /f 2>&1 | ForEach-Object { Write-Host "  $_" }
    if ($LASTEXITCODE -ne 0) {
        Write-Host ("  ERROR: delete failed. Import this backup manually: {0}" -f $backupFile) -ForegroundColor Red
        $failed = $true
    } else {
        Write-Host "  Deleted."
    }
}

Write-Host ""
Write-Host "Starting Bluetooth services..."
foreach ($service in @('bthserv', 'BTAGService')) {
    & net.exe start $service 2>&1 | ForEach-Object { Write-Host "  $_" }
}

if ($failed) {
    Write-Host ""
    Write-Host "FINISHED WITH ERRORS - read the messages above." -ForegroundColor Red
    Write-Host ("Backups are in: {0}" -f $backupDir)
} else {
    Write-Host ""
    Write-Host "Done. RESTART the PC, then pair every device again." -ForegroundColor Green
    Write-Host "To undo: run restore-bluetooth-pairings.cmd"
}
Read-Host "Press Enter to close"
if ($failed) { exit 1 }
