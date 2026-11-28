$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "This must be run as Administrator."
    Read-Host "Press Enter to close"
    exit 1
}

$backupDir = Join-Path $PSScriptRoot 'backups'
$files = @(Get-ChildItem -Path $backupDir -Filter 'pairings-*.reg' -ErrorAction SilentlyContinue)
if (-not $files) {
    Write-Host ("No pairing backup found in {0}" -f $backupDir)
    Read-Host "Press Enter to close"
    exit 1
}

# Pick the newest backup set, then import both Keys and Devices from that same timestamp.
$latest = $files | Sort-Object LastWriteTime -Descending | Select-Object -First 1
$stamp = [regex]::Match($latest.BaseName, '(\d{8}-\d{6})$').Groups[1].Value

if ($stamp) {
    $toImport = @($files | Where-Object { $_.BaseName.EndsWith('-' + $stamp) } | Sort-Object Name)
} else {
    $toImport = @($latest)
}

Write-Host ("Restoring {0} backup file(s) from: {1}" -f $toImport.Count, $backupDir)
$failed = $false
foreach ($file in $toImport) {
    Write-Host ("  reg import {0}" -f $file.Name)
    & reg.exe import $file.FullName 2>&1 | ForEach-Object { Write-Host "    $_" }
    if ($LASTEXITCODE -ne 0) {
        Write-Host ("  ERROR: failed to import {0}" -f $file.Name) -ForegroundColor Red
        $failed = $true
    }
}

if ($failed) {
    Write-Host "RESTORE FINISHED WITH ERRORS - read the messages above." -ForegroundColor Red
} else {
    Write-Host "Pairing keys restored. RESTART the PC and check your devices." -ForegroundColor Green
}
Read-Host "Press Enter to close"
if ($failed) { exit 1 }
