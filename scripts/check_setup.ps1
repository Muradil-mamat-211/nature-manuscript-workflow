$ErrorActionPreference = "Continue"

$Root = "D:\skills_demo_manuscripts"
Set-Location $Root

$checks = @(
    ".claude\agents\nature-writing.md",
    ".claude\agents\nature-citation.md",
    ".claude\agents\nature-figure.md",
    ".claude\commands\nature-manuscript.md",
    "writing_workspace\notes.md",
    "writing_workspace\claims.md",
    "writing_workspace\results.md",
    "writing_workspace\figure_plan.md",
    "writing_workspace\references.md",
    "external\nature-skills\skills\nature-writing\SKILL.md"
)

foreach ($path in $checks) {
    if (Test-Path $path) {
        Write-Host "[OK] $path"
    } else {
        Write-Host "[MISSING] $path"
    }
}
