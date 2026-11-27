$ErrorActionPreference = "Stop"

Write-Host "1) Check the public Nginx reverse-proxy endpoint"
$response = Invoke-RestMethod -Uri "http://127.0.0.1:8080/health" -TimeoutSec 15
if ($response.status -ne "ok" -or $response.service -ne "flask") {
    throw "Health endpoint did not return expected JSON: $($response | ConvertTo-Json -Compress)"
}
Write-Host "PASS: HTTP request through Nginx reached Flask"

Write-Host "2) Check private container-to-container communication by DNS name"
$result = docker exec web wget -qO- http://app:5000/health
if ($LASTEXITCODE -ne 0) { throw "Nginx container could not fetch the Flask health endpoint" }
$json = $result | ConvertFrom-Json
if ($json.status -ne "ok") { throw "Backend did not return status ok" }
Write-Host "PASS: web -> app:5000 over custom Docker network"

Write-Host "3) Verify there is no host-published Flask port"
$ports = docker port app
if ($LASTEXITCODE -ne 0) { throw "Cannot inspect Flask port publishing" }
if ($ports) { throw "Flask unexpectedly published host port(s): $ports" }
Write-Host "PASS: Flask backend has no published host ports"

Write-Host "All verification checks passed."
