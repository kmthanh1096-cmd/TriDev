# Run with: powershell -NoProfile -File ./tests/install-check.ps1
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$installer = Join-Path $repo 'install.ps1'
$template = [IO.File]::ReadAllText((Join-Path $repo 'AGENTS.md'))
$utf8 = New-Object System.Text.UTF8Encoding($false)
$bom = New-Object System.Text.UTF8Encoding($true)
$root = Join-Path ([IO.Path]::GetTempPath()) ('TriDev check ' + [guid]::NewGuid())
$null = New-Item -ItemType Directory -Path $root
try {
    $project = (New-Item -ItemType Directory -Path (Join-Path $root 'project [1]')).FullName
    $agents = Join-Path $project 'AGENTS.md'
    $claude = Join-Path $project 'CLAUDE.md'

    function Assert-Statuses($rows, $a, $c) {
        if ($rows.Count -ne 2 -or
            $rows[0].File -cne 'AGENTS.md' -or $rows[0].Status -cne $a -or
            $rows[1].File -cne 'CLAUDE.md' -or $rows[1].Status -cne $c) {
            throw "Expected statuses: $a / $c; got $($rows.Status -join ' / ')."
        }
    }

    Assert-Statuses @(& $installer -Project $project -Check) 'MISSING' 'MISSING'
    Assert-Statuses @(& $installer -Project $project -WhatIf -Check) 'MISSING' 'MISSING'
    $null = & $installer -Project $project -WhatIf
    if (@(Get-ChildItem -LiteralPath $project -Force).Count -ne 0) {
        throw 'Check or WhatIf created a file.'
    }

    $null = & $installer -Project $project
    Assert-Statuses @(& $installer -Project $project -Check) 'MATCH' 'MATCH'

    $custom = '# Custom rule'
    [IO.File]::WriteAllText($agents, $custom, $utf8)
    $crlf = $template.Replace("`r`n", "`n").Replace("`n", "`r`n")
    [IO.File]::WriteAllText($claude, $crlf, $bom)
    $agentsBefore = (Get-FileHash -LiteralPath $agents).Hash
    $claudeBefore = (Get-FileHash -LiteralPath $claude).Hash
    $override = Join-Path $project 'AGENTS.override.md'
    [IO.File]::WriteAllText($override, '# Override', $utf8)
    $checks = @(& $installer -Project $project -Check -WarningVariable warnings -WarningAction SilentlyContinue)
    Assert-Statuses $checks 'DIFFERENT' 'MATCH'
    if (@($warnings).Count -ne 1 -or "$warnings" -notmatch 'AGENTS\.override\.md') {
        throw 'Expected a warning about the override file.'
    }
    $null = & $installer -Project $project -WarningAction SilentlyContinue
    if ((Get-FileHash -LiteralPath $agents).Hash -cne $agentsBefore -or
        (Get-FileHash -LiteralPath $claude).Hash -cne $claudeBefore) {
        throw 'Check or normal install overwrote existing rules.'
    }

    Remove-Item -LiteralPath $claude
    $null = New-Item -ItemType Directory -Path $claude
    Assert-Statuses @(& $installer -Project $project -Check -WarningAction SilentlyContinue) 'DIFFERENT' 'NOT_A_FILE'

    Write-Output 'PASS: Missing, WhatIf, normal install, match, CRLF/BOM, custom files, overrides, and non-file paths.'
} finally {
    Remove-Item -LiteralPath $root -Recurse -Force
}
