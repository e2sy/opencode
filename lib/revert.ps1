# persona-v revert (Windows). Restores backups, strips kit-owned keys, removes stamps.
param(
    [Parameter(Mandatory = $true)][string]$OcHome,
    [string]$BackupStamp
)

$ErrorActionPreference = 'Stop'
$backupRoot = Join-Path $OcHome '.persona-v-backups'

if ([string]::IsNullOrWhiteSpace($BackupStamp)) {
    $latest = Get-ChildItem -LiteralPath $backupRoot -Directory -ErrorAction SilentlyContinue |
        Sort-Object Name -Descending | Select-Object -First 1
    if (-not $latest) { throw 'No backups found - nothing to revert from.' }
    $backupDir = $latest.FullName
} else {
    $backupDir = Join-Path $backupRoot $BackupStamp
}

$manifestPath = Join-Path $backupDir 'manifest.list'
if (-not (Test-Path -LiteralPath $manifestPath)) { throw "manifest not found: $manifestPath" }

foreach ($rel in (Get-Content -LiteralPath $manifestPath)) {
    $src = Join-Path $backupDir $rel
    if (-not (Test-Path -LiteralPath $src)) { continue }
    $dest = Join-Path $OcHome $rel
    $parent = Split-Path $dest -Parent
    if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
    if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
    Copy-Item -LiteralPath $src -Destination $dest -Force -Recurse
    Write-Host "[restored] $rel"
}

# kit files on a fresh-machine install (no pre-install backup of these dirs)
foreach ($f in @('v', 'scout', 'vault', 'forge', 'probe', 'warden')) {
    foreach ($d in @('agents', 'agent')) { Remove-Item -LiteralPath (Join-Path $OcHome "$d\$f.md") -Force -ErrorAction SilentlyContinue }
}
foreach ($c in @('vkey', 'vbench', 'vship', 'vfast', 'vplan', 'vreview', 'vfix', 'vmap')) {
    foreach ($d in @('commands', 'command')) { Remove-Item -LiteralPath (Join-Path $OcHome "$d\$c.md") -Force -ErrorAction SilentlyContinue }
}
Remove-Item -LiteralPath (Join-Path $OcHome 'persona\AGENTS.md') -Force -ErrorAction SilentlyContinue
Remove-Item -LiteralPath (Join-Path $OcHome 'skills\browser') -Recurse -Force -ErrorAction SilentlyContinue
foreach ($d in @('persona', 'agents', 'agent', 'commands', 'command')) {
    $p = Join-Path $OcHome $d
    if ((Test-Path -LiteralPath $p) -and -not (Get-ChildItem -LiteralPath $p -ErrorAction SilentlyContinue)) {
        Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue
    }
}

# kit-created global AGENTS.md (no pre-install backup): remove only if verifiably ours
$agentsMd = Join-Path $OcHome 'AGENTS.md'
if (-not (Test-Path (Join-Path $backupDir 'AGENTS.md')) -and (Test-Path -LiteralPath $agentsMd)) {
    try {
        if ([System.IO.File]::ReadAllText($agentsMd) -match 'the carrier|the bench') {
            Remove-Item -LiteralPath $agentsMd -Force
            Write-Host '[removed] AGENTS.md (kit-created, no pre-install backup)'
        }
    } catch { }
}

# strip kit-owned keys if the config was kit-made (no opencode.json in backup)
$jsonPath = Join-Path $OcHome 'opencode.json'
if (-not (Test-Path (Join-Path $backupDir 'opencode.json')) -and (Test-Path -LiteralPath $jsonPath)) {
    try {
        $cfg = Get-Content -LiteralPath $jsonPath -Raw | ConvertFrom-Json
        $dirty = $false
        if ($cfg.PSObject.Properties.Name -contains 'default_agent' -and $cfg.default_agent -eq 'v') {
            $cfg.PSObject.Properties.Remove('default_agent'); $dirty = $true
        }
        foreach ($pk in @('agents', 'agent')) {
            if ($cfg.PSObject.Properties.Name -contains $pk -and $cfg.$pk) {
                foreach ($gid in @('v', 'scout', 'vault', 'forge', 'probe', 'warden')) {
                    if ($cfg.$pk.PSObject.Properties.Name -contains $gid) {
                        $cfg.$pk.PSObject.Properties.Remove($gid); $dirty = $true
                    }
                }
                if (@($cfg.$pk.PSObject.Properties).Count -eq 0) {
                    $cfg.PSObject.Properties.Remove($pk)
                }
            }
        }
        if ($cfg.PSObject.Properties.Name -contains 'mcp' -and $cfg.mcp) {
            $m = $cfg.mcp
            if ($m.PSObject.Properties.Name -contains 'servers' -and $m.servers) {
                if ($m.PSObject.Properties.Name -contains 'servers' -and $m.servers.PSObject.Properties.Name -contains 'browse') {
                    $m.servers.PSObject.Properties.Remove('browse'); $dirty = $true
                }
                if (@($m.servers.PSObject.Properties).Count -eq 0) { $m.PSObject.Properties.Remove('servers') }
            }
            if ($m.PSObject.Properties.Name -contains 'browse') {
                $m.PSObject.Properties.Remove('browse'); $dirty = $true
            }
            if (@($m.PSObject.Properties).Count -eq 0) { $cfg.PSObject.Properties.Remove('mcp') }
        }
        if ($cfg.PSObject.Properties.Name -contains 'instructions') {
            $kept = @($cfg.instructions | Where-Object {
                $s = [string]$_
                ($s -notmatch 'persona') -and ($s -notmatch '\.config[/\\]opencode[/\\]AGENTS\.md$')
            })
            if ($kept.Count -ne @($cfg.instructions).Count) {
                if ($kept.Count -gt 0) { $cfg.instructions = $kept } else { $cfg.PSObject.Properties.Remove('instructions') }
                $dirty = $true
            }
        }
        if ($dirty) {
            $keys = @($cfg.PSObject.Properties.Name | Where-Object { $_ -ne '$schema' })
            if ($keys.Count -eq 0) {
                Remove-Item -LiteralPath $jsonPath -Force
                Write-Host '[removed] opencode.json (kit-made, nothing user-owned left)'
            } else {
                ($cfg | ConvertTo-Json -Depth 100) | Set-Content -LiteralPath $jsonPath -Encoding UTF8
                Write-Host '[stripped] kit-owned keys from opencode.json'
            }
        }
    } catch {
        Write-Warning "config strip failed: $($_.Exception.Message)"
    }
}

Remove-Item -LiteralPath (Join-Path $OcHome '.persona-v-install.json') -Force -ErrorAction SilentlyContinue
Write-Host "[ok] reverted from $backupDir - restart OpenCode, the bench is clean."
