<#
.SYNOPSIS
Links .claude/skills to .agents/skills on Windows.

.DESCRIPTION
Creates one directory junction at .claude/skills pointing at .agents/skills.
.agents/skills is the real skill directory. Claude Code reads .claude/skills.
Safe to re-run. Run it once after each clone. Adding, renaming, or removing a
skill does not require running it again.
#>
$ErrorActionPreference = 'Stop'

$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$skills = Join-Path $root '.agents\skills'
$claude = Join-Path $root '.claude'
$link = Join-Path $claude 'skills'

if (-not (Test-Path -LiteralPath $skills)) {
  Write-Error ".agents\skills does not exist: $skills"
}

$skillsFull = (Resolve-Path -LiteralPath $skills).Path
New-Item -ItemType Directory -Force -Path $claude | Out-Null

$existing = Get-ChildItem -LiteralPath $claude -Force -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -eq 'skills' } |
  Select-Object -First 1

if ($null -ne $existing) {
  $isLink = [bool]($existing.Attributes -band [IO.FileAttributes]::ReparsePoint)
  if ($isLink) {
    $target = [string]($existing.Target | Select-Object -First 1)
    $resolved = $null
    if ($target) {
      try { $resolved = (Resolve-Path -LiteralPath $target).Path } catch { $resolved = $null }
    }
    if ($resolved -eq $skillsFull) {
      Write-Host "Already linked: $link -> $skillsFull"
      exit 0
    }
    Write-Error "$link points at '$target', not $skillsFull. Remove it yourself if you want this script to recreate it."
  }
  Write-Error "$link already exists and is not a junction. Remove it yourself if you want this script to create the link."
}

New-Item -ItemType Junction -Path $link -Target $skillsFull | Out-Null
Write-Host "linked $link -> $skillsFull"
