# Starts the demo backend (Docker Engine inside WSL2) and waits for the seed.
#   powershell -ExecutionPolicy Bypass -File shared\deploy\start_backend.ps1   (or double-click start_backend.bat)
# Keep the window open while you use the backend: WSL stops soon after its last process ends,
# and the AAS loses its data (in memory only). Closing the window ends that process.
# No $ErrorActionPreference = "Stop": Windows PowerShell treats docker's progress output on stderr as an error.
if (-not (Get-Command wsl -ErrorAction SilentlyContinue)) { Write-Error "WSL not found. See the one-time setup in README.md."; exit 1 }

function Invoke-Wsl {
    wsl --cd $PSScriptRoot -e @args
    if ($LASTEXITCODE) { Write-Host "'$args' failed in WSL (exit code $LASTEXITCODE)." -ForegroundColor Red; exit 1 }
}

Write-Host "Starting WSL..."
wsl -e /usr/sbin/service docker status *> $null
if ($LASTEXITCODE) {
    Write-Host "Starting Docker in WSL..."
    wsl -u root -e /usr/sbin/service docker start  # root in WSL needs no sudo password
}
Write-Host "Starting the stack and seeding the demo data (Keycloak takes up to a minute)..."
# up -d returns only after the seed: the simulator depends on it with service_completed_successfully
wsl --cd $PSScriptRoot -e docker compose up -d
if ($LASTEXITCODE) {
    Invoke-Wsl docker compose logs seed
    Write-Host "Start failed, see the output above." -ForegroundColor Red; exit 1
}

Write-Host "`nBackend is running with the demo data. Keep this window open while you use it." -ForegroundColor Green
# The adapter with a default gateway is the LAN one, not the WSL/Docker virtual adapters
$lan = (Get-NetIPConfiguration | Where-Object IPv4DefaultGateway).IPv4Address.IPAddress | Select-Object -First 1
Write-Host "Server URL for the app: USB (adb reverse) http://127.0.0.1:8081, Wi-Fi http://${lan}:8081"
Write-Host "Close the window (or press Ctrl+C) when you are done; WSL then stops and the data is gone."
wsl -e sleep infinity  # keeps WSL alive for as long as this window is open
