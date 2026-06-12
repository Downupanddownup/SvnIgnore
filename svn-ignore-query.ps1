param(
    [string]$Root = $PSScriptRoot
)

$outputFile = Join-Path $PSScriptRoot "svn-ignore-report.txt"

$lines = @()
$lines += "=== SVN Ignore Report ==="
$lines += "Root: $Root"
$lines += "Time: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
$lines += ""

$projects = Get-ChildItem -Path $Root -Directory | Where-Object { Test-Path (Join-Path $_.FullName ".svn") }
if ($projects.Count -eq 0) {
    $lines += "No SVN projects found under: $Root"
    $lines | Out-File -FilePath $outputFile -Encoding UTF8
    Write-Host "Done: $outputFile (0 projects)"
    return
}

$totalIgnored = 0
foreach ($proj in $projects) {
    $p = $proj.FullName
    $lines += "========================================"
    $lines += "Project: $($proj.Name)"
    $lines += "Path: $p"
    $lines += ""

    $gi = & svn propget svn:global-ignores $p 2>$null
    if ($gi) {
        $lines += "  [svn:global-ignores] (applies to all subdirectories)"
        $gi -split "`n" | ForEach-Object { if ($_.Trim()) { $lines += "    $_" } }
        $lines += ""
    }

    $all = & svn propget svn:ignore -R $p 2>$null
    if ($all) {
        $lines += "  [svn:ignore] (per-directory)"
        $currentDir = $null
        $values = @()
        foreach ($entry in $all -split "`n") {
            if ($entry -match "^\S.*? - ") {
                if ($currentDir -and $values.Count -gt 0) {
                    $lines += "    $currentDir : $($values[0])"
                    for ($i = 1; $i -lt $values.Count; $i++) { $lines += "      $($values[$i])" }
                }
                $currentDir = ($entry -replace " - .*", "").Replace($p, "").TrimStart("\")
                if (-not $currentDir) { $currentDir = "(root)" }
                $values = @(($entry -replace "^.+? - ", ""))
            }
            elseif ($entry.Trim() -ne "") {
                $values += $entry.Trim()
            }
        }
        if ($currentDir -and $values.Count -gt 0) {
            $lines += "    $currentDir : $($values[0])"
            for ($i = 1; $i -lt $values.Count; $i++) { $lines += "      $($values[$i])" }
        }
        $lines += ""
    }

    $count = (& svn status --no-ignore $p 2>$null | Select-String "^I").Count
    $totalIgnored += $count
    $lines += "  Currently ignored items: $count"
    $lines += ""
}

$lines += "========================================"
$lines += "Total projects: $($projects.Count)"
$lines += "Total ignored items: $totalIgnored"

$lines | Out-File -FilePath $outputFile -Encoding UTF8
Write-Host "Done: $outputFile"
Write-Host "Projects: $($projects.Count), Total ignored: $totalIgnored"
