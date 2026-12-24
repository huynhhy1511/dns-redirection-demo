<#
.SYNOPSIS
    Kiem tra Python, khoi dong Python HTTP Server cuc bo va kiem tra trang thai hoat dong.
.DESCRIPTION
    Script nay phuc vu bai thuc hanh giao duc ve DNS Resolution Redirection.
    Khong yeu cau quyen Administrator va khong thao tac voi file hosts hay cau hinh mang Windows.
#>

param(
    [int]$Port = 0
)

$ErrorActionPreference = "Stop"

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  DNS HIJACKING SIMULATION - Khoi dong Demo Cuc Bo" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

# 1. Kiem tra Python
$pythonExe = $null
$pythonArgsPrefix = @()

if (Get-Command python -ErrorAction SilentlyContinue) {
    $pythonExe = "python"
} elseif (Get-Command py -ErrorAction SilentlyContinue) {
    $pythonExe = "py"
    $pythonArgsPrefix = @("-3")
} else {
    Write-Host "[ERROR] Khong tim thay Python tren he thong." -ForegroundColor Red
    Write-Host "Vui long cai dat Python 3 tai: https://www.python.org/downloads/" -ForegroundColor Yellow
    Write-Host "Luu y: Tich chon 'Add Python to PATH' khi cai dat." -ForegroundColor Yellow
    exit 1
}

$pyVersion = & $pythonExe @($pythonArgsPrefix + @("--version")) 2>&1
Write-Host "[OK] Da phat hien: $pyVersion" -ForegroundColor Green

# 2. Xac dinh duong dan server script
$projectRoot = Split-Path -Parent $PSScriptRoot
$serverScript = Join-Path $projectRoot "server\run_server.py"

if (-not (Test-Path $serverScript)) {
    Write-Host "[ERROR] Khong tim thay file: $serverScript" -ForegroundColor Red
    exit 1
}

# 3. Khoi dong Python HTTP Server
$serverArgs = @()
$serverArgs += $pythonArgsPrefix
$serverArgs += $serverScript
if ($Port -gt 0) {
    $serverArgs += @("--port", "$Port")
}

Write-Host "[INFO] Dang khoi dong Python HTTP Server (uu tien port 80, du phong 8000)..." -ForegroundColor Cyan

$process = Start-Process -FilePath $pythonExe `
    -ArgumentList $serverArgs `
    -WorkingDirectory $projectRoot `
    -NoNewWindow `
    -PassThru

try {
    # Cho server khoi dong
    Start-Sleep -Seconds 2

    if ($process.HasExited) {
        Write-Host "[ERROR] May chu da thoat som voi ma loi: $($process.ExitCode)" -ForegroundColor Red
        exit 1
    }

    # 4. Kiem tra trang thai hoat dong qua HTTP
    $portsToCheck = if ($Port -gt 0) { @($Port) } else { @(80, 8000) }
    $activeUrl = $null

    foreach ($p in $portsToCheck) {
        $url = if ($p -eq 80) { "http://127.0.0.1" } else { "http://127.0.0.1:$p" }
        try {
            $resp = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 3
            if ($resp.StatusCode -eq 200 -and $resp.Content -match "DNS HIJACKING SIMULATION") {
                $activeUrl = $url
                break
            }
        } catch {
            # Thu port tiep theo
        }
    }

    if ($activeUrl) {
        Write-Host ""
        Write-Host "[OK] Kiem tra ket noi thanh cong (HTTP 200 OK)!" -ForegroundColor Green
        Write-Host "     Truy cap trinh duyet tai : $activeUrl" -ForegroundColor White
        Write-Host "     PID tien trinh Python    : $($process.Id)" -ForegroundColor Gray
        Write-Host ""
        Write-Host "Nhan Ctrl + C de dung may chu cuc bo." -ForegroundColor Yellow
    } else {
        Write-Host "[WARN] Khong the xac minh phan hoi HTTP tren port 80/8000." -ForegroundColor Yellow
        Write-Host "       Hay kiem tra lai cua so console hoac chay .\scripts\check-status.ps1" -ForegroundColor Yellow
    }

    # Giu script hoat dong cho den khi nguoi dung nhan Ctrl + C
    Wait-Process -Id $process.Id
} finally {
    if ($process -and -not $process.HasExited) {
        Write-Host "`n[INFO] Dang dung may chu Python (PID: $($process.Id))..." -ForegroundColor Cyan
        Stop-Process -Id $process.Id -Force -ErrorAction SilentlyContinue
        Write-Host "[OK] Da dung may chu an toan." -ForegroundColor Green
    }
}
