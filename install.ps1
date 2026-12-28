[CmdletBinding()]
param(
    [string]$GameDir = "",
    [switch]$CheckOnly,
    [switch]$Force
)

$ErrorActionPreference = "Stop"
$ModFiles = @(
    "GCMC-AllGemsStack_P.utoc",
    "GCMC-AllGemsStack_P.ucas",
    "GCMC-AllGemsStack_P.pak"
)
$ExpectedExeHash = "26E73AFD7180031D24FBA2CF91AD7628EE40B29C61D2B8B2E81B5E4E726EB3B2"
$SupportedLabel = "Abyssal Lapidary 1.0.8c / Steam build 27716229"

function Get-GameDir {
    param([string]$Hint)

    if ($Hint) {
        if (Test-Path -LiteralPath (Join-Path $Hint "GCMC\Content\Paks")) {
            return (Resolve-Path -LiteralPath $Hint).Path
        }
        if (Test-Path -LiteralPath (Join-Path $Hint "Content\Paks")) {
            # The user passed the GCMC subfolder.
            return (Resolve-Path -LiteralPath (Join-Path $Hint "..")).Path
        }
        throw "Cannot find GCMC\Content\Paks under: $Hint"
    }

    $candidates = New-Object System.Collections.Generic.List[string]
    try {
        $steam = (Get-ItemProperty -Path "HKCU:\Software\Valve\Steam" -ErrorAction Stop).SteamPath
        if ($steam) {
            $steam = $steam -replace "/", "\"
            $candidates.Add((Join-Path $steam "steamapps\common\Abyssal Lapidary"))
            $vdf = Join-Path $steam "steamapps\libraryfolders.vdf"
            if (Test-Path -LiteralPath $vdf) {
                foreach ($m in [regex]::Matches((Get-Content -LiteralPath $vdf -Raw), '"path"\s+"([^"]+)"')) {
                    $lib = $m.Groups[1].Value -replace "\\\\", "\"
                    $candidates.Add((Join-Path $lib "steamapps\common\Abyssal Lapidary"))
                }
            }
        }
    } catch { }
    try {
        $steam = (Get-ItemProperty -Path "HKLM:\SOFTWARE\WOW6432Node\Valve\Steam" -ErrorAction Stop).InstallPath
        if ($steam) { $candidates.Add((Join-Path $steam "steamapps\common\Abyssal Lapidary")) }
    } catch { }
    foreach ($drive in @("C", "D", "E", "F", "G", "H")) {
        $candidates.Add("${drive}:\SteamLibrary\steamapps\common\Abyssal Lapidary")
        $candidates.Add("${drive}:\Program Files (x86)\Steam\steamapps\common\Abyssal Lapidary")
        $candidates.Add("${drive}:\Steam\steamapps\common\Abyssal Lapidary")
    }
    foreach ($c in $candidates) {
        if ($c -and (Test-Path -LiteralPath (Join-Path $c "GCMC\Content\Paks"))) {
            return (Resolve-Path -LiteralPath $c).Path
        }
    }
    throw "Game folder not found. Re-run with: .\install.ps1 -GameDir 'D:\SteamLibrary\steamapps\common\Abyssal Lapidary'"
}

$resolved = Get-GameDir -Hint $GameDir
$exe = Join-Path $resolved "GCMC\Binaries\Win64\GCMC-Win64-Shipping.exe"
if (-not (Test-Path -LiteralPath $exe)) { throw "Not a valid game folder (missing Shipping exe): $resolved" }
$hash = (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash
Write-Host "Game folder : $resolved"
Write-Host "Host version: $SupportedLabel"
if ($hash -ne $ExpectedExeHash) {
    $msg = "Executable SHA256 differs from the supported build. This mod is byte-patched for 1.0.8c and may break other versions."
    if ($CheckOnly) { Write-Warning $msg }
    elseif (-not $Force) { throw ($msg + " Use -Force only if you know what you are doing.") }
    else { Write-Warning ($msg + " -Force supplied, continuing.") }
}
else { Write-Host "Executable  : supported build hash matches" }

$running = Get-Process -Name "GCMC-Win64-Shipping" -ErrorAction SilentlyContinue
if ($running) {
    if ($CheckOnly) { Write-Warning "The game is currently running. Close it before installing." }
    else { throw "The game is still running. Close it completely before installing." }
}

if ($CheckOnly) {
    Write-Host "CheckOnly: no files were copied."
    exit 0
}

$paks = Join-Path $resolved "GCMC\Content\Paks"
foreach ($f in $ModFiles) {
    $src = Join-Path $PSScriptRoot $f
    if (-not (Test-Path -LiteralPath $src)) { throw "Missing package file next to the installer: $src" }
}
foreach ($f in $ModFiles) {
    $src = Join-Path $PSScriptRoot $f
    $dst = Join-Path $paks $f
    Copy-Item -LiteralPath $src -Destination $dst -Force
    Write-Host ("Installed {0} ({1} bytes)" -f $f, (Get-Item -LiteralPath $dst).Length)
}
Write-Host "Done. Start the game normally through Steam. Remove the same three files to uninstall."
