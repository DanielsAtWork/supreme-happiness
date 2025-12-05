$service = Get-Service -Name w32time -ErrorAction SilentlyContinue

# If service is disabled, set it to Automatic
if ($service.StartType -ne 'Automatic') {
    Write-Host "Service is not Automatic, changing startup type to Automatic..."
    Set-Service -Name $service.Name -StartupType Automatic
}

# If service is stopped, start it
if ($service.Status -ne 'Running') {
    Write-Host "Starting Windows Time service..."
    Start-Service -Name $service.Name
}

# Configure NTP server to time.cloudflare.com
Write-Host "Configuring NTP server to time.cloudflare.com..."
w32tm /config /manualpeerlist:"time.cloudflare.com" /syncfromflags:manual /update

# Restart Windows Time service to apply changes
Restart-Service -Name $service.Name

# Force time synchronization
Write-Host "Synchronizing time..."
w32tm /resync

Write-Host "Configuration complete."
