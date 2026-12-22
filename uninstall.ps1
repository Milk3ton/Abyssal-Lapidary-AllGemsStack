[CmdletBinding()]
param([string]$GameDir = "")

$ErrorActionPreference = "Stop"
$ModFiles = @(
    "GCMC-AllGemsStack_P.utoc",
    "GCMC-AllGemsStack_P.ucas",
    "GCMC-AllGemsStack_P.pak"
)

function Get-GameDir {
    param([string]$Hint)
    if ($Hint) {
        if (Test-Path -LiteralPath (Join-Path $Hint "GCMC\Content\Paks")) { return (Resolve-Path -LiteralPath $Hint).Path }
        if (Test-Path -LiteralPath (Join-Path $Hint "Content\Paks")) { return (Resolve-Path -LiteralPath (Join-Path $Hint "..")).Path }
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
    foreach ($drive in @("C", "D", "E", "F", "G", "H")) {
        $candidates.Add("${drive}:\SteamLibrary\steamapps\common\Abyssal Lapidary")
        $candidates.Add("${drive}:\Program Files (x86)\Steam\steamapps\common\Abyssal Lapidary")
        $candidates.Add("${drive}:\Steam\steamapps\common\Abyssal Lapidary")
    }
    foreach ($c in $candidates) {
        if ($c -and (Test-Path -LiteralPath (Join-Path $c "GCMC\Content\Paks"))) { return (Resolve-Path -LiteralPath $c).Path }
    }
    throw "Game folder not found. Re-run with: .\uninstall.ps1 -GameDir 'D:\SteamLibrary\steamapps\common\Abyssal Lapidary'"
}

if (Get-Process -Name "GCMC-Win64-Shipping" -ErrorAction SilentlyContinue) {
    throw "The game is still running. Close it completely before uninstalling."
}
$resolved = Get-GameDir -Hint $GameDir
$paks = Join-Path $resolved "GCMC\Content\Paks"
foreach ($f in $ModFiles) {
    $target = Join-Path $paks $f
    if (Test-Path -LiteralPath $target) {
        Remove-Item -LiteralPath $target -Force
        Write-Host "Removed $f"
    } else {
        Write-Host "Not present: $f"
    }
}
Write-Host "Uninstalled. Original game files were never replaced or modified."
