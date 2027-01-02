# Runs the same script as Linux and macOS, in the Bash that comes with Git.
$env:Path = @(
    [System.Environment]::GetEnvironmentVariable("Path", "Machine")
    [System.Environment]::GetEnvironmentVariable("Path", "User")
    $env:Path
) -join ";"
$bash = Join-Path $env:ProgramFiles "Git\bin\bash.exe"
if (-not (Test-Path $bash)) {
    Write-Warning "[setup] Skipped a step that needs Git for Windows: $(Split-Path -Leaf $PSCommandPath)"
    exit 0
}
$script = [System.IO.Path]::GetTempFileName()
[System.IO.File]::WriteAllText($script, @'
{{ . }}
'@)
& $bash $script
Remove-Item $script
exit 0
