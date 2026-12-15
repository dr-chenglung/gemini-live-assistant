# Stop the agent and frontend started by start.ps1, and close their windows.
# taskkill /T ends each window together with everything it started
# (uv, python, node), so no program is left running in the background.

$root    = $PSScriptRoot
$pidFile = "$root\.run-pids.txt"

if (-not (Test-Path $pidFile)) {
    Write-Host 'Nothing to stop (no .run-pids.txt). Was it started with start.ps1?'
    exit 0
}

foreach ($id in Get-Content $pidFile) {
    if (-not $id) { continue }
    if (Get-Process -Id $id -ErrorAction SilentlyContinue) {
        taskkill /PID $id /T /F | Out-Null
        Write-Host "Stopped window $id"
    } else {
        Write-Host "Window $id was already closed"
    }
}

# Safety net: end a leftover server on port 3000, but only if it belongs to
# THIS project (Gemini-live-translate uses the same port).
$left = Get-NetTCPConnection -LocalPort 3000 -State Listen -ErrorAction SilentlyContinue
foreach ($c in $left) {
    $cmd = (Get-CimInstance Win32_Process -Filter "ProcessId=$($c.OwningProcess)").CommandLine
    if ($cmd -and $cmd.Contains($root)) {
        taskkill /PID $c.OwningProcess /T /F | Out-Null
        Write-Host "Stopped leftover process on port 3000 ($($c.OwningProcess))"
    }
}

Remove-Item $pidFile -ErrorAction SilentlyContinue
Write-Host 'Done.'
