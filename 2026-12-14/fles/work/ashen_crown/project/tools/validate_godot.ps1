param(
    [string]$GodotExe = ""
)

$ErrorActionPreference = "Stop"
$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$LogDir = Join-Path $ProjectRoot "validation_logs"
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$Stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$LogFile = Join-Path $LogDir "godot_validation_$Stamp.txt"

if ([string]::IsNullOrWhiteSpace($GodotExe)) {
    if ($env:GODOT_BIN) { $GodotExe = $env:GODOT_BIN }
    else {
        $Candidates = @(
            "godot",
            "godot4",
            "Godot_v4.8-stable_win64_console.exe",
            "Godot_v4.8-stable_win64.exe",
            "Godot_v4.3-stable_win64_console.exe",
            "Godot_v4.3-stable_win64.exe",
            (Join-Path $env:USERPROFILE "Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe")
        )
        foreach ($Candidate in $Candidates) {
            if (Test-Path $Candidate -PathType Leaf) {
                $GodotExe = (Resolve-Path $Candidate).Path
                break
            }
            $Command = Get-Command $Candidate -ErrorAction SilentlyContinue
            if ($Command) { $GodotExe = $Command.Source; break }
        }
    }
}

if ([string]::IsNullOrWhiteSpace($GodotExe) -or !(Test-Path $GodotExe -PathType Leaf)) {
    Write-Host "Godot executable not found." -ForegroundColor Red
    Write-Host "Install Godot 4.8 Standard, then run:"
    Write-Host '  .\tools\validate_godot.ps1 -GodotExe "C:\Path\To\Godot_v4.8-stable_win64_console.exe"'
    Write-Host "Or set GODOT_BIN to the executable path."
    exit 2
}

"THE ASHEN CROWN — GODOT VALIDATION" | Set-Content $LogFile
"Engine: $GodotExe" | Add-Content $LogFile
"Project: $ProjectRoot" | Add-Content $LogFile
"Started: $(Get-Date -Format o)" | Add-Content $LogFile

$Failures = 0
$Checks = @(
    @{ Name = "EDITOR IMPORT + SCRIPT PARSE"; Args = @("--headless", "--editor", "--path", $ProjectRoot, "--quit") },
    @{ Name = "HEADLESS GAME STARTUP (300 FRAMES)"; Args = @("--headless", "--path", $ProjectRoot, "--quit-after", "300") }
)

foreach ($Check in $Checks) {
    Write-Host "Running: $($Check.Name)" -ForegroundColor Cyan
    "`n===== $($Check.Name) =====" | Add-Content $LogFile
    $Arguments = $Check.Args
    # Windows PowerShell treats stderr text from native tools as terminating
    # errors when ErrorActionPreference is Stop. Godot reports some harmless
    # environment warnings on stderr, so capture them and evaluate the process
    # exit code and the combined log below instead.
    $PreviousErrorActionPreference = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $Output = & $GodotExe @Arguments 2>&1
    $ExitCode = $LASTEXITCODE
    $ErrorActionPreference = $PreviousErrorActionPreference
    $Output | Tee-Object -FilePath $LogFile -Append | Out-Host
    $Text = ($Output | Out-String)
    $HasScriptError = $Text -match '(?i)(SCRIPT ERROR|Parse Error|Failed to load script|ERROR:.*(script|parse|load))'
    if ($ExitCode -ne 0 -or $HasScriptError) {
        $Failures++
        "RESULT: FAIL (exit=$ExitCode, script_error=$HasScriptError)" | Tee-Object -FilePath $LogFile -Append | Out-Host
    } else {
        "RESULT: PASS (exit=$ExitCode; no recognized script errors in output)" | Tee-Object -FilePath $LogFile -Append | Out-Host
    }
}

"`nFinished: $(Get-Date -Format o)" | Add-Content $LogFile
if ($Failures -eq 0) {
    Write-Host "Godot validation completed. Review the log for warnings: $LogFile" -ForegroundColor Green
    exit 0
}
Write-Host "$Failures validation stage(s) failed. Send this log back for fixes: $LogFile" -ForegroundColor Red
exit 1

