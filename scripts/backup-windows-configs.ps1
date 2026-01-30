# backup-windows-configs.ps1
# Скрипт для бэкапа Windows конфигураций (PowerToys, реестр, WSL bridge)

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "=== Windows Configuration Backup Script ===" -ForegroundColor Cyan
Write-Host ""

# Определение путей
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$BackupRoot = Split-Path -Parent $ScriptDir

# Поиск последней папки с конфигами (timestamped или обычная)
$TimestampedBackups = Get-ChildItem -Path $BackupRoot -Directory -Filter "configs_*" -ErrorAction SilentlyContinue |
    Sort-Object Name -Descending

if ($TimestampedBackups) {
    $ConfigDir = $TimestampedBackups[0].FullName
    Write-Host "📁 Using timestamped backup: $($TimestampedBackups[0].Name)" -ForegroundColor Green
} else {
    $ConfigDir = Join-Path $BackupRoot "configs"
    Write-Host "📁 Using standard backup: configs/" -ForegroundColor Green
}

$WindowsConfigDir = Join-Path $ConfigDir "windows"

# Создание директории для Windows конфигов
if (-not (Test-Path $WindowsConfigDir)) {
    New-Item -ItemType Directory -Path $WindowsConfigDir -Force | Out-Null
}

Write-Host "Backup directory: $WindowsConfigDir" -ForegroundColor Gray
Write-Host ""

# Проверка прав администратора
$IsAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $IsAdmin) {
    Write-Host "⚠️  Warning: Running without Administrator privileges" -ForegroundColor Yellow
    Write-Host "   Some operations may fail (registry export)" -ForegroundColor Yellow
    Write-Host ""
}

# [1/4] Бэкап настроек PowerToys
Write-Host "[1/4] Backing up PowerToys configuration..." -ForegroundColor Cyan

# Поиск директории PowerToys settings
$PowerToysSettingsPaths = @(
    "$env:LOCALAPPDATA\Microsoft\PowerToys",
    "$env:APPDATA\Microsoft\PowerToys"
)

$PowerToysFound = $false

foreach ($SettingsPath in $PowerToysSettingsPaths) {
    if (Test-Path $SettingsPath) {
        Write-Host "  ✓ PowerToys settings found: $SettingsPath" -ForegroundColor Green

        # Копирование settings.json
        $SettingsFile = Join-Path $SettingsPath "settings.json"
        if (Test-Path $SettingsFile) {
            Copy-Item $SettingsFile -Destination (Join-Path $WindowsConfigDir "powertoys-settings.json") -Force
            Write-Host "    ✓ settings.json" -ForegroundColor Green
        }

        # Копирование настроек модулей
        $ModulesPath = Join-Path $SettingsPath "PowerToys Run\Settings"
        if (Test-Path $ModulesPath) {
            $ModulesBackup = Join-Path $WindowsConfigDir "powertoys-run-settings"
            if (-not (Test-Path $ModulesBackup)) {
                New-Item -ItemType Directory -Path $ModulesBackup -Force | Out-Null
            }
            Copy-Item -Path "$ModulesPath\*" -Destination $ModulesBackup -Recurse -Force -ErrorAction SilentlyContinue
            Write-Host "    ✓ PowerToys Run settings" -ForegroundColor Green
        }

        # Копирование Keyboard Manager настроек
        $KBMPath = Join-Path $SettingsPath "Keyboard Manager"
        if (Test-Path $KBMPath) {
            $KBMBackup = Join-Path $WindowsConfigDir "powertoys-keyboard-manager"
            if (-not (Test-Path $KBMBackup)) {
                New-Item -ItemType Directory -Path $KBMBackup -Force | Out-Null
            }
            Copy-Item -Path "$KBMPath\*" -Destination $KBMBackup -Recurse -Force -ErrorAction SilentlyContinue
            Write-Host "    ✓ Keyboard Manager settings" -ForegroundColor Green
        }

        # Копирование FancyZones настроек
        $FancyZonesPath = Join-Path $SettingsPath "FancyZones"
        if (Test-Path $FancyZonesPath) {
            $FancyZonesBackup = Join-Path $WindowsConfigDir "powertoys-fancyzones"
            if (-not (Test-Path $FancyZonesBackup)) {
                New-Item -ItemType Directory -Path $FancyZonesBackup -Force | Out-Null
            }
            Copy-Item -Path "$FancyZonesPath\*" -Destination $FancyZonesBackup -Recurse -Force -ErrorAction SilentlyContinue
            Write-Host "    ✓ FancyZones settings" -ForegroundColor Green
        }

        $PowerToysFound = $true
        break
    }
}

if (-not $PowerToysFound) {
    Write-Host "  ⓘ PowerToys not found, skipping" -ForegroundColor Gray
}

# [2/4] Экспорт настроек реестра (Caps Lock → Ctrl)
Write-Host ""
Write-Host "[2/4] Exporting registry settings..." -ForegroundColor Cyan

try {
    # Экспорт Scancode Map (Caps Lock → Ctrl)
    $RegPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layout"
    $RegFile = Join-Path $WindowsConfigDir "keyboard-layout.reg"

    if (Test-Path $RegPath) {
        # Проверка наличия Scancode Map
        $ScancodeMap = Get-ItemProperty -Path $RegPath -Name "Scancode Map" -ErrorAction SilentlyContinue

        if ($ScancodeMap) {
            # Экспорт в .reg файл
            reg export "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Keyboard Layout" $RegFile /y 2>$null

            if (Test-Path $RegFile) {
                Write-Host "  ✓ Keyboard Layout registry (Scancode Map)" -ForegroundColor Green

                # Создание README с пояснением
                $ReadmePath = Join-Path $WindowsConfigDir "keyboard-layout-README.txt"
                @"
Keyboard Layout Registry Settings
==================================

Этот файл содержит настройки клавиатуры из реестра Windows.
В частности, переназначение Caps Lock → Ctrl.

Для применения:
1. Дважды кликните на keyboard-layout.reg
2. Подтвердите добавление в реестр
3. Перезагрузите компьютер

ВНИМАНИЕ: Применяйте только если уверены в настройках!

Текущие настройки:
Path: HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Keyboard Layout
Value: Scancode Map

Для отмены изменений:
1. Откройте regedit
2. Перейдите по пути выше
3. Удалите параметр "Scancode Map"
4. Перезагрузите компьютер
"@ | Out-File -FilePath $ReadmePath -Encoding UTF8

                Write-Host "    ✓ README with instructions" -ForegroundColor Green
            }
        } else {
            Write-Host "  ⓘ No Scancode Map found in registry" -ForegroundColor Gray
        }
    }

    # Экспорт других полезных настроек Windows
    $RegExports = @(
        @{
            Name = "WSL Settings"
            Path = "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Lxss"
            File = "wsl-settings.reg"
        }
    )

    foreach ($Export in $RegExports) {
        $ExportFile = Join-Path $WindowsConfigDir $Export.File
        reg export $Export.Path $ExportFile /y 2>$null

        if (Test-Path $ExportFile) {
            Write-Host "  ✓ $($Export.Name)" -ForegroundColor Green
        }
    }

} catch {
    Write-Host "  ⚠️  Registry export failed: $($_.Exception.Message)" -ForegroundColor Yellow
    if (-not $IsAdmin) {
        Write-Host "     Try running as Administrator" -ForegroundColor Yellow
    }
}

# [3/4] Поиск и копирование wsl-bridge.ps1
Write-Host ""
Write-Host "[3/4] Searching for wsl-bridge.ps1..." -ForegroundColor Cyan

$BridgeScriptFound = $false
$SearchPaths = @(
    "$env:USERPROFILE\Desktop",
    "$env:USERPROFILE\Documents",
    "$env:USERPROFILE\Downloads",
    "$env:USERPROFILE"
)

foreach ($SearchPath in $SearchPaths) {
    $BridgeScript = Join-Path $SearchPath "wsl-bridge.ps1"

    if (Test-Path $BridgeScript) {
        Copy-Item $BridgeScript -Destination (Join-Path $WindowsConfigDir "wsl-bridge.ps1") -Force
        Write-Host "  ✓ wsl-bridge.ps1 found and copied" -ForegroundColor Green
        Write-Host "    Source: $BridgeScript" -ForegroundColor Gray
        $BridgeScriptFound = $true
        break
    }
}

if (-not $BridgeScriptFound) {
    Write-Host "  ⓘ wsl-bridge.ps1 not found in common locations" -ForegroundColor Gray
    Write-Host "    Checked: Desktop, Documents, Downloads, Home" -ForegroundColor Gray

    # Создание шаблона wsl-bridge.ps1
    $TemplatePath = Join-Path $WindowsConfigDir "wsl-bridge-template.ps1"

    @'
# WSL Bridge для Overleaf
# Перенаправляет порты WSL на localhost Windows

# Получить IP адрес WSL
$wslIP = (wsl -- ip addr show eth0 | Select-String '^\s*inet\s+(\d+\.\d+\.\d+\.\d+)' | ForEach-Object { $_.Matches.Groups[1].Value })

if (-not $wslIP) {
    Write-Host "❌ Не удалось получить IP WSL" -ForegroundColor Red
    exit 1
}

Write-Host "✓ WSL IP: $wslIP" -ForegroundColor Green

# Удаление старых правил (если есть)
netsh interface portproxy delete v4tov4 listenport=443 listenaddress=127.0.0.1 2>$null

# Создание проброса портов
netsh interface portproxy add v4tov4 `
    listenport=443 `
    listenaddress=127.0.0.1 `
    connectport=443 `
    connectaddress=$wslIP

Write-Host "✓ Проброс портов настроен: 127.0.0.1:443 → $wslIP:443" -ForegroundColor Green
Write-Host ""
Write-Host "Overleaf доступен на: https://localhost" -ForegroundColor Cyan
Write-Host ""
Write-Host "⚠️  Вы увидите предупреждение о сертификате" -ForegroundColor Yellow
Write-Host "    Нажмите 'Advanced' → 'Proceed to localhost'" -ForegroundColor Yellow

pause
'@ | Out-File -FilePath $TemplatePath -Encoding UTF8

    Write-Host "    ✓ Created template: wsl-bridge-template.ps1" -ForegroundColor Green
    Write-Host "      You can customize it for your needs" -ForegroundColor Gray
}

# [4/4] Сохранение информации о системе
Write-Host ""
Write-Host "[4/4] Saving Windows system information..." -ForegroundColor Cyan

$SystemInfoPath = Join-Path $WindowsConfigDir "system-info.txt"

@"
Windows System Information
==========================
Generated: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")

OS Information:
---------------
$((Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, OSArchitecture, BuildNumber | Format-List | Out-String).Trim())

Computer Information:
--------------------
$((Get-CimInstance Win32_ComputerSystem | Select-Object Name, Manufacturer, Model, TotalPhysicalMemory | Format-List | Out-String).Trim())

PowerShell Version:
------------------
$($PSVersionTable | Format-List | Out-String).Trim()

WSL Distributions:
-----------------
$(wsl --list --verbose 2>&1)

Installed Applications (Key):
----------------------------
PowerToys: $(if (Get-Command "PowerToys" -ErrorAction SilentlyContinue) { "Installed" } else { "Not found" })
Windows Terminal: $(if (Get-AppxPackage -Name "Microsoft.WindowsTerminal" -ErrorAction SilentlyContinue) { "Installed" } else { "Not found" })
Docker Desktop: $(if (Get-Command "docker" -ErrorAction SilentlyContinue) { "Installed" } else { "Not found" })

Network Adapters:
----------------
$(Get-NetAdapter | Where-Object Status -eq "Up" | Select-Object Name, InterfaceDescription, Status, LinkSpeed | Format-Table | Out-String)
"@ | Out-File -FilePath $SystemInfoPath -Encoding UTF8

Write-Host "  ✓ system-info.txt" -ForegroundColor Green

# Создание README для Windows конфигов
Write-Host ""
Write-Host "Creating README..." -ForegroundColor Cyan

$ReadmePath = Join-Path $WindowsConfigDir "README.md"

@"
# Windows Configuration Backup

This directory contains Windows-specific configuration files.

## Contents

### PowerToys
- **powertoys-settings.json** - Main PowerToys settings
- **powertoys-keyboard-manager/** - Keyboard remapping settings
- **powertoys-fancyzones/** - FancyZones layouts and settings
- **powertoys-run-settings/** - PowerToys Run plugin settings

### Registry Settings
- **keyboard-layout.reg** - Keyboard layout registry (Caps Lock → Ctrl)
- **keyboard-layout-README.txt** - Instructions for applying registry settings
- **wsl-settings.reg** - WSL configuration registry

### WSL Bridge
- **wsl-bridge.ps1** - PowerShell script for port forwarding (WSL → Windows)
- **wsl-bridge-template.ps1** - Template if the original wasn't found

### System Information
- **system-info.txt** - Windows system information snapshot

## Restoration

### PowerToys Settings
1. Copy the settings files back to:
   - Windows 10: ``%LOCALAPPDATA%\Microsoft\PowerToys``
   - Windows 11: ``%APPDATA%\Microsoft\PowerToys``
2. Restart PowerToys

### Registry Settings
**WARNING:** Only apply registry settings if you understand what they do!

1. Right-click on the .reg file
2. Select "Merge"
3. Confirm the action
4. Reboot Windows

### WSL Bridge
1. Copy ``wsl-bridge.ps1`` to your Desktop or preferred location
2. Create a shortcut with "Run as Administrator"
3. (Optional) Add to Windows Startup folder for automatic execution

## Notes

- PowerToys settings are user-specific
- Registry changes require Administrator privileges
- WSL bridge script must run as Administrator
- Reboot may be required after applying some settings

## Backup Date

Created: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
"@ | Out-File -FilePath $ReadmePath -Encoding UTF8

Write-Host "  ✓ README.md" -ForegroundColor Green

# Финальный отчет
Write-Host ""
Write-Host "=== ✅ Windows Configuration Backup Complete ===" -ForegroundColor Green
Write-Host ""
Write-Host "📁 Backup location: $WindowsConfigDir" -ForegroundColor Cyan
Write-Host ""
Write-Host "📋 Backed up:" -ForegroundColor White

$BackupItems = Get-ChildItem -Path $WindowsConfigDir -Recurse -File

foreach ($Item in $BackupItems) {
    $RelativePath = $Item.FullName.Replace($WindowsConfigDir, "").TrimStart('\')
    $Size = if ($Item.Length -lt 1KB) {
        "$($Item.Length) B"
    } elseif ($Item.Length -lt 1MB) {
        "{0:N2} KB" -f ($Item.Length / 1KB)
    } else {
        "{0:N2} MB" -f ($Item.Length / 1MB)
    }

    Write-Host "   ✓ $RelativePath ($Size)" -ForegroundColor Gray
}

Write-Host ""
Write-Host "💡 Next steps:" -ForegroundColor Yellow
Write-Host "   1. Review the backed up files" -ForegroundColor White
Write-Host "   2. Read README.md for restoration instructions" -ForegroundColor White
Write-Host "   3. Commit to version control (check .gitignore first!)" -ForegroundColor White
Write-Host ""
