# persona-v status (Windows). Mirrors lib/status.sh.
param([string]$OcHome)

$marks = @{ }
$vAgent = Join-Path $OcHome 'agents\v.md'
if (Test-Path -LiteralPath $vAgent) {
    $bytes = (Get-Item $vAgent).Length
    Write-Host "  [ok]   agent        agents/v.md present ($bytes bytes)" -ForegroundColor Green
} else {
    Write-Host '  [miss] agent        agents/v.md MISSING' -ForegroundColor Red
}

foreach ($f in @('scout', 'vault', 'forge', 'probe', 'warden')) {
    if (Test-Path (Join-Path $OcHome "agents\$f.md")) { Write-Host "  [ok]   subagent     $f present" -ForegroundColor Green }
    else { Write-Host "  [warn] subagent     $f missing" -ForegroundColor Yellow }
}
foreach ($c in @('vkey', 'vbench', 'vship', 'vfast', 'vplan', 'vreview', 'vfix', 'vmap')) {
    if (Test-Path (Join-Path $OcHome "commands\$c.md")) { Write-Host "  [ok]   command      /$c present" -ForegroundColor Green }
    else { Write-Host "  [warn] command      /$c missing" -ForegroundColor Yellow }
}

$agentsMd = Join-Path $OcHome 'AGENTS.md'
if (Test-Path -LiteralPath $agentsMd) {
    $raw = [System.IO.File]::ReadAllText($agentsMd)
    if ($raw -match 'the carrier|the bench') {
        Write-Host '  [ok]   global       AGENTS.md carries the V persona' -ForegroundColor Green
    } else {
        Write-Host '  [warn] global       AGENTS.md exists but is not V''s (operator copy kept)' -ForegroundColor Yellow
    }
} else {
    Write-Host '  [warn] global       no global AGENTS.md' -ForegroundColor Yellow
}

$jsonPath = Join-Path $OcHome 'opencode.json'
if (Test-Path -LiteralPath $jsonPath) {
    try {
        $cfg = Get-Content -LiteralPath $jsonPath -Raw | ConvertFrom-Json
        $registered = @()
        if ($cfg.PSObject.Properties.Name -contains 'agents' -and $cfg.agents) {
            $registered = @($cfg.agents.PSObject.Properties.Name)
        }
        $need = @('v', 'scout', 'vault', 'forge', 'probe', 'warden')
        $missing = @($need | Where-Object { $registered -notcontains $_ })
        if ($cfg.default_agent -eq 'v' -and $missing.Count -eq 0) {
            Write-Host '  [ok]   config       default_agent = v, 6 agents registered' -ForegroundColor Green
        } elseif ($cfg.default_agent -eq 'v') {
            Write-Host "  [warn] config       default_agent = v, missing agents: $($missing -join ', ')" -ForegroundColor Yellow
        } else {
            Write-Host '  [warn] config       default_agent not set to v' -ForegroundColor Yellow
        }
    } catch {
        Write-Host '  [warn] config       opencode.json unreadable' -ForegroundColor Yellow
    }
} else {
    Write-Host '  [miss] config       no opencode.json' -ForegroundColor Red
}

# --- browser tool (browse MCP) ---
$browseBin = $null
$bcmd = Get-Command browse -ErrorAction SilentlyContinue
if ($bcmd) { $browseBin = $bcmd.Source }
foreach ($cand in @((Join-Path $HOME '.local\bin\browse.exe'))) {
    if (-not $browseBin -and (Test-Path -LiteralPath $cand)) { $browseBin = $cand }
}
if ($browseBin) {
    Write-Host "  [ok]   browser      browse binary present ($browseBin)" -ForegroundColor Green
} else {
    Write-Host '  [warn] browser      browse binary missing (run install or https://opencode.ai/browse)' -ForegroundColor Yellow
}
$mcpOk = $false
if (Test-Path -LiteralPath $jsonPath) {
    try {
        $bc = Get-Content -LiteralPath $jsonPath -Raw | ConvertFrom-Json
        if ($bc.mcp -and $bc.mcp.servers -and $bc.mcp.servers.PSObject.Properties.Name -contains 'browse') { $mcpOk = $true }
        elseif ($bc.mcp -and $bc.mcp.PSObject.Properties.Name -contains 'browse') { $mcpOk = $true }
    } catch { }
}
if ($mcpOk) {
    Write-Host '  [ok]   browser      browse MCP registered in opencode.json' -ForegroundColor Green
} else {
    Write-Host '  [warn] browser      browse MCP not registered in opencode.json' -ForegroundColor Yellow
}
$browseSkill = Join-Path $OcHome 'skills\browser\SKILL.md'
if (Test-Path -LiteralPath $browseSkill) {
    Write-Host '  [ok]   browser      skills/browser/SKILL.md present' -ForegroundColor Green
} else {
    Write-Host '  [warn] browser      skills/browser/SKILL.md missing' -ForegroundColor Yellow
}

if (Test-Path (Join-Path $OcHome '.persona-v-install.json')) {
    Write-Host '  [ok]   stamp        install stamp present' -ForegroundColor Green
} else {
    Write-Host '  [warn] stamp        no install stamp (fresh install not run?)' -ForegroundColor Yellow
}

if (Get-Command opencode -ErrorAction SilentlyContinue) {
    Write-Host '  [ok]   binary       opencode on PATH' -ForegroundColor Green
} else {
    Write-Host '  [warn] binary       opencode not on PATH' -ForegroundColor Yellow
}

Write-Host ''
Write-Host '  open a session - the picker shows V.'
