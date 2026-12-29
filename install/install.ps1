# Blood.ide Windows Installer (PowerShell)
# 1. Auto-installs the Blood compiler if blood.exe is missing.
# 2. Builds blood-ide.exe from this repository.
# 3. Configures `blood` (no args) to launch Blood.ide while forwarding compiler
#    subcommands (`blood test`, `blood build`, etc.) to the Blood compiler.
$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$RepoDir = Split-Path -Parent $PSScriptRoot
$InstallBin = Join-Path $env:LOCALAPPDATA "Blood.ide\bin"
$IdeExe = Join-Path $InstallBin "blood-ide.exe"
$DefaultCompiler = Join-Path $env:LOCALAPPDATA "Programs\Blood\bin\blood.exe"

function Find-RealBlood {
    if (Test-Path $DefaultCompiler) {
        return $DefaultCompiler
    }
    $Found = Get-Command blood.exe -ErrorAction SilentlyContinue
    if ($Found -and $Found.Source -ne (Join-Path $InstallBin "blood.cmd")) {
        return $Found.Source
    }
    return $null
}

$RealBlood = Find-RealBlood
if (-not $RealBlood) {
    Write-Host "Blood compiler (blood.exe) not found. Installing Blood automatically..." -ForegroundColor Yellow
    $TmpInstaller = Join-Path $env:TEMP "blood-compiler-install.ps1"
    Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/anomalyco/blood/HEAD/tools/install/install.ps1" -OutFile $TmpInstaller
    & powershell -ExecutionPolicy Bypass -File $TmpInstaller
    if ($LASTEXITCODE -ne 0) {
        throw "Blood compiler installation failed with exit code $LASTEXITCODE"
    }
    $RealBlood = Find-RealBlood
    if (-not $RealBlood) {
        throw "Blood installer finished, but blood.exe was not found at $DefaultCompiler"
    }
    $BloodBinDir = Split-Path -Parent $RealBlood
    if ($env:Path -notlike "*$BloodBinDir*") {
        $env:Path = "$BloodBinDir;$env:Path"
    }
}

Write-Host "Using Blood compiler: $RealBlood" -ForegroundColor Cyan
Write-Host "Building Blood.ide ..." -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $InstallBin | Out-Null
Push-Location $RepoDir
try {
    & $RealBlood build -o $IdeExe
    if ($LASTEXITCODE -ne 0) {
        Write-Host ""
        Write-Host "Note: Building native Blood binaries on Windows requires Clang 16+, lld-link, and MSVC C++ Build Tools / Windows SDK." -ForegroundColor Yellow
        Write-Host "Install LLVM via: winget install LLVM.LLVM" -ForegroundColor Yellow
        throw "blood build failed with exit code $LASTEXITCODE"
    }
} finally {
    Pop-Location
}

# Add Blood.ide\bin to User PATH if not already present
$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (-not $UserPath) { $UserPath = "" }
if ($UserPath -notlike "*$InstallBin*") {
    $NewPath = if ($UserPath.Trim().Length -gt 0) { "$InstallBin;$UserPath" } else { $InstallBin }
    [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
    $env:Path = "$InstallBin;$env:Path"
    Write-Host "Added $InstallBin to User PATH." -ForegroundColor Green
}

# Write smart CMD wrapper (blood.cmd) for Command Prompt
$CmdWrapper = Join-Path $InstallBin "blood.cmd"
@"
@echo off
if "%~1"=="" (
    "$IdeExe"
    exit /b %ERRORLEVEL%
)
if /i "%~1"=="--cli" (
    "$IdeExe" %*
    exit /b %ERRORLEVEL%
)
if /i "%~1"=="-c" (
    "$IdeExe" %*
    exit /b %ERRORLEVEL%
)
if /i "%~1"=="ide" (
    shift
    "$IdeExe" %*
    exit /b %ERRORLEVEL%
)
"$RealBlood" %*
"@ | Set-Content -Path $CmdWrapper -Encoding ASCII

# Install smart PowerShell function into $PROFILE
$ProfileDir = Split-Path -Parent $PROFILE
if (-not (Test-Path $ProfileDir)) {
    New-Item -ItemType Directory -Force -Path $ProfileDir | Out-Null
}
if (-not (Test-Path $PROFILE)) {
    New-Item -ItemType File -Force -Path $PROFILE | Out-Null
}

$MarkerStart = "# >>> Blood.ide launcher >>>"
$MarkerEnd   = "# <<< Blood.ide launcher <<<"
$ProfileContent = Get-Content -Raw -Path $PROFILE -ErrorAction SilentlyContinue
if (-not $ProfileContent) { $ProfileContent = "" }

$Block = @"
$MarkerStart
function blood {
    if (`$args.Count -eq 0) {
        & "$IdeExe"
        return
    }
    if (`$args[0] -eq "--cli" -or `$args[0] -eq "-c") {
        & "$IdeExe" @args
        return
    }
    if (`$args[0] -eq "ide") {
        `$rest = if (`$args.Count -gt 1) { `$args[1..(`$args.Count - 1)] } else { @() }
        & "$IdeExe" @rest
        return
    }
    & "$RealBlood" @args
}
$MarkerEnd
"@

if ($ProfileContent -match [regex]::Escape($MarkerStart)) {
    $Pattern = "(?s)" + [regex]::Escape($MarkerStart) + ".*?" + [regex]::Escape($MarkerEnd)
    $ProfileContent = [regex]::Replace($ProfileContent, $Pattern, $Block)
} else {
    $ProfileContent = $ProfileContent.TrimEnd() + "`r`n`r`n" + $Block + "`r`n"
}
Set-Content -Path $PROFILE -Value $ProfileContent -Encoding UTF8

Write-Host ""
Write-Host "Blood.ide installed successfully!" -ForegroundColor Green
Write-Host "  - Type 'blood'            -> launches Blood.ide (full-screen TUI)" -ForegroundColor White
Write-Host "  - Type 'blood --cli'      -> launches Blood.ide (line-based CLI)" -ForegroundColor White
Write-Host "  - Type 'blood test/build' -> forwards to the Blood compiler ($RealBlood)" -ForegroundColor White
Write-Host ""
Write-Host "Run '. `$PROFILE' (or open a new PowerShell window), then type 'blood'." -ForegroundColor Yellow
