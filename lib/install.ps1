# persona-v install (Windows). Backup -> copy -> merge -> verify.
param(
    [Parameter(Mandatory = $true)][string]$KitRoot,
    [Parameter(Mandatory = $true)][string]$OcHome,
    [Parameter(Mandatory = $true)][string]$BackupRoot,
    [switch]$ForceAgentsMd,
    [switch]$SkipRestart
)

$ErrorActionPreference = 'Stop'
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupDir = Join-Path $BackupRoot $stamp
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
New-Item -ItemType File -Force -Path (Join-Path $backupDir 'manifest.list') | Out-Null

function Backup-IfExists([string]$Rel) {
    $src = Join-Path $OcHome $Rel
    if (-not (Test-Path -LiteralPath $src)) { return }
    $dest = Join-Path $backupDir $Rel
    $parent = Split-Path $dest -Parent
    if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
    Copy-Item -LiteralPath $src -Destination $dest -Force -Recurse
    Add-Content -LiteralPath (Join-Path $backupDir 'manifest.list') -Value $Rel
}

Write-Host ""
Write-Host "=== persona-v: install ===" -ForegroundColor Cyan

# --- backup everything the install can touch ---
foreach ($rel in @('AGENTS.md', 'opencode.json', 'opencode.jsonc', 'agents', 'commands', 'persona')) {
    Backup-IfExists $rel
}
Write-Host "[ok] backup -> $backupDir"

# --- agents (agents/ canonical, agent/ legacy dual cover) ---
New-Item -ItemType Directory -Force -Path (Join-Path $OcHome 'agents'), (Join-Path $OcHome 'commands'), (Join-Path $OcHome 'persona') | Out-Null
$agentNames = @()
foreach ($src in (Get-ChildItem -LiteralPath (Join-Path $KitRoot 'persona') -Filter '*.md')) {
    if ($src.Name -eq 'AGENTS.md') { continue }
    $f = $src.BaseName
    $agentNames += $f
    Copy-Item $src.FullName (Join-Path $OcHome "agents\$f.md") -Force
    if (Test-Path (Join-Path $OcHome 'agent')) {
        Copy-Item (Join-Path $OcHome "agents\$f.md") (Join-Path $OcHome "agent\$f.md") -Force
    }
}
Write-Host "[ok] agents: $($agentNames -join ', ')"

# --- global AGENTS.md: install if missing, operator edits respected ---
$agentsDst = Join-Path $OcHome 'AGENTS.md'
if ($ForceAgentsMd -or -not (Test-Path -LiteralPath $agentsDst)) {
    Copy-Item (Join-Path $KitRoot 'persona\AGENTS.md') $agentsDst -Force
    Write-Host '[ok] global AGENTS.md installed'
} else {
    Write-Host '[skip] AGENTS.md exists - keeping operator copy (menu: repair to force)' -ForegroundColor Yellow
}
Copy-Item (Join-Path $KitRoot 'persona\AGENTS.md') (Join-Path $OcHome 'persona\AGENTS.md') -Force

# --- commands ---
$cmdNames = @()
foreach ($src in (Get-ChildItem -LiteralPath (Join-Path $KitRoot 'commands') -Filter '*.md')) {
    $c = $src.BaseName
    $cmdNames += $c
    Copy-Item $src.FullName (Join-Path $OcHome "commands\$c.md") -Force
    if (Test-Path (Join-Path $OcHome 'command')) {
        Copy-Item (Join-Path $OcHome "commands\$c.md") (Join-Path $OcHome "command\$c.md") -Force
    }
}
Write-Host "[ok] commands: $(($cmdNames | ForEach-Object { "/$_" }) -join ', ')"

# --- skills (browser skill for the browse MCP channel) ---
$skillNames = @()
$skillSrc = Join-Path $KitRoot 'skills'
if (Test-Path -LiteralPath $skillSrc) {
    New-Item -ItemType Directory -Force -Path (Join-Path $OcHome 'skills') | Out-Null
    foreach ($dir in (Get-ChildItem -LiteralPath $skillSrc -Directory)) {
        Copy-Item -LiteralPath $dir.FullName -Destination (Join-Path $OcHome "skills\$($dir.Name)") -Recurse -Force
        $skillNames += $dir.Name
    }
}
Write-Host "[ok] skills: $($skillNames -join ', ')"

# --- config merge ---
& (Join-Path $KitRoot 'lib\merge-config.ps1') -OcHome $OcHome -FragmentPath (Join-Path $KitRoot 'config\opencode.fragment.json')

# --- browser tool: browse binary + MCP entry (shared by OpenCode & Arcode) ---
& (Join-Path $KitRoot 'lib\ensure-browse.ps1') -OcHome $OcHome

# --- install stamp ---
[ordered]@{ kit = 'persona-v'; installed = $stamp; kitRoot = $KitRoot } | ConvertTo-Json |
    Set-Content -LiteralPath (Join-Path $OcHome '.persona-v-install.json') -Encoding UTF8

# --- verify ---
& (Join-Path $KitRoot 'lib\status.ps1') -OcHome $OcHome

if (-not $SkipRestart) {
    Write-Host ''
    & (Join-Path $KitRoot 'lib\restart.ps1')
}

Write-Host ''
Write-Host "[done] V is on the bench: $OcHome" -ForegroundColor Green
Write-Host '       open a NEW session - the picker shows V.'
