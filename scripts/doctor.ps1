<#
.SYNOPSIS
    Read-only environment diagnostic tool for Claude Desktop (Windows).
#>
$ErrorActionPreference = "SilentlyContinue"
Write-Host "=== Claude Desktop Environment Doctor (Read-Only) ===" -ForegroundColor Cyan

# 1. Check running Claude processes
$procs = Get-Process -Name "Claude*"
if ($procs) {
    Write-Host "[WARN] Running Claude processes detected (restart required after config changes):" -ForegroundColor Yellow
    $procs | ForEach-Object { Write-Host "  - PID $($_.Id): $($_.ProcessName) ($($_.Path))" }
} else {
    Write-Host "[OK] No lingering Claude Desktop processes." -ForegroundColor Green
}

# 2. Check MSIX / Appx installation & signature
$pkg = Get-AppxPackage -Name "*Claude*" | Select-Object -First 1
if ($pkg) {
    Write-Host "[OK] Claude Desktop installed: v$($pkg.Version) ($($pkg.Architecture))" -ForegroundColor Green
    $exePath = Join-Path $pkg.InstallLocation "app\Claude.exe"
    if (Test-Path $exePath) {
        $sig = Get-AuthenticodeSignature $exePath
        Write-Host "     Signature: $($sig.Status) | Signer: $($sig.SignerCertificate.Subject)"
    }
} else {
    Write-Host "[INFO] Claude Desktop MSIX package not found for current user." -ForegroundColor Yellow
}

# 3. Check HKLM / HKCU 3P Policies
$hklmPath = "HKLM:\SOFTWARE\Policies\Claude"
$hkcuPath = "HKCU:\SOFTWARE\Policies\Claude"
if (Test-Path $hklmPath) {
    Write-Host "[INFO] Machine-level 3P policy key exists: $hklmPath" -ForegroundColor Yellow
}
if (Test-Path $hkcuPath) {
    $props = Get-ItemProperty -Path $hkcuPath
    Write-Host "[OK] User-level 3P policy key exists: $hkcuPath" -ForegroundColor Green
    if ($props.inferenceProvider) { Write-Host "     inferenceProvider: $($props.inferenceProvider)" }
    if ($props.inferenceGatewayBaseUrl) { Write-Host "     inferenceGatewayBaseUrl: $($props.inferenceGatewayBaseUrl)" }
} else {
    Write-Host "[INFO] No HKCU 3P policy key found."
}

# 4. Check Local configLibrary
$localLib = Join-Path $env:LOCALAPPDATA "Claude-3p\configLibrary"
if (Test-Path $localLib) {
    $files = Get-ChildItem $localLib -Filter "*.json"
    Write-Host "[OK] Local 3P configLibrary found ($($files.Count) json files): $localLib" -ForegroundColor Green
} else {
    Write-Host "[INFO] No local Claude-3p configLibrary directory."
}

Write-Host "=== Diagnostic Complete ===" -ForegroundColor Cyan
