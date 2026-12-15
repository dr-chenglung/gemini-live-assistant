# Start the Gemini LiveKit agent and frontend together.
# Each one runs in its own window so you can read its log.
# Close a window (or press Ctrl+C in it) to stop that part.

$root    = $PSScriptRoot
$pidFile = "$root\.run-pids.txt"
$shell   = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell' }

# Do not start twice: if the windows from the last start are still open, stop here.
if (Test-Path $pidFile) {
    $alive = Get-Content $pidFile | Where-Object { $_ -and (Get-Process -Id $_ -ErrorAction SilentlyContinue) }
    if ($alive) {
        Write-Host 'Already running. Run .\stop.ps1 first.'
        exit 1
    }
}

# Port 3000 is also used by Gemini-live-translate. If it is taken, Next.js would
# move to 3001 and the browser would open the other project, so stop here.
if (Get-NetTCPConnection -LocalPort 3000 -State Listen -ErrorAction SilentlyContinue) {
    Write-Host 'Port 3000 is already in use (maybe Gemini-live-translate is running). Stop it first.'
    exit 1
}

# 1. Agent (Python, uses agent/.venv through uv)
$agent = Start-Process $shell -PassThru -WorkingDirectory "$root\agent" -ArgumentList @(
    '-NoExit', '-Command',
    "`$Host.UI.RawUI.WindowTitle = 'Gemini Agent'; uv run agent.py dev"
)

# 2. Frontend (Next.js)
$front = Start-Process $shell -PassThru -WorkingDirectory "$root\frontend" -ArgumentList @(
    '-NoExit', '-Command',
    "`$Host.UI.RawUI.WindowTitle = 'Frontend'; pnpm dev"
)

# Remember the two windows so stop.ps1 can close them.
@($agent.Id, $front.Id) | Set-Content $pidFile

# 3. Wait for the web server, then open the browser
Write-Host 'Waiting for http://localhost:3000 ...'
$ready = $false
for ($i = 0; $i -lt 60; $i++) {
    try {
        Invoke-WebRequest 'http://localhost:3000' -UseBasicParsing -TimeoutSec 2 | Out-Null
        $ready = $true
        break
    } catch {
        Start-Sleep -Seconds 2
    }
}

if ($ready) {
    Start-Process 'http://localhost:3000'
    Write-Host 'Opened http://localhost:3000'
} else {
    Write-Host 'Frontend is not ready yet. Check the Frontend window, then open http://localhost:3000 yourself.'
}
