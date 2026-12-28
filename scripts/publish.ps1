param(
    [string]$RepoName = "dotfiles"
)

$ErrorActionPreference = "Stop"

Write-Host "==> Checking prerequisites (git, gh)..."
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw "git is not installed." }
if (-not (Get-Command gh  -ErrorAction SilentlyContinue)) { throw "GitHub CLI (gh) is not installed. See https://cli.github.com/" }

gh auth status | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw "You are not logged into gh. Run 'gh auth login' first."
}

Write-Host "==> Running quick public-repo secret sanity check..."
$pattern = '(sk-[a-zA-Z0-9]{20,}|AIza[0-9A-Za-z_-]{35}|ghp_[a-zA-Z0-9]{36}|BEGIN (RSA|OPENSSH|EC) PRIVATE KEY)'
$matches = Get-ChildItem -Recurse -File | Where-Object {
    $_.FullName -notmatch '\\.git\' -and $_.Name -notin @('publish.sh', 'publish.ps1')
} | Select-String -Pattern $pattern

if ($matches) {
    $matches | Format-Table Path, LineNumber, Line
    throw "ABORTING: Potential secret detected above! Remove it before publishing."
}

if (-not (Test-Path ".git")) {
    Write-Host "==> Initializing git repository..."
    git init -b main
}

Write-Host "==> Staging and committing files..."
git add -A
git diff --cached --quiet
if ($LASTEXITCODE -ne 0) {
    git commit -m "chore: initial public chezmoi dotfiles scaffold with full tool bootstrap"
} else {
    Write-Host "Nothing new to commit."
}

$ghUser = (gh api user -q .login).Trim()
Write-Host "==> Creating PUBLIC GitHub repo: $ghUser/$RepoName..."
gh repo create $RepoName --public --source=. --remote=origin --push

Write-Host ""
Write-Host "Done! Your public dotfiles repo is live at: https://github.com/$ghUser/$RepoName"
Write-Host ""
Write-Host "Bootstrap any new machine (macOS / Linux / GCP VM):"
Write-Host "  sh -c `"`$(curl -fsLS get.chezmoi.io)`" -- init --apply $ghUser/$RepoName"
Write-Host ""
Write-Host "Bootstrap on Windows (PowerShell):"
Write-Host "  winget install twpayne.chezmoi"
Write-Host "  chezmoi init --apply $ghUser/$RepoName"
