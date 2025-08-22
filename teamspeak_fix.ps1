function Get-TS3Path {
    $regPaths = @(
        "HKLM:\SOFTWARE\TeamSpeak 3 Client",
        "HKLM:\SOFTWARE\WOW6432Node\TeamSpeak 3 Client",
        "HKCU:\SOFTWARE\TeamSpeak 3 Client"
    )

    foreach ($reg in $regPaths) {
        if (Test-Path $reg) {
            $val = (Get-ItemProperty -Path $reg -ErrorAction SilentlyContinue).ClientPath
            if ($val -and (Test-Path $val)) {
                return $val
            }
        }
    }

    # Common fallback directories
    $commonDirs = @(
        "$env:ProgramFiles\TeamSpeak 3 Client",
        "${env:ProgramFiles(x86)}\TeamSpeak 3 Client",
        "$env:LOCALAPPDATA\TeamSpeak 3 Client"
    )

    foreach ($dir in $commonDirs) {
        $exe64 = Join-Path $dir "ts3client_win64.exe"
        $exe32 = Join-Path $dir "ts3client_win32.exe"
        if (Test-Path $exe64) { return $exe64 }
        if (Test-Path $exe32) { return $exe32 }
    }

    # Last resort: search entire Program Files for ts3client
    $searchDirs = @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA)
    foreach ($d in $searchDirs) {
        $found = Get-ChildItem -Path $d -Filter "ts3client*.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($found) { return $found.FullName }
    }

    return $null
}


function Remove-TSKeys {
    $keys = @(
        "HKCU:\Software\TeamSpeak",             # TS5 leftovers
        "HKCU:\Software\Classes\ts3",
        "HKCU:\Software\Classes\ts3server",
        "HKCR:\ts3",
        "HKCR:\ts3server"
    )

    foreach ($key in $keys) {
        if (Test-Path $key) {
            try {
                Remove-Item -Path $key -Recurse -Force
                Write-Output "Removed $key"
            } catch {
                Write-Warning "Failed to remove $key : $_"
            }
        }
    }
}

function Register-TS3Protocol {
    param(
        [string]$Protocol,
        [string]$ExePath
    )

    $base = "HKCU:\Software\Classes\$Protocol"

    New-Item -Path $base -Force | Out-Null
    Set-ItemProperty -Path $base -Name "(Default)" -Value "URL:$Protocol Protocol"
    New-ItemProperty -Path $base -Name "URL Protocol" -Value "" -PropertyType String -Force | Out-Null

    $cmdPath = Join-Path $base "shell\open\command"
    New-Item -Path $cmdPath -Force | Out-Null
    Set-ItemProperty -Path $cmdPath -Name "(Default)" -Value "`"$ExePath`" `%1"

    Write-Output "Registered $Protocol -> $ExePath"
}

# --- MAIN ---

$ts3 = Get-TS3Path
if (-not $ts3) {
    Write-Warning "TeamSpeak 3 not found. Exiting."
    exit 1
}

Write-Output "Found TeamSpeak 3 at: $ts3"
Write-Output "Cleaning old TeamSpeak registry entries..."
Remove-TSKeys

Write-Output "Registering TeamSpeak 3 protocol handlers..."
Register-TS3Protocol -Protocol "ts3" -ExePath $ts3
Register-TS3Protocol -Protocol "ts3server" -ExePath $ts3

Write-Output "TeamSpeak 3 registry associations restored."
