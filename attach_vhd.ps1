# 附加 VHD 虚拟磁盘并联机
# 此脚本需要以管理员权限运行

# 检查是否以管理员权限运行
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")

if (-not $isAdmin) {
    Write-Host "错误：此脚本需要以管理员权限运行" -ForegroundColor Red
    Write-Host "请右键点击脚本，选择'以管理员身份运行'" -ForegroundColor Yellow
    Start-Sleep -Seconds 3
    exit 1
}

# VHD 文件路径
$vhdPath = "E:\资料.vhd"

# 检查 VHD 文件是否存在
if (-not (Test-Path $vhdPath)) {
    Write-Host "错误：找不到 VHD 文件 '$vhdPath'" -ForegroundColor Red
    Start-Sleep -Seconds 3
    exit 1
}

Write-Host "正在附加 VHD 文件：$vhdPath" -ForegroundColor Cyan

try {
    # 附加 VHD 磁盘
    Mount-Vhd -Path $vhdPath
    
    Write-Host "VHD 已成功附加" -ForegroundColor Green
    
    # 获取刚附加的磁盘（通常是最后一个磁盘）
    $disk = Get-Disk | Where-Object { $_.IsOffline -eq $true -or $_.OperationalStatus -ne 'Online' } | Select-Object -Last 1
    
    if ($disk -ne $null) {
        Write-Host "发现离线磁盘：磁盘 $($disk.Number)" -ForegroundColor Cyan
        
        # 将磁盘联机
        Set-Disk -Number $disk.Number -IsOffline $false
        
        Write-Host "磁盘 $($disk.Number) 已联机" -ForegroundColor Green
    } else {
        Write-Host "所有磁盘都已在线，无需额外操作" -ForegroundColor Yellow
    }
    
    Write-Host "`n操作完成！" -ForegroundColor Green
    Write-Host "VHD 已成功附加并联机" -ForegroundColor Green
    
} catch {
    Write-Host "发生错误：$($_.Exception.Message)" -ForegroundColor Red
    Start-Sleep -Seconds 3
    exit 1
}

# 等待 2 秒后关闭
Start-Sleep -Seconds 2
Write-Host "脚本将在 2 秒后关闭..." -ForegroundColor Gray
Start-Sleep -Seconds 2
