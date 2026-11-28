$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "This must be run as Administrator."
    Read-Host "Press Enter to close"
    exit 1
}

foreach ($name in @('bthserv', 'BTAGService')) {
    $key = "HKLM:\SYSTEM\CurrentControlSet\Services\$name"
    Set-ItemProperty -Path $key -Name 'ObjectName' -Value 'NT AUTHORITY\LocalService' -Type String
    Write-Host ("{0} ObjectName = {1}" -f $name, (Get-ItemProperty $key).ObjectName)
    Stop-Service -Name $name -Force -ErrorAction SilentlyContinue
    Start-Service -Name $name -ErrorAction SilentlyContinue
}

Write-Host ""
Write-Host "Verification (registry):"
foreach ($name in @('bthserv', 'BTAGService')) {
    $key = "HKLM:\SYSTEM\CurrentControlSet\Services\$name"
    Write-Host ("{0} -> {1} ({2})" -f $name, (Get-ItemProperty $key).ObjectName, (Get-Service $name).Status)
}
Write-Host ""
Write-Host "Now RESTART the laptop fully, then pair the AirPods again."
Read-Host "Press Enter to close"
