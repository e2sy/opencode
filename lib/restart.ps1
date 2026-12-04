# persona-v restart (Windows). Kill + relaunch OpenCode, smoke-check the process.
$ErrorActionPreference = 'SilentlyContinue'

$names = @('opencode', 'OpenCode')
foreach ($n in $names) {
    Get-Process -Name $n -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
}
Start-Sleep -Seconds 1

$exe = Get-Command opencode -ErrorAction SilentlyContinue
if (-not $exe) {
    Write-Host '[warn] opencode not on PATH - start it manually after install'
    return
}

Start-Process -FilePath $exe.Source -WindowStyle Normal
Start-Sleep -Seconds 3

$alive = $false
foreach ($n in $names) {
    if (Get-Process -Name $n -ErrorAction SilentlyContinue) { $alive = $true }
}
if ($alive) {
    Write-Host '[ok] opencode restarted (pid alive after 3s)'
} else {
    Write-Host '[warn] opencode process not visible after start - check the install'
}
Write-Host '[i] check: open a NEW session - the agent picker shows V.'
