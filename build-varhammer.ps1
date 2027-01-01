# build-varhammer.ps1 — Varhammer 1.3.0 "Midnight" portable dev env:
# Emacs 30.2 + SBCL 2.6.0 + SLIME 2.32 + Magit 4.7.2
# Fully offline out of the box — works from USB flash drive

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

$RootDir = "varhammer"
$TmpDir = "tmp_download"

if (Test-Path $RootDir) { Remove-Item -Recurse -Force $RootDir }
if (Test-Path $TmpDir) { Remove-Item -Recurse -Force $TmpDir }

New-Item -ItemType Directory -Path $RootDir, $TmpDir | Out-Null

# [1/13] Emacs from local directory (like SBCL)
Write-Host "[1/13] Using local Emacs 30.2 directory..." `
           -ForegroundColor Cyan
$localEmacsDir = "$PSScriptRoot\emacs-source"
if (-not (Test-Path "$localEmacsDir\bin\emacs.exe")) {
    Write-Host "emacs.exe not found in: $localEmacsDir\bin\" `
               -ForegroundColor Red
    exit 1
}
New-Item -ItemType Directory -Path "$RootDir/emacs" | Out-Null
Copy-Item -Path "$localEmacsDir\*" `
          -Destination "$RootDir/emacs" -Recurse -Force

# [2/13] SBCL from local directory
Write-Host "[2/13] Using local SBCL 2.6.0 directory..." `
           -ForegroundColor Cyan
$localSbclDir = "$PSScriptRoot\sbcl-source"
if (-not (Test-Path "$localSbclDir\bin\sbcl.exe")) {
    Write-Host "sbcl.exe not found in: $localSbclDir\bin\" `
               -ForegroundColor Red
    exit 1
}
New-Item -ItemType Directory -Path "$RootDir/sbcl" | Out-Null
Copy-Item -Path "$localSbclDir\*" `
          -Destination "$RootDir/sbcl" -Recurse -Force

# [3/13] SLIME loaded from local source (fallback)
Write-Host "[3/13] Loading SLIME from local source..." `
           -ForegroundColor Cyan
$localSlimeDir = "$PSScriptRoot\slime-source"
if (-not (Test-Path "$localSlimeDir\slime.el")) {
    Write-Host "slime.el not found in: $localSlimeDir\" `
               -ForegroundColor Red
    Write-Host "Please provide SLIME in 'slime-source/' or ensure " `
               "internet access." -ForegroundColor Red
    exit 1
}
New-Item -ItemType Directory -Path "$RootDir\slime" | Out-Null
Copy-Item -Path "$localSlimeDir\*" `
          -Destination "$RootDir\slime" -Recurse -Force
Write-Host "[3/13] SLIME 2.32 loaded from local source." `
           -ForegroundColor Cyan

# [4/13] Create Emacs config from source file
Write-Host "[4/13] Copying Emacs config..." -ForegroundColor Cyan

$emacsD = "$RootDir/.emacs.d"
New-Item -ItemType Directory -Path $emacsD | Out-Null

$sourceInitEl = "$PSScriptRoot\emacs-config\init.el"
if (-not (Test-Path $sourceInitEl)) {
    Write-Host "Source init.el not found in emacs-config/ folder." `
               -ForegroundColor Red
    exit 1
}

Copy-Item -Path $sourceInitEl -Destination "$emacsD/init.el" -Force

# [5/13] Copy preinstalled ELPA packages (Magit and dependencies)
Write-Host "[5/13] Copying preinstalled ELPA packages..." -ForegroundColor Cyan

$elpaSource = "$PSScriptRoot\elpa-source"
if (-not (Test-Path $elpaSource)) {
    Write-Host "elpa-source/ folder not found." -ForegroundColor Red
    exit 1
}
New-Item -ItemType Directory -Path "$RootDir\elpa" -Force | Out-Null
Copy-Item -Path "$elpaSource\*" -Destination "$RootDir\elpa\" -Recurse -Force

# [6/13] Copy offline ELPA archive (local-elpa)
Write-Host "[6/13] Copying offline local-elpa archive..." -ForegroundColor Cyan

$localElpaSource = "$PSScriptRoot\local-elpa-source"
if (-not (Test-Path $localElpaSource)) {
    Write-Host "local-elpa-source/ folder not found." -ForegroundColor Red
    exit 1
}
New-Item -ItemType Directory -Path "$RootDir\local-elpa" -Force | Out-Null
Copy-Item -Path "$localElpaSource\*" -Destination "$RootDir\local-elpa\" -Recurse -Force

# [7/13] Copy custom themes
Write-Host "[7/13] Copying custom themes..." -ForegroundColor Cyan

$themeDestDir = "$RootDir\.emacs.d\themes"
New-Item -ItemType Directory -Path $themeDestDir -Force | Out-Null

$themeFiles = @(
    "varhammer-theme.el",
    "spolsky-theme.el",
    "batppuccin.el",
    "batppuccin-mocha-theme.el"
)

foreach ($theme in $themeFiles) {
    $source = "$PSScriptRoot\themes-source\$theme"
    $dest = "$themeDestDir\$theme"
    if (Test-Path $source) {
        Copy-Item -Path $source -Destination $dest -Force
    } else {
        Write-Host "WARNING: $theme not found at $source" `
                   -ForegroundColor Yellow
        if ($theme -eq "varhammer-theme.el") {
            Write-Host "ERROR: Mandatory theme varhammer is missing." `
                       -ForegroundColor Red
            exit 1
        }
    }
}

# [8/13] Create run-emacs.bat
Write-Host "[8/13] Creating run-emacs.bat..." -ForegroundColor Cyan

$batContent = @"
@echo off
setlocal
set "ROOT=%~dp0"
set "ROOT=%ROOT:~0,-1%"
set "PATH=%ROOT%\sbcl\bin;%PATH%"
set "HOME=%ROOT%"
set "USER_EMACS_DIRECTORY=%ROOT%\.emacs.d"
"%ROOT%\emacs\bin\emacs.exe" -q --load "%ROOT%\.emacs.d\init.el" %*
"@

Set-Content -Path "$RootDir/run-emacs.bat" `
            -Value $batContent -Encoding OEM

# [9/13] Copy precompiled run-emacs.exe (optional but recommended)
$launcherExe = "$PSScriptRoot\run-emacs.exe"
if (Test-Path $launcherExe) {
    Write-Host "[9/13] Copying run-emacs.exe..." -ForegroundColor Cyan
    Copy-Item -Path $launcherExe `
              -Destination "$RootDir\run-emacs.exe" -Force
} else {
    Write-Host "[9/13] run-emacs.exe not found - skipping." `
               -ForegroundColor Yellow
}

# [10/13] Include preinstalled Quicklisp (offline-ready)
$qlSource = "$PSScriptRoot\quicklisp-source"
if (Test-Path $qlSource) {
    Write-Host "[10/13] Copying preinstalled Quicklisp..." `
               -ForegroundColor Cyan
    Copy-Item -Path "$qlSource" `
              -Destination "$RootDir\quicklisp" -Recurse -Force
}

# [11/13] Copy preinstalled libraries to local-projects
$localProjectsSource = "$PSScriptRoot\local-projects-source"
if (Test-Path $localProjectsSource) {
    Write-Host "[11/13] Copying preinstalled libraries..." `
               -ForegroundColor Cyan
    New-Item -ItemType Directory `
             -Path "$RootDir\quicklisp\local-projects" -Force | Out-Null
    Copy-Item -Path "$localProjectsSource\*" `
              -Destination "$RootDir\quicklisp\local-projects\" `
              -Recurse -Force
}

# [12/13] Copy .sbclrc for SBCL startup
$sbclrcSource = "$PSScriptRoot\sbcl-config\.sbclrc"
if (Test-Path $sbclrcSource) {
    Write-Host "[12/13] Copying .sbclrc..." -ForegroundColor Cyan
    Copy-Item -Path $sbclrcSource `
              -Destination "$RootDir\.sbclrc" -Force
} else {
    Write-Host "[12/13] .sbclrc not found - skipping." `
               -ForegroundColor Yellow
}

# [13/13] Copy root metadata files (LICENSE, README, etc)
$rootMetaDir = "$PSScriptRoot\root-metadata"
if (Test-Path $rootMetaDir) {
    Write-Host "[13/13] Copying root metadata files..." `
               -ForegroundColor Cyan
    Copy-Item -Path "$rootMetaDir\*" `
              -Destination "$RootDir\" -Force
} else {
    Write-Host "[13/13] root-metadata/ not found - skipping." `
               -ForegroundColor Yellow
}

# Cleanup
Remove-Item -Recurse -Force $TmpDir

# Final ZIP
Write-Host "Creating varhammer-portable.zip..." -ForegroundColor Green
Compress-Archive -Path $RootDir `
                 -DestinationPath "varhammer-portable.zip" -Force

Write-Host "[SUCCESS] Portable environment ready " `
           "(Emacs + SBCL + SLIME + Quicklisp + Magit)." `
           -ForegroundColor Green
Write-Host "[INFO] Extract to USB and run 'run-emacs.exe'." `
           -ForegroundColor Yellow