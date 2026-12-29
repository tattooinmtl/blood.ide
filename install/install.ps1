# Blood.ide Windows Installer (PowerShell)
# Builds blood-ide.exe and configures `blood` (with no args) to launch Blood.ide
# while forwarding compiler subcommands (`blood test`, `blood build`, etc.) to the Blood compiler.
$ErrorActionPreference = "Stop"

$RepoDir = Split-Path -Parent $PSScriptRoot
$InstallBin = Join-Path $env:LOCALAPPDATA "Blood.ide\bin"
$IdeExe = Join-Path $InstallBin "blood-ide.exe"

# Locate the real Blood compiler binary
$RealBlood = $null
$DefaultCompiler = Join-Path $env:LOCALAPPDATA "Programs\Blood\bin\blood.exe"
if (Test-Path $DefaultCompiler) {
    $RealBlood = $DefaultCompiler
} else {
    $Found = Get-Command blood.exe -ErrorAction SilentlyContinue
    if ($Found) {
        $RealBlood = $Found.Source
    }
}

if (-not $RealBlood) {
    Write-Error "Blood compiler (blood.exe) not found. Install Blood first from https://blood-lang.org"
    exit 1
}

Write-Host "Building Blood.ide using $RealBlood ..." -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $InstallBin | Out-Null
Push-Location $RepoDir
try {
    & $RealBlood build -o $IdeExe
    if ($LASTEXITCODE -ne 0) {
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
Write-Host "  - Type 'blood'           -> launches Blood.ide (full-screen TUI)" -ForegroundColor White
Write-Host "  - Type 'blood --cli'     -> launches Blood.ide (line-based CLI)" -ForegroundColor White
Write-Host "  - Type 'blood test/build'-> forwards to the Blood compiler ($RealBlood)" -ForegroundColor White
Write-Host ""
Write-Host "Open a new PowerShell window (or run: . `$PROFILE) to start using 'blood'." -ForegroundColor Yellow
