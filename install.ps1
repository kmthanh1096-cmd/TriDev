[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][string]$Project)
$ErrorActionPreference = 'Stop'
$root = (Get-Item -LiteralPath $Project -Force)
if (!$root.PSIsContainer -or $root.PSProvider.Name -ne 'FileSystem') { throw 'Expected a project directory' }
$rules = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'AGENTS.md'))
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
