# persona-v menu (Windows). Single-keypress operator UI.
param(
    [Parameter(Mandatory = $true)][string]$KitRoot
)

$Persona = 'EXPLOIT ARC'
$OcHome = Join-Path $env:USERPROFILE '.config\opencode'
$BackupRoot = Join-Path $OcHome '.persona-v-backups'
$ErrorActionPreference = 'Continue'

# ---- console: VT colors on (Setup.bat already set UTF-8 codepage) ----
$E = [char]27
try {
    Add-Type -Namespace Win32 -Name PersonaConsole -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("kernel32.dll")] public static extern System.IntPtr GetStdHandle(int n);
[System.Runtime.InteropServices.DllImport("kernel32.dll")] public static extern bool GetConsoleMode(System.IntPtr h, out int m);
[System.Runtime.InteropServices.DllImport("kernel32.dll")] public static extern bool SetConsoleMode(System.IntPtr h, int m);
'@ -ErrorAction Stop
    $hOut = [Win32.PersonaConsole]::GetStdHandle(-11)
    $mode = 0
    [void][Win32.PersonaConsole]::GetConsoleMode($hOut, [ref]$mode)
    [void][Win32.PersonaConsole]::SetConsoleMode($hOut, $mode -bor 4)
} catch { <# legacy host: ANSI degrades, menu still works #> }
try {
    $raw = $Host.UI.RawUI
    if ($raw.BufferSize.Width -lt 100) { $raw.BufferSize = New-Object System.Management.Automation.Host.Size(100, [Math]::Max($raw.BufferSize.Height, 3000)) }
    if ($raw.WindowSize.Width -lt 100) { $raw.WindowSize = New-Object System.Management.Automation.Host.Size(100, 34) }
} catch { }

$P_KEY  = "${E}[38;2;255;42;42m"
$P_TXT  = "${E}[38;2;238;214;214m"
$P_DIM  = "${E}[38;2;168;96;96m"
$P_OK   = "${E}[38;2;255;90;90m"
$P_WARN = "${E}[38;2;255;150;90m"
$P_R    = "${E}[0m"

function Read-Key { return [System.Console]::ReadKey($true).KeyChar.ToString().ToLower() }

function Write-Banner {
    Clear-Host
    Write-Host ''
    # EXPLOIT ARC block letters, blood red gradient
    $font = @{
        'E' = @('11111','10000','11110','10000','10000','11111')
        'X' = @('10001','10001','01010','00100','01010','10001')
        'P' = @('11110','10001','10001','11110','10000','10000')
        'L' = @('10000','10000','10000','10000','10000','11111')
        'O' = @('01110','10001','10001','10001','10001','01110')
        'I' = @('11111','00100','00100','00100','00100','11111')
        'T' = @('11111','00100','00100','00100','00100','00100')
        'A' = @('01110','10001','10001','11111','10001','10001')
        'R' = @('11110','10001','10001','11110','10100','10010')
        'C' = @('01111','10000','10000','10000','10000','01111')
        ' ' = @('00000','00000','00000','00000','00000','00000')
    }
    $grad = @( @(110,0,0), @(145,0,0), @(180,0,0), @(215,8,8), @(242,22,22), @(255,50,50) )
    $banner = 'EXPLOIT ARC'
    $b = [string][char]0x2588
    $unit = 2
    try { if ((($banner.Length * 12) + 2) -gt [Console]::WindowWidth) { $unit = 1 } } catch { }
    $cell = $b * $unit
    $gap = ' ' * $unit
    for ($row = 0; $row -lt 6; $row++) {
        $line = ''
        foreach ($ch in $banner.ToCharArray()) {
            $glyph = $font[[string]$ch]
            if ($null -eq $glyph) { $glyph = $font[' '] }
            $line += ($glyph[$row] -replace '1', $cell -replace '0', $gap) + $gap
        }
        $c = $grad[$row]
        Write-Host ("  ${E}[38;2;{0};{1};{2}m{3}${P_R}" -f $c[0], $c[1], $c[2], $line)
    }
    Write-Host ''
    Write-Host "  ${P_DIM}$Persona - persona kit for OpenCode${P_R}"
    Write-Host ''
}

function Show-Status {
    try {
        $st = & (Join-Path $KitRoot 'lib\status.ps1') -OcHome $OcHome
        $st | Format-List
    } catch {
        Write-Host "  ${P_WARN}(status unavailable: $($_.Exception.Message))${P_R}"
    }
    Write-Host ''
}

function Show-Menu {
    $items = @(
        @{ k = '1'; t = 'install' },   @{ k = '2'; t = 'repair' },
        @{ k = '3'; t = 'restart' },   @{ k = '4'; t = 'status' },
        @{ k = '5'; t = 'open oc' },   @{ k = '6'; t = 'revert' },
        @{ k = '7'; t = 'backups' },   @{ k = 'Q'; t = 'quit' }
    )
    $colW = 20
    for ($r = 0; $r -lt 4; $r++) {
        $line = ''
        for ($c = 0; $c -lt 2; $c++) {
            $idx = $r * 2 + $c
            if ($idx -ge $items.Count) { continue }
            $it = $items[$idx]
            $vis = '[' + $it.k + '] ' + $it.t
            $line += '  ' + $P_KEY + '[' + $it.k + ']' + $P_R + ' ' + $P_TXT + $it.t + $P_R + (' ' * [Math]::Max(0, $colW - 2 - $vis.Length))
        }
        Write-Host $line
    }
    Write-Host ''
}

function Pause-Key {
    Write-Host ''
    Write-Host "  ${P_DIM}any key to return${P_R}"
    [void][System.Console]::ReadKey($true)
}

function Show-Backups {
    Write-Host ''
    if (-not (Test-Path -LiteralPath $BackupRoot)) { Write-Host '  no backups yet'; return }
    $dirs = Get-ChildItem -LiteralPath $BackupRoot -Directory | Sort-Object Name -Descending | Select-Object -First 9
    if (-not $dirs -or @($dirs).Count -eq 0) { Write-Host '  no backups yet'; return }
    Write-Host "  ${P_KEY}backups${P_R}  ${P_DIM}newest first - press its number to revert${P_R}"
    $i = 1
    foreach ($d in $dirs) {
        Write-Host "    [$i] $($d.Name)"
        $i++
    }
    Write-Host '    [any other key] cancel'
    $pick = Read-Key
    if ($pick -match '^[1-9]$') {
        $idx = [int]$pick - 1
        if ($idx -lt $dirs.Count) {
            Write-Host ''
            Write-Host "  reverting from $($dirs[$idx].Name)..."
            & (Join-Path $KitRoot 'lib\revert.ps1') -OcHome $OcHome -BackupStamp $dirs[$idx].Name
        }
    }
}

while ($true) {
    Write-Banner
    Show-Menu
    $k = Read-Key
    switch ($k) {
        '1' {
            Write-Host ''
            Write-Host '  full install: backup, files, config. sure? [y/N]'
            if ((Read-Key) -eq 'y') {
                & (Join-Path $KitRoot 'lib\install.ps1') -KitRoot $KitRoot -OcHome $OcHome -BackupRoot $BackupRoot -ForceAgentsMd
            } else { Write-Host '  cancelled' }
            Pause-Key
        }
        '2' {
            Write-Host ''
            Write-Host '  repair: re-apply agents + commands + config. overwrite live AGENTS.md too? [y/N]'
            $force = (Read-Key) -eq 'y'
            & (Join-Path $KitRoot 'lib\install.ps1') -KitRoot $KitRoot -OcHome $OcHome -BackupRoot $BackupRoot -SkipRestart -ForceAgentsMd:$force
            Write-Host '  [ok] repaired - restart OpenCode to reload'
            Pause-Key
        }
        '3' { Write-Host ''; & (Join-Path $KitRoot 'lib\restart.ps1'); Pause-Key }
        '4' { Write-Host ''; Show-Status; Pause-Key }
        '5' {
            $exe = Get-Command opencode -ErrorAction SilentlyContinue
            if ($exe) { Start-Process -FilePath $exe.Source -WindowStyle Normal; Write-Host '  [ok] opencode launched' }
            else { Write-Host '  [warn] opencode not on PATH' }
            Pause-Key
        }
        '6' {
            Write-Host ''
            Write-Host '  full revert from latest backup (files + config keys). sure? [y/N]'
            if ((Read-Key) -eq 'y') { & (Join-Path $KitRoot 'lib\revert.ps1') -OcHome $OcHome }
            else { Write-Host '  cancelled' }
            Pause-Key
        }
        '7' { Show-Backups; Pause-Key }
        'q' { return }
        default { }
    }
}
