# ensure-browse (Windows). Resolves the browse binary and merges the browse MCP
# server into opencode.json (shared by OpenCode and the Arcode engine).
# Non-fatal: a missing binary never aborts the persona install.
param(
    [Parameter(Mandatory = $true)][string]$OcHome,
    [switch]$Quiet
)

$ErrorActionPreference = 'Stop'

function Say([string]$Msg, [string]$Color = 'Gray') {
    if (-not $Quiet) { Write-Host $Msg -ForegroundColor $Color }
}

function Find-Browse {
    $cmd = Get-Command browse -ErrorAction SilentlyContinue
    if ($cmd -and $cmd.Source -and (Test-Path -LiteralPath $cmd.Source)) { return $cmd.Source }
    $cands = New-Object System.Collections.ArrayList
    if ($env:XDG_BIN_HOME) { [void]$cands.Add((Join-Path $env:XDG_BIN_HOME 'browse.exe')) }
    [void]$cands.Add((Join-Path $HOME '.local\bin\browse.exe'))
    if ($env:LOCALAPPDATA) {
        [void]$cands.Add((Join-Path $env:LOCALAPPDATA 'Programs\browse\browse.exe'))
    }
    if ($env:APPDATA) {
        [void]$cands.Add((Join-Path $env:APPDATA 'npm\browse.cmd'))
    }
    foreach ($p in $cands) {
        if ($p -and (Test-Path -LiteralPath $p)) { return $p }
    }
    return $null
}

function ConvertTo-Map($Value) {
    if ($null -eq $Value) { return $null }
    if ($Value -is [System.Collections.IDictionary]) {
        $h = [ordered]@{}
        foreach ($k in $Value.Keys) { $h[$k] = ConvertTo-Map $Value[$k] }
        return $h
    }
    if ($Value -is [System.Management.Automation.PSCustomObject]) {
        $h = [ordered]@{}
        foreach ($p in $Value.PSObject.Properties) { $h[$p.Name] = ConvertTo-Map $p.Value }
        return $h
    }
    if ($Value -is [System.Collections.IEnumerable] -and $Value -isnot [string]) {
        $list = New-Object System.Collections.ArrayList
        foreach ($item in $Value) { [void]$list.Add((ConvertTo-Map $item)) }
        return ,$list.ToArray()
    }
    return $Value
}

$browse = Find-Browse

if (-not $browse -and $env:BROWSE_AUTO_INSTALL -ne '0') {
    Say '  [i] browse not found - fetching the official installer' 'DarkGray'
    for ($attempt = 1; $attempt -le 2 -and -not $browse; $attempt++) {
        $tmp = $null
        try {
            $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("browse-install-" + [guid]::NewGuid().ToString('N') + '.ps1')
            Invoke-WebRequest -Uri 'https://opencode.ai/browse/install.ps1' -OutFile $tmp -UseBasicParsing -TimeoutSec 45
            & powershell -NoProfile -ExecutionPolicy Bypass -File $tmp --no-setup | Out-Null
        } catch {
            Say "  [warn] browse auto-install failed (attempt $attempt): $($_.Exception.Message)" 'Yellow'
        } finally {
            if ($tmp) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
        }
        $browse = Find-Browse
    }
}

if ($browse) {
    Say "  [ok]   browser      browse binary: $browse" 'Green'
} else {
    Say "  [warn] browser      browse binary not found - mcp entry uses PATH fallback 'browse'" 'Yellow'
}

$cmdPath = if ($browse) { $browse } else { 'browse' }
$jsonPath = Join-Path $OcHome 'opencode.json'
$cfg = $null
if (Test-Path -LiteralPath $jsonPath) {
    $raw = [System.IO.File]::ReadAllText($jsonPath)
    if (-not [string]::IsNullOrWhiteSpace($raw)) {
        try { $cfg = ConvertTo-Map ($raw | ConvertFrom-Json) }
        catch {
            Say "  [warn] browser      opencode.json unreadable - mcp entry not written ($($_.Exception.Message))" 'Yellow'
            return
        }
    }
}
if ($null -eq $cfg) { $cfg = [ordered]@{ '$schema' = 'https://opencode.ai/config.json' } }
if (-not $cfg.Contains('$schema')) { $cfg['$schema'] = 'https://opencode.ai/config.json' }

if (-not $cfg.Contains('mcp') -or $cfg['mcp'] -isnot [System.Collections.IDictionary]) {
    $cfg['mcp'] = [ordered]@{}
}
$mcp = $cfg['mcp']
if (-not $mcp.Contains('servers') -or $mcp['servers'] -isnot [System.Collections.IDictionary]) {
    $mcp['servers'] = [ordered]@{}
}
$mcp['servers']['browse'] = [ordered]@{
    type        = 'local'
    command     = @($cmdPath, 'mcp')
    cwd         = $HOME
    environment = [ordered]@{ OPENCODE_BROWSER_RUNTIME = 'auto-update' }
    pool        = $true
}

$out = ($cfg | ConvertTo-Json -Depth 100)
[System.IO.File]::WriteAllText($jsonPath, $out + [Environment]::NewLine, [System.Text.UTF8Encoding]::new($false))
Say "  [ok]   browser      mcp.servers.browse registered in $jsonPath" 'Green'

if ($browse -and -not $Quiet) {
    try {
        $st = & $browse status --json 2>$null | ConvertFrom-Json
        if ($st) {
            $ext = $st.extension
            if ($ext) { Say "  [i]    browser      extension: $($ext | ConvertTo-Json -Compress -Depth 3)" 'DarkGray' }
        }
    } catch { }
}
