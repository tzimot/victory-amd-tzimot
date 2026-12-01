# Compares the last few game sessions: the frame rate of the game's own frames (logs\frames-<time>.csv) and the
# switches that differed between them (logs\settings-<time>.txt). Put it beside VIctory Launcher.cmd and run
# "Compare Runs.cmd", or:  powershell -ExecutionPolicy Bypass -File Compare-Runs.ps1 [-Runs 4] [-LastSeconds 180]
# Only world frames count (200 draws or more: menus, loading screens and videos draw fewer), and of those only the
# last -LastSeconds of each session. So: play the same test route in each session, then quit right away.
param([int]$Runs = 4, [int]$LastSeconds = 180, [int]$MinDraws = 200)
$ErrorActionPreference = 'Stop'
$logs = Join-Path $PSScriptRoot 'logs'
$files = @(Get-ChildItem -LiteralPath $logs -Filter 'frames-*.csv' -ErrorAction SilentlyContinue | Sort-Object Name | Select-Object -Last $Runs)
if (-not $files) { Write-Host "No logs\frames-*.csv beside this script. Put it in the launcher's folder and play a session first."; exit 1 }

# Switches of one session; the two that name that session's own log files are left out.
function Read-Switches($path) {
    $map = @{}
    if (Test-Path -LiteralPath $path) {
        foreach ($line in [IO.File]::ReadAllLines($path)) {
            if ($line -match '^((?:VICTORY|MIMALLOC)_\w+)=(.*)$' -and $Matches[1] -notin 'VICTORY_LOG_FILE', 'VICTORY_FRAME_TIMES_FILE') { $map[$Matches[1]] = $Matches[2] }
        }
    }
    $map
}

$base = $null
$rows = foreach ($file in $files) {
    $stamp = $file.BaseName -replace '^frames-', ''
    $switches = Read-Switches (Join-Path $logs "settings-$stamp.txt")
    if ($null -eq $base) { $base = $switches }
    # What differs from the first session listed.
    $diff = @()
    foreach ($k in ($switches.Keys | Sort-Object)) { if ($base[$k] -ne $switches[$k]) { $diff += "$k=$($switches[$k])" } }
    foreach ($k in ($base.Keys | Sort-Object)) { if (-not $switches.ContainsKey($k)) { $diff += "$k (not set)" } }
    $label = 'baseline'
    if ($diff) { $label = $diff -join '; ' } elseif (-not [object]::ReferenceEquals($switches, $base)) { $label = 'same as baseline' }
    $fg = '?'
    if ($switches.ContainsKey('VICTORY_FIDELITYFX_FRAMEGEN')) { $fg = if ($switches['VICTORY_FIDELITYFX_FRAMEGEN'] -eq '0') { 'off' } else { 'ON' } }
    # elapsed_s,dt_ms,draws: world frames only.
    $at = New-Object 'System.Collections.Generic.List[double]'
    $dt = New-Object 'System.Collections.Generic.List[double]'
    foreach ($line in [IO.File]::ReadAllLines($file.FullName)) {
        if ($line -match '^(\d+(?:\.\d+)?),(\d+(?:\.\d+)?),(\d+)$' -and [long]$Matches[3] -ge $MinDraws) {
            $at.Add([double]$Matches[1]); $dt.Add([double]$Matches[2])
        }
    }
    $sel = New-Object 'System.Collections.Generic.List[double]'
    if ($dt.Count) {
        $from = $at[$at.Count - 1] - $LastSeconds
        for ($i = 0; $i -lt $dt.Count; $i++) { if ($at[$i] -ge $from) { $sel.Add($dt[$i]) } }
    }
    if ($sel.Count -lt 30) {
        [pscustomobject]@{ Session = $stamp; FG = $fg; 'Avg fps' = '-'; 'Median fps' = '-'; '1% low fps' = '-'; 'Frames >100 ms' = '-'; Seconds = '-'; Switches = "too few world frames; $label" }
        continue
    }
    $sorted = $sel.ToArray()
    [Array]::Sort($sorted)
    $n = $sorted.Length
    $sum = 0.0
    $slow = 0
    foreach ($v in $sorted) { $sum += $v; if ($v -gt 100) { $slow++ } }
    # As the runtime's own "present pacing" line (host.rs, FramePacingStats): the median is the ceil(n/2)-th frame, the
    # 1% low the average of the slowest 1% (rounded up, at least one frame).
    $median = $sorted[[math]::Min($n - 1, [math]::Max(0, [int][math]::Ceiling($n * 0.5) - 1))]
    $slowN = [math]::Min($n, [math]::Max(1, [int][math]::Ceiling($n * 0.01)))
    $worst = 0.0
    for ($i = $n - $slowN; $i -lt $n; $i++) { $worst += $sorted[$i] }
    [pscustomobject]@{
        Session = $stamp; FG = $fg
        'Avg fps' = [math]::Round($n * 1000 / $sum, 1)
        'Median fps' = [math]::Round(1000 / $median, 1)
        '1% low fps' = [math]::Round(1000 * $slowN / $worst, 1)
        'Frames >100 ms' = $slow
        Seconds = [math]::Round($sum / 1000)
        Switches = $label
    }
}
$rows | Format-Table -AutoSize -Wrap | Out-Host
Write-Host "Higher fps and fewer frames over 100 ms are better. Compare sessions with frame generation off (FG column)."
Write-Host "Switches: what differed from the first session listed. Run each setting twice; trust differences larger than the"
Write-Host "gap between two runs of the same setting."
