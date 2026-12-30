# Installs the actions-runner Windows distribution and MinGit into the image.
# Run via `powershell -File` rather than `-Command` — the Docker legacy builder
# strips double quotes from a `powershell -Command` line.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# actions-runner at C:\home\runner — the scale set's pod command runs
# `cmd.exe /c c:\home\runner\run.cmd`.
$runnerUrl = 'https://github.com/actions/runner/releases/download/v{0}/actions-runner-win-x64-{0}.zip' -f $env:RUNNER_VERSION
Invoke-WebRequest -Uri $runnerUrl -OutFile C:\runner.zip
$h = (Get-FileHash C:\runner.zip -Algorithm SHA256).Hash.ToLower()
if ($h -ne $env:RUNNER_SHA256.ToLower()) { throw "actions-runner zip sha256 mismatch: $h" }
Expand-Archive -Path C:\runner.zip -DestinationPath C:\home\runner -Force
Remove-Item C:\runner.zip -Force

# actions/checkout needs git; servercore doesn't ship it. MinGit zip, pinned.
$gitUrl = 'https://github.com/git-for-windows/git/releases/download/v{0}/MinGit-{1}-64-bit.zip' -f $env:GIT_RELEASE, $env:GIT_VERSION
Invoke-WebRequest -Uri $gitUrl -OutFile C:\mingit.zip
$h = (Get-FileHash C:\mingit.zip -Algorithm SHA256).Hash.ToLower()
if ($h -ne $env:GIT_SHA256.ToLower()) { throw "mingit zip sha256 mismatch: $h" }
Expand-Archive -Path C:\mingit.zip -DestinationPath C:\git -Force
Remove-Item C:\mingit.zip -Force

Write-Output 'runner install complete'
