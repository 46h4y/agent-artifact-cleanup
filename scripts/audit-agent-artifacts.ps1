[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Root
)

$rootItem = Get-Item -LiteralPath $Root -ErrorAction Stop
if (-not $rootItem.PSIsContainer) {
    throw "Root must be a directory."
}

$projectRoot = $rootItem.FullName
$folders = @(
    '.agent', '.agents', '.claude', '.codex', '.gemini', '.cursor', '.continue',
    '.roo', '.aider', '.opencode', '.windsurf', '.qoder', '.kiro', '.amazonq', '.trae'
)
$files = @(
    'AGENTS.md', 'AGENTS.override.md', 'CLAUDE.md', 'CLAUDE.local.md',
    'GEMINI.md', 'GEMINI.local.md', '.cursorrules'
)

$items = foreach ($name in $folders + $files) {
    $candidatePath = Join-Path $projectRoot $name
    if (Test-Path -LiteralPath $candidatePath) {
        $item = Get-Item -LiteralPath $candidatePath -Force
        [pscustomobject]@{
            Path = $item.FullName
            Kind = if ($item.PSIsContainer) { 'directory' } else { 'file' }
            ReparsePoint = [bool]($item.Attributes -band [IO.FileAttributes]::ReparsePoint)
        }
    }
}

[pscustomobject]@{
    ProjectRoot = $projectRoot
    Candidates = @($items)
} | ConvertTo-Json -Depth 3
