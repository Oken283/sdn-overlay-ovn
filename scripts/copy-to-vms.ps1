# Run from Windows: powershell -ExecutionPolicy Bypass -File .\scripts\copy-to-vms.ps1
# Copies the scripts folder to each already reachable Ubuntu VM.
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
Push-Location $repo
try {
    foreach ($ip in @('192.168.56.10','192.168.56.11','192.168.56.12')) {
        Write-Host "Copying scripts to $ip"
        ssh "ubuntu@$ip" 'mkdir -p ~/sdn-ovn-lab'
        if ($LASTEXITCODE -ne 0) { throw "SSH failed: $ip" }
        scp -r .\scripts "ubuntu@${ip}:~/sdn-ovn-lab/"
        if ($LASTEXITCODE -ne 0) { throw "SCP failed: $ip" }
    }
} finally {
    Pop-Location
}
