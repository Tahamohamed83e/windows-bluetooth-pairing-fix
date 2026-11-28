$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "This must be run as Administrator."
    Read-Host "Press Enter to close"
    exit 1
}

$backupDir = Join-Path $PSScriptRoot 'backups'
$latest = Get-ChildItem -Path $backupDir -Filter 'ObjectName-backup-*.txt' -ErrorAction SilentlyContinue |
          Sort-Object LastWriteTime -Descending | Select-Object -First 1

if (-not $latest) {
    Write-Host "No backup file found in $backupDir"
    Read-Host "Press Enter to close"
    exit 1
}

Write-Host ("Restoring from: {0}" -f $latest.FullName)
foreach ($line in (Get-Content $latest.FullName)) {
    if ($line -match '^([^=]+)=(.*)$') {
        $name = $matches[1]
        $value = $matches[2]
        $key = "HKLM:\SYSTEM\CurrentControlSet\Services\$name"
        if (Test-Path $key) {
            if ($value -eq '(missing)') {
                Remove-ItemProperty -Path $key -Name 'ObjectName' -ErrorAction SilentlyContinue
                Write-Host ("Restored {0} -> (property removed)" -f $name)
            } else {
                Set-ItemProperty -Path $key -Name 'ObjectName' -Value $value -Type String
                Write-Host ("Restored {0} -> {1}" -f $name, $value)
            }
            Stop-Service -Name $name -Force -ErrorAction SilentlyContinue
            Start-Service -Name $name -ErrorAction SilentlyContinue
        }
    }
}

Write-Host ""
Write-Host "Verification:"
foreach ($name in @('bthserv', 'BTAGService')) {
    Get-CimInstance Win32_Service -Filter "Name='$name'" |
        Select-Object Name, StartName, State | Format-Table -AutoSize | Out-Host
}
Read-Host "Press Enter to close"
