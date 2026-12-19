@echo off
setlocal
title CMDBoost All-in-One Windows Optimizer (Discord Safe)

:: Auto-elevate to Administrator on any Windows 10/11 PC
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting Administrator privileges...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -ArgumentList '%*' -Verb RunAs"
    exit /b
)

set "CMDBOOST_BAT=%~f0"
set "CMDBOOST_ARGS=%*"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$raw = Get-Content -Raw -LiteralPath $env:CMDBOOST_BAT; $code = [regex]::Match($raw, '(?ms)^#__PS_START__\r?\n(.*)').Groups[1].Value; & ([scriptblock]::Create($code))"

echo.
pause
exit /b

#__PS_START__
$ErrorActionPreference = 'SilentlyContinue'
$rawArgs = ($env:CMDBOOST_ARGS + '').Trim()
$isDryRun = $rawArgs -match '(?i)(^|\s)(-DryRun|/dryrun)(\s|$)'

function Show-Header {
    Clear-Host
    Write-Host "==========================================================" -ForegroundColor Cyan
    Write-Host "   >_ CMDBOOST ALL-IN-ONE PC OPTIMIZER (DISCORD SAFE)" -ForegroundColor Green
    Write-Host "==========================================================" -ForegroundColor Cyan
}

function Invoke-ProcessAndServiceTrim([bool]$KeepBrowsers, [bool]$DryRun) {
    $keepProcesses = @(
        'Discord*', 'powershell', 'pwsh', 'cmd', 'conhost', 'WindowsTerminal',
        'explorer', 'dwm', 'svchost', 'csrss', 'wininit', 'services', 'lsass',
        'smss', 'winlogon', 'fontdrvhost', 'sihost', 'ctfmon', 'audiodg',
        'System', 'Idle', 'Memory Compression', 'Registry', 'Secure System'
    )
    $bloatProcesses = @(
        'OneDrive', 'Teams', 'ms-teams', 'Widgets', 'WidgetService',
        'PhoneExperienceHost', 'YourPhone', 'GameBar*', 'Xbox*', 'Cortana',
        'SearchApp', 'SearchHost', 'Spotify', 'Steam*', 'EpicGamesLauncher',
        'Battle.net', 'RiotClient*', 'EA*', 'Origin*', 'Skype*',
        'Adobe*', 'CCXProcess', 'CCLibrary'
    )
    if (-not $KeepBrowsers) {
        $bloatProcesses += @('chrome', 'msedge', 'opera', 'brave', 'firefox')
    }

    $optionalServices = @(
        'DiagTrack', 'dmwappushservice', 'SysMain', 'WSearch', 'MapsBroker',
        'Fax', 'RetailDemo', 'XblAuthManager', 'XblGameSave', 'XboxNetApiSvc', 'WMPNetworkSvc'
    )

    Write-Host "`n[1/4] Trimming background bloat processes (Discord protected)..." -ForegroundColor Yellow
    $pCount = 0
    $targets = Get-Process | Where-Object {
        $n = $_.ProcessName
        ($bloatProcesses | Where-Object { $n -like $_ }) -and
        -not ($keepProcesses | Where-Object { $n -like $_ }) -and
        ($_.Id -ne $PID)
    }
    foreach ($p in $targets) {
        if ($DryRun) {
            Write-Host "  [DRY-RUN] Would stop process: $($p.ProcessName) (PID $($p.Id))" -ForegroundColor Gray
            $pCount++
        } else {
            try {
                Stop-Process -Id $p.Id -Force -ErrorAction Stop
                Write-Host "  [OK] Stopped: $($p.ProcessName)" -ForegroundColor Green
                $pCount++
            } catch {}
        }
    }

    Write-Host "`n[2/4] Stopping optional background services (restored on reboot)..." -ForegroundColor Yellow
    $sCount = 0
    foreach ($svcName in $optionalServices) {
        $svc = Get-Service -Name $svcName
        if ($svc -and $svc.Status -eq 'Running') {
            if ($DryRun) {
                Write-Host "  [DRY-RUN] Would stop service: $($svc.Name) ($($svc.DisplayName))" -ForegroundColor Gray
                $sCount++
            } else {
                try {
                    Stop-Service -Name $svc.Name -Force -ErrorAction Stop
                    Write-Host "  [OK] Stopped service: $($svc.Name)" -ForegroundColor Green
                    $sCount++
                } catch {}
            }
        }
    }
    Write-Host "  Summary: $pCount processes, $sCount services handled." -ForegroundColor Cyan
}

function Invoke-JunkClean([bool]$DryRun) {
    Write-Host "`n[3/4] Cleaning temporary files & shader caches..." -ForegroundColor Yellow
    $paths = @(
        $env:TEMP,
        "$env:WINDIR\Temp",
        "$env:LOCALAPPDATA\D3DSCache",
        "$env:WINDIR\SoftwareDistribution\Download"
    )
    $freedBytes = [int64]0
    foreach ($dir in $paths) {
        if (-not (Test-Path -LiteralPath $dir)) { continue }
        $items = Get-ChildItem -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
        $bytes = ($items | Where-Object { -not $_.PSIsContainer } | Measure-Object -Property Length -Sum).Sum
        if (-not $bytes) { $bytes = 0 }
        if ($DryRun) {
            $mb = [math]::Round($bytes / 1MB, 2)
            Write-Host "  [DRY-RUN] Would clean $dir (~$mb MB)" -ForegroundColor Gray
            $freedBytes += $bytes
        } else {
            Remove-Item -Path (Join-Path $dir '*') -Recurse -Force -ErrorAction SilentlyContinue
            $freedBytes += $bytes
            Write-Host "  [OK] Cleaned: $dir" -ForegroundColor Green
        }
    }
    $totalMb = [math]::Round($freedBytes / 1MB, 2)
    Write-Host "  Temp & cache scan/cleanup: ~$totalMb MB" -ForegroundColor Cyan
}

function Invoke-NetworkAndPowerBoost([bool]$DryRun) {
    Write-Host "`n[4/4] Applying Network DNS + Ultimate Performance Power Plan..." -ForegroundColor Yellow
    if ($DryRun) {
        Write-Host "  [DRY-RUN] Would run: ipconfig /flushdns & netsh int tcp set global autotuninglevel=normal" -ForegroundColor Gray
        Write-Host "  [DRY-RUN] Would unlock/enable Ultimate Performance (or High Performance) power plan" -ForegroundColor Gray
        return
    }
    ipconfig /flushdns | Out-Null
    netsh int tcp set global autotuninglevel=normal | Out-Null
    Write-Host "  [OK] DNS cache flushed & TCP auto-tuning set to normal." -ForegroundColor Green

    $dupOut = powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 2>&1 | Out-String
    if ($dupOut -match '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})') {
        powercfg /setactive $matches[1] | Out-Null
        Write-Host "  [OK] Activated Ultimate Performance Power Plan ($($matches[1]))." -ForegroundColor Green
    } else {
        powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c | Out-Null
        Write-Host "  [OK] Applied High Performance Power Plan." -ForegroundColor Green
    }
}

function Invoke-DeepRepair {
    Write-Host "`n[DEEP REPAIR] Creating System Restore Point + Repairing Network & OS..." -ForegroundColor Yellow
    Enable-ComputerRestore -Drive "$env:SystemDrive\" | Out-Null
    Checkpoint-Computer -Description "CMDBoost_PreRepair" -RestorePointType "MODIFY_SETTINGS" | Out-Null
    netsh winsock reset | Out-Null
    netsh int ip reset | Out-Null
    Write-Host "  [OK] Winsock & IP stack reset (reboot recommended after repair)." -ForegroundColor Green
    Write-Host "  Running SFC & DISM health repair (this can take a few minutes)..." -ForegroundColor Cyan
    sfc /scannow
    DISM /Online /Cleanup-Image /RestoreHealth
}

if ($isDryRun) {
    Show-Header
    Invoke-ProcessAndServiceTrim -KeepBrowsers $false -DryRun $true
    Invoke-JunkClean -DryRun $true
    Invoke-NetworkAndPowerBoost -DryRun $true
    Write-Host "`nDry-Run complete. No changes were made." -ForegroundColor Cyan
    return
}

Show-Header
Write-Host "  [1] ALL-IN-ONE BOOST (Trim Bloat + Clean Junk + DNS + Power Plan)"
Write-Host "  [2] ALL-IN-ONE BOOST (Keep Browsers Open)"
Write-Host "  [3] GAMING / DISCORD TRIM ONLY (Processes + Services + DNS)"
Write-Host "  [4] DEEP REPAIR (Restore Point + Winsock/IP Reset + SFC + DISM)"
Write-Host "  [5] DRY-RUN PREVIEW (Safe scan, makes zero changes)"
Write-Host "  [0] EXIT"
$choice = Read-Host "`nSelect option [1-5, default 1]"
if ([string]::IsNullOrWhiteSpace($choice)) { $choice = '1' }

switch ($choice.Trim()) {
    '1' {
        Invoke-ProcessAndServiceTrim -KeepBrowsers $false -DryRun $false
        Invoke-JunkClean -DryRun $false
        Invoke-NetworkAndPowerBoost -DryRun $false
    }
    '2' {
        Invoke-ProcessAndServiceTrim -KeepBrowsers $true -DryRun $false
        Invoke-JunkClean -DryRun $false
        Invoke-NetworkAndPowerBoost -DryRun $false
    }
    '3' {
        Invoke-ProcessAndServiceTrim -KeepBrowsers $true -DryRun $false
        ipconfig /flushdns | Out-Null
        Write-Host "`n  [OK] Flushed DNS cache." -ForegroundColor Green
    }
    '4' {
        Invoke-DeepRepair
    }
    '5' {
        Invoke-ProcessAndServiceTrim -KeepBrowsers $false -DryRun $true
        Invoke-JunkClean -DryRun $true
        Invoke-NetworkAndPowerBoost -DryRun $true
    }
    '0' { return }
    default {
        Write-Host "Invalid choice." -ForegroundColor Red
    }
}

Write-Host "`nAll done! Discord & core Windows were kept protected." -ForegroundColor Green
