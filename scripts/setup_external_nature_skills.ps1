$ErrorActionPreference = "Stop"

Set-Location "D:\skills_demo_manuscripts"

if (-not (Test-Path ".git")) {
    git init
}

if (-not (Test-Path "external")) {
    New-Item -ItemType Directory -Force "external" | Out-Null
}

if (Test-Path "external\nature-skills\.git") {
    Write-Host "nature-skills already exists. Pulling latest changes..."
    Set-Location "external\nature-skills"
    git pull
    Set-Location "D:\skills_demo_manuscripts"
}
elseif (Test-Path "external\nature-skills") {
    Write-Host "external\nature-skills exists but is not a Git repo. Please inspect it manually."
}
else {
    Write-Host "Adding nature-skills as a Git submodule..."
    git submodule add https://github.com/Yuan1z0825/nature-skills.git external/nature-skills
}

Write-Host "Done. Verify with:"
Write-Host "Test-Path D:\skills_demo_manuscripts\external\nature-skills\skills\nature-writing\SKILL.md"
