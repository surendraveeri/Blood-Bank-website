<#
Simple helper to initialize a git repo, commit and push to GitHub.
Usage: ./push_to_github.ps1 -RemoteUrl https://github.com/username/repo.git
If you omit -RemoteUrl the script will prompt you.
#>

param(
    [string]$RemoteUrl
)

function Abort($msg){ Write-Host $msg -ForegroundColor Red; exit 1 }

if (-not (Get-Command git -ErrorAction SilentlyContinue)){
    Abort 'git is not installed or not on PATH. Install git first: https://git-scm.com/downloads'
}

$cwd = Get-Location
Write-Host "Working in: $cwd"

if (-not (Test-Path .git)){
    git init
    Write-Host 'Initialized new git repository.' -ForegroundColor Green
} else {
    Write-Host 'Git repository already initialized.' -ForegroundColor Yellow
}

git add .
try{ git commit -m "Initial commit" } catch { Write-Host 'No changes to commit or commit failed.' -ForegroundColor Yellow }

if (-not $RemoteUrl){
    $RemoteUrl = Read-Host 'Enter GitHub remote URL (https://github.com/username/repo.git)'
}

if ($RemoteUrl){
    # add or set remote
    $existing = git remote
    if ($existing -match 'origin'){
        git remote remove origin
    }
    git remote add origin $RemoteUrl
    git branch -M main
    Write-Host "Pushing to $RemoteUrl ..." -ForegroundColor Cyan
    git push -u origin main
} else {
    Write-Host 'No remote provided; repo initialized locally.' -ForegroundColor Yellow
}

Write-Host 'Done.' -ForegroundColor Green
