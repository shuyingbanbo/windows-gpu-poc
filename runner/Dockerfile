# escape=`
# Windows GitHub Actions runner image for ARC (gha-runner-scale-set).
#
# There is no official Windows ARC runner image (GitHub does not support
# Windows on ARC). This follows the community pattern: the actions-runner
# Windows x64 distribution on the same ltsc2022 base digest pinned for the
# other Windows containers in this module (build 10.0.20348 — process
# isolation requires the container OS build to match the node's windows-build).
#
# Windows has no job-container / runner-container-hooks support, so the
# workflow job runs directly in this container: the runner scale set template
# sets ACTIONS_RUNNER_REQUIRE_JOB_CONTAINER=false and, for GPU runners,
# requests directx.microsoft.com/display on the runner container.

FROM mcr.microsoft.com/windows/servercore:ltsc2022@sha256:1520c30a2270d9033b6d7af8c7b6d7c66af25159ac87d95cc844d2116fd3e609

ARG RUNNER_VERSION=2.339.1
ARG RUNNER_SHA256=f9db00513c1fd98332b2a58c3a4ddc9598074e90f729f465c71a3057048ec54d
ARG GIT_RELEASE=2.56.1.windows.2
ARG GIT_VERSION=2.56.1.2
ARG GIT_SHA256=e9a9cad9be796c049d2bf709aadb728d85615011675b8e0c67548bda66f30d28

SHELL ["powershell", "-NoProfile", "-Command", "$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue';"]

# actions-runner at C:\home\runner — the scale set's pod command runs
# `cmd.exe /c c:\home\runner\run.cmd`.
RUN $url = "https://github.com/actions/runner/releases/download/v${env:RUNNER_VERSION}/actions-runner-win-x64-${env:RUNNER_VERSION}.zip"; `
    Invoke-WebRequest -Uri $url -OutFile C:\runner.zip; `
    $h = (Get-FileHash C:\runner.zip -Algorithm SHA256).Hash.ToLower(); `
    if ($h -ne $env:RUNNER_SHA256.ToLower()) { throw "actions-runner zip sha256 mismatch: $h" }; `
    Expand-Archive -Path C:\runner.zip -DestinationPath C:\home\runner -Force; `
    Remove-Item C:\runner.zip -Force

# actions/checkout needs git; servercore doesn't ship it. MinGit zip, pinned.
# Separate layer from the runner so a runner bump doesn't re-download git.
# hadolint ignore=DL3059
RUN $url = "https://github.com/git-for-windows/git/releases/download/v${env:GIT_RELEASE}/MinGit-${env:GIT_VERSION}-64-bit.zip"; `
    Invoke-WebRequest -Uri $url -OutFile C:\mingit.zip; `
    $h = (Get-FileHash C:\mingit.zip -Algorithm SHA256).Hash.ToLower(); `
    if ($h -ne $env:GIT_SHA256.ToLower()) { throw "mingit zip sha256 mismatch: $h" }; `
    Expand-Archive -Path C:\mingit.zip -DestinationPath C:\git -Force; `
    Remove-Item C:\mingit.zip -Force

ENV PATH="C:\git\cmd;${PATH}"

# The runner's auto-updater is off — the image is the unit of update.
# Windows has no container mode / runner-container-hooks: jobs run directly in
# this container.
ENV DISABLE_RUNNER_UPDATE=true `
    ACTIONS_RUNNER_REQUIRE_JOB_CONTAINER=false

CMD ["cmd.exe", "/c", "c:\\home\\runner\\run.cmd"]
