$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Run as Administrator."
    Read-Host "Press Enter to close"
    exit 1
}

$adapters = Get-PnpDevice -Class Bluetooth -ErrorAction SilentlyContinue |
            Where-Object { $_.Problem -eq 'CM_PROB_DISABLED' }

if (-not $adapters) {
    Write-Host "No disabled Bluetooth adapter found. Nothing to do."
} else {
    foreach ($a in $adapters) {
        Write-Host ("Enabling: {0}" -f $a.FriendlyName)
        & pnputil /enable-device "$($a.InstanceId)" 2>&1 | ForEach-Object { Write-Host $_ }
    }
}

Write-Host ""
Get-PnpDevice -Class Bluetooth -ErrorAction SilentlyContinue |
    Select-Object Status, FriendlyName | Format-Table -AutoSize | Out-Host
Read-Host "Press Enter to close"
