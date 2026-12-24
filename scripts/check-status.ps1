<#
.SYNOPSIS
    Kiem tra trang thai hoat dong cua may chu demo cuc bo tren port 80 hoac 8000.
.DESCRIPTION
    Gui yeu cau HTTP cuc bo toi 127.0.0.1 de xac minh website mo phong dang hoat dong.
    Khong yeu cau quyen Administrator va khong thay doi bat ky cau hinh he thong nao.
#>

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  Kiem tra trang thai DNS HIJACKING SIMULATION Server" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

$found = $false

foreach ($port in @(80, 8000)) {
    $url = if ($port -eq 80) { "http://127.0.0.1" } else { "http://127.0.0.1:$port" }
    try {
        $resp = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 3
        if ($resp.StatusCode -eq 200 -and $resp.Content -match "DNS HIJACKING SIMULATION") {
            Write-Host "[ACTIVE] May chu dang hoat dong tai: $url (HTTP $($resp.StatusCode))" -ForegroundColor Green
            $found = $true
        } else {
            Write-Host "[INFO]   Port $port dang phan hoi HTTP $($resp.StatusCode) nhung khong phai trang demo." -ForegroundColor Yellow
        }
    } catch {
        Write-Host "[DOWN]   Khong co phan hoi tai: $url" -ForegroundColor DarkGray
    }
}

if (-not $found) {
    Write-Host ""
    Write-Host "[KET QUA] May chu demo chua chay. Hay chay .\scripts\start-demo.ps1 de khoi dong." -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "[KET QUA] Website mo phong san sang phuc vu bai thuc hanh." -ForegroundColor Green
exit 0
