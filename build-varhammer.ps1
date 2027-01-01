# build-varhammer.ps1 — Varhammer 1.3.1 "Midnight"
# Emacs 30.2 + SBCL 2.6.0 + SLIME 2.32 + MinGit + Magit
# Fully offline out of the box — works from USB drive

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

Set-Location -Path $PSScriptRoot

$RootDir = "varhammer"
$TmpDir = "tmp_download"

if (Test-Path $RootDir) {
  Remove-Item -Recurse -Force $RootDir
}
if (Test-Path $TmpDir) {
  Remove-Item -Recurse -Force $TmpDir
}
New-Item -ItemType Directory -Path $RootDir, $TmpDir | Out-Null

# [1/14] Emacs from local directory
Write-Host "[1/14] Using local Emacs 30.2 directory..." `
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

# [2/14] SBCL from local directory
Write-Host "[2/14] Using local SBCL 2.6.0 directory..." `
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

# [3/14] SLIME loaded from local source
Write-Host "[3/14] Loading SLIME from local source..." `
  -ForegroundColor Cyan
$localSlimeDir = "$PSScriptRoot\slime-source"
if (-not (Test-Path "$localSlimeDir\slime.el")) {
  Write-Host "slime.el not found in: $localSlimeDir\" `
    -ForegroundColor Red
  Write-Host "Provide SLIME in 'slime-source/' or use internet." `
    -ForegroundColor Red
  exit 1
}
New-Item -ItemType Directory -Path "$RootDir\slime" | Out-Null
Copy-Item -Path "$localSlimeDir\*" `
  -Destination "$RootDir\slime" -Recurse -Force
Write-Host "[3/14] SLIME 2.32 loaded from local source." `
  -ForegroundColor Cyan

# [4/14] Copy portable MinGit (ucrt64 build)
Write-Host "[4/14] Copying portable MinGit..." `
  -ForegroundColor Cyan
$gitSource = "$PSScriptRoot\git-source"
if (-not (Test-Path "$gitSource\ucrt64\bin\git.exe")) {
  Write-Host "MinGit ucrt64 git.exe not found in: $gitSource\ucrt64\bin" `
    -ForegroundColor Red
  exit 1
}
New-Item -ItemType Directory -Path "$RootDir\git" -Force | Out-Null
Copy-Item -Path "$gitSource\*" `
  -Destination "$RootDir\git" -Recurse -Force

# [5/14] Copy Emacs config
Write-Host "[5/14] Copying Emacs config..." `
  -ForegroundColor Cyan
$emacsD = "$RootDir\.emacs.d"
New-Item -ItemType Directory -Path $emacsD | Out-Null
$sourceInitEl = "$PSScriptRoot\emacs-config\init.el"
if (-not (Test-Path $sourceInitEl)) {
  Write-Host "Source init.el not found in emacs-config/ folder." `
    -ForegroundColor Red
  exit 1
}
Copy-Item -Path $sourceInitEl `
  -Destination "$emacsD\init.el" -Force

# [6/14] Copy preinstalled ELPA packages
Write-Host "[6/14] Copying preinstalled ELPA packages..." `
  -ForegroundColor Cyan
$elpaSource = "$PSScriptRoot\elpa-source"
if (-not (Test-Path $elpaSource)) {
  Write-Host "elpa-source/ folder not found." `
    -ForegroundColor Red
  exit 1
}
New-Item -ItemType Directory -Path "$RootDir\elpa" -Force | Out-Null
Copy-Item -Path "$elpaSource\*" `
  -Destination "$RootDir\elpa" -Recurse -Force

# [7/14] Copy offline ELPA archive
Write-Host "[7/14] Copying offline local-elpa archive..." `
  -ForegroundColor Cyan
$localElpaSource = "$PSScriptRoot\local-elpa-source"
if (-not (Test-Path $localElpaSource)) {
  Write-Host "local-elpa-source/ folder not found." `
    -ForegroundColor Red
  exit 1
}
New-Item -ItemType Directory -Path "$RootDir\local-elpa" -Force | Out-Null
Copy-Item -Path "$localElpaSource\*" `
  -Destination "$RootDir\local-elpa" -Recurse -Force

# [8/14] Copy custom themes
Write-Host "[8/14] Copying custom themes..." `
  -ForegroundColor Cyan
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

# [9/14] Create run-emacs.bat
Write-Host "[9/14] Creating run-emacs.bat..." `
  -ForegroundColor Cyan
$batContent = @"
@echo off
setlocal
set "ROOT=%~dp0"
set "ROOT=%ROOT:~0,-1%"
set "PATH=%ROOT%\git\ucrt64\bin;%ROOT%\sbcl\bin;%PATH%"
set "HOME=%ROOT%"
set "USER_EMACS_DIRECTORY=%ROOT%\.emacs.d"
"%ROOT%\emacs\bin\emacs.exe" -q --load "%ROOT%\.emacs.d\init.el" %*
"@
Set-Content -Path "$RootDir\run-emacs.bat" `
  -Value $batContent -Encoding OEM

# [10/14] Copy run-emacs.exe
$launcherExe = "$PSScriptRoot\run-emacs.exe"
if (Test-Path $launcherExe) {
  Write-Host "[10/14] Copying run-emacs.exe..." `
    -ForegroundColor Cyan
  Copy-Item -Path $launcherExe `
    -Destination "$RootDir\run-emacs.exe" -Force
} else {
  Write-Host "[10/14] run-emacs.exe not found - skipping." `
    -ForegroundColor Yellow
}

# [11/14] Copy preinstalled Quicklisp
$qlSource = "$PSScriptRoot\quicklisp-source"
if (Test-Path $qlSource) {
  Write-Host "[11/14] Copying preinstalled Quicklisp..." `
    -ForegroundColor Cyan
  Copy-Item -Path "$qlSource" `
    -Destination "$RootDir\quicklisp" -Recurse -Force
} else {
  Write-Host "[11/14] quicklisp-source/ not found - skipping." `
    -ForegroundColor Yellow
}

# [12/14] Copy preinstalled CL libraries
$localProjectsSource = "$PSScriptRoot\local-projects-source"
if (Test-Path $localProjectsSource) {
  Write-Host "[12/14] Copying preinstalled libraries..." `
    -ForegroundColor Cyan
  New-Item -ItemType Directory `
    -Path "$RootDir\quicklisp\local-projects" -Force | Out-Null
  Copy-Item -Path "$localProjectsSource\*" `
    -Destination "$RootDir\quicklisp\local-projects\" `
    -Recurse -Force
} else {
  Write-Host "[12/14] local-projects-source/ not found - skipping." `
    -ForegroundColor Yellow
}

# [13/14] Copy .sbclrc
$sbclrcSource = "$PSScriptRoot\sbcl-config\.sbclrc"
if (Test-Path $sbclrcSource) {
  Write-Host "[13/14] Copying .sbclrc..." `
    -ForegroundColor Cyan
  Copy-Item -Path $sbclrcSource `
    -Destination "$RootDir\.sbclrc" -Force
} else {
  Write-Host "[13/14] .sbclrc not found - skipping." `
    -ForegroundColor Yellow
}

# [14/14] Copy root metadata files
$rootMetaDir = "$PSScriptRoot\root-metadata"
if (Test-Path $rootMetaDir) {
  Write-Host "[14/14] Copying root metadata files..." `
    -ForegroundColor Cyan
  Copy-Item -Path "$rootMetaDir\*" `
    -Destination "$RootDir" -Recurse -Force
} else {
  Write-Host "[14/14] root-metadata/ not found - skipping." `
    -ForegroundColor Yellow
}

# Cleanup temp
Remove-Item -Recurse -Force $TmpDir

# Create ZIP
Write-Host "Creating varhammer-portable.zip..." `
  -ForegroundColor Green
Compress-Archive -Path $RootDir `
  -DestinationPath "varhammer-portable.zip" -Force

Write-Host "[SUCCESS] Portable environment ready " `
  "(Emacs + SBCL + SLIME + Quicklisp + MinGit + Magit)." `
  -ForegroundColor Green
Write-Host "[INFO] Extract to USB and run 'run-emacs.exe'." `
  -ForegroundColor Yellow