<#
Runs the Fig. 1b read inside WSL and starts it again only if WSL dies under it.

  powershell -ExecutionPolicy Bypass -File fig1b-supervise.ps1 [-Distro Ubuntu] [-MaxRestarts 6]

Each launch runs fig1b-run.sh in WSL. When read.py ends by itself, that script writes its exit code to
/home/thoma/organum-data/reader/fig1b.exit, and this script stops and says the code:
  0 done; 1 an error (see fig1b.log); 2 a usage limit, OpenRouter credit or the spend cap; 3 a call served by another
  model; 4 no OPENROUTER_API_KEY; 5 another fig1b read was running.
It never restarts after any of these. If wsl.exe returns and no exit file is there, WSL died (or was shut down): it
waits for WSL to answer again, then launches the same command, which resumes without losing or changing a saved read.
After MaxRestarts restarts it stops. Every launch, death and exit is written to fig1b-supervisor.log beside this file.
It prints no verdict: it reads only the exit file and WSL's state.
#>
param(
    [string]$Distro = "",
    [int]$MaxRestarts = 6,
    [string]$RunScript = "/home/thoma/projects/organum-paper-fig1b-real/benchmarks/reader/supervise/fig1b-run.sh",
    [string]$ExitFile = "/home/thoma/organum-data/reader/fig1b.exit",
    [string]$User = "thoma",
    [string]$Wsl = "wsl.exe",
    [int]$WaitSeconds = 30
)
$ErrorActionPreference = "Continue"
$Log = Join-Path $PSScriptRoot "fig1b-supervisor.log"

function Say([string]$m) {
    $line = "{0} {1}" -f (Get-Date -Format "yyyy-MM-ddTHH:mm:ssK"), $m
    Write-Host $line
    Add-Content -Path $Log -Value $line
}
function WslArgs([string[]]$cmd) {
    $a = @()
    if ($Distro -ne "") { $a += @("-d", $Distro) }
    return $a + @("-u", $User, "--") + $cmd
}
function WslUp {
    & $Wsl @(WslArgs @("true")) 2>$null | Out-Null
    return ($LASTEXITCODE -eq 0)
}
function ExitCode([string]$token) {
    $out = & $Wsl @(WslArgs @("cat", $ExitFile)) 2>$null
    if ($LASTEXITCODE -ne 0 -or $null -eq $out) { return $null }
    $t = ($out | Select-Object -First 1).ToString().Trim()
    if ($t -match ('^' + [regex]::Escape($token) + ' (\d+)$')) { return [int]$Matches[1] }
    return $null      # missing, or left by an earlier launch
}
$Meaning = @{ 0 = "done"; 1 = "an error: read the end of fig1b.log"; 2 = "a usage limit, OpenRouter credit or the spend cap";
              3 = "a call served by another model: read served-mismatch.jsonl"; 4 = "no OPENROUTER_API_KEY";
              5 = "another fig1b read was running" }

$restarts = 0
Say "supervisor start (restart limit $MaxRestarts)"
while ($true) {
    $waited = 0
    while (-not (WslUp)) {
        if ($waited -ge 600) { Say "WSL does not answer after 10 minutes; stopping"; exit 10 }
        Start-Sleep -Seconds $WaitSeconds; $waited += $WaitSeconds
    }
    $token = [guid]::NewGuid().ToString("N")
    Say ("launch {0} ({1})" -f ($restarts + 1), $token)
    & $Wsl @(WslArgs @("bash", $RunScript, $token))
    $wslCode = $LASTEXITCODE
    $code = ExitCode $token
    if ($null -ne $code) {
        $why = $Meaning[$code]; if ($null -eq $why) { $why = "unknown" }
        Say "read.py ended by itself with exit $code ($why); not restarting"
        exit $code
    }
    Say "WSL died under the read (wsl.exe returned $wslCode, no exit file)"
    if ($restarts -ge $MaxRestarts) { Say "restart limit $MaxRestarts reached; stopping"; exit 11 }
    $restarts += 1
    Start-Sleep -Seconds $WaitSeconds
}
