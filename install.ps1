[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][string]$Project, [switch]$Check)
$ErrorActionPreference = 'Stop'
$root = (Get-Item -LiteralPath $Project -Force)
if (!$root.PSIsContainer -or $root.PSProvider.Name -ne 'FileSystem') { throw 'Expected a project directory' }
$rules = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'AGENTS.md'))
if ($Check) {
    # Compare text without treating BOM or Windows/Unix line endings as changes.
    $expected = $rules.Replace("`r`n", "`n").Replace("`r", "`n")
    foreach ($name in 'AGENTS.md','CLAUDE.md') {
        $path = Join-Path $root.FullName $name
        try {
            $item = Get-Item -LiteralPath $path -Force -ErrorAction Stop
            if ($item.PSIsContainer) {
                $status = 'NOT_A_FILE'
            } else {
                $actual = [IO.File]::ReadAllText($item.FullName)
                $actual = $actual.Replace("`r`n", "`n").Replace("`r", "`n")
                if ([string]::Equals($actual, $expected, [StringComparison]::Ordinal)) {
                    $status = 'MATCH'
                } else {
                    $status = 'DIFFERENT'
                }
            }
        } catch [System.Management.Automation.ItemNotFoundException] {
            $status = 'MISSING'
        } catch {
            $status = 'UNREADABLE'
            Write-Warning "Could not read $path ($($_.Exception.GetType().Name))."
        }
        [pscustomobject]@{ File = $name; Status = $status; Path = $path }
    }

    foreach ($name in 'AGENTS.override.md','GEMINI.md','.agents/rules') {
        $path = Join-Path $root.FullName $name
        if (Test-Path -LiteralPath $path -ErrorAction SilentlyContinue) {
            Write-Warning "Additional rules path found: $path. Check what your editor loads."
        }
    }
    return
}

$utf8 = New-Object System.Text.UTF8Encoding($false)
foreach ($name in 'AGENTS.md','CLAUDE.md') {
    $path = Join-Path $root.FullName $name
    if (Test-Path -LiteralPath $path) {
        Write-Warning "Preserved $path. Merge AGENTS.md manually if needed."
        continue
    }
    if ($PSCmdlet.ShouldProcess($path,'Create TriDev rules')) {
        $stream = [IO.File]::Open($path,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write)
        try {
            $bytes = $utf8.GetBytes($rules)
            $stream.Write($bytes,0,$bytes.Length)
        } finally { $stream.Dispose() }
        Write-Output "Created $path"
    }
}
