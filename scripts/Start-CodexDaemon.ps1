[CmdletBinding()]
param(
    [switch]$Restart
)

$ErrorActionPreference = 'Stop'
$codex = Get-Command codex.cmd, codex.exe -CommandType Application -ErrorAction SilentlyContinue |
    Select-Object -First 1
if (-not $codex) {
    throw 'Install Codex CLI and add it to PATH before starting the daemon.'
}

$action = if ($Restart) { 'restart' } else { 'start' }
$customCa = [Environment]::GetEnvironmentVariable('CODEX_CA_CERTIFICATE', 'Process')
$sslCertFile = [Environment]::GetEnvironmentVariable('SSL_CERT_FILE', 'Process')

try {
    # Select system trust for the daemon spawned by this invocation.
    [Environment]::SetEnvironmentVariable('CODEX_CA_CERTIFICATE', $null, 'Process')
    [Environment]::SetEnvironmentVariable('SSL_CERT_FILE', $null, 'Process')
    & $codex.Source app-server daemon $action
    if ($LASTEXITCODE -ne 0) {
        throw "Codex daemon $action failed with exit code $LASTEXITCODE."
    }
}
finally {
    [Environment]::SetEnvironmentVariable('CODEX_CA_CERTIFICATE', $customCa, 'Process')
    [Environment]::SetEnvironmentVariable('SSL_CERT_FILE', $sslCertFile, 'Process')
}
