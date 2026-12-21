param([switch]$Install, [switch]$Update)
$ErrorActionPreference = 'Stop'
if (!$Install -and !$Update) { throw 'Explicit consent required for -Install or -Update.' }
$discover = Join-Path $PSScriptRoot 'discover.ps1'
if (!$Update) {
    try { $existing = & $discover; return $existing } catch {
        if ($_.Exception.Message -notlike 'Expected Impasto*') { throw }
    }
}
if ($env:PHOTOMIND_CLI) { throw 'Check explicit PHOTOMIND_CLI first.' }
# Agent hosts may launch PowerShell with a minimal environment. Ask the OS
# instead of relying on inherited variables when the runtime supports it.
$runtime = 'System.Runtime.InteropServices.RuntimeInformation' -as [type]
$x64 = if ($runtime) { $runtime::OSArchitecture -eq 'X64' }
       else { @($env:PROCESSOR_ARCHITECTURE, $env:PROCESSOR_ARCHITEW6432) -contains 'AMD64' }
if (!$x64) {
    throw 'No compatible Headless asset.'
}
$tag = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'headless.version')).Trim()
$asset = 'photomind-windows-x86_64.zip'
$url = "https://github.com/WanX609/PhotoMind/releases/download/$tag/$asset"
$base = Join-Path $env:LOCALAPPDATA 'PhotoMind\headless'
$id = 'engine.' + [guid]::NewGuid().ToString('N')
$tmp = Join-Path $base $id
[IO.Directory]::CreateDirectory($tmp) | Out-Null
$zip = Join-Path $tmp $asset
$pointer = Join-Path $base 'active'
$next = Join-Path $tmp 'pointer'
$ProgressPreference = 'SilentlyContinue'
try {
    $expected = (Invoke-WebRequest -UseBasicParsing -TimeoutSec 60 -Uri "$url.sha256").Content
    if ($expected -is [byte[]]) { $expected = [Text.Encoding]::ASCII.GetString($expected) }
    Invoke-WebRequest -UseBasicParsing -TimeoutSec 600 -Uri $url -OutFile $zip
    $hash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash
    if ($expected.Trim() -ne "$hash  $asset") { throw 'SHA256 mismatch' }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($zip, $tmp)
    Remove-Item -LiteralPath $zip
    try {
        $env:PHOTOMIND_CLI = Join-Path $tmp 'runtime\python.exe'
        $p = & $discover
        $a = $p.prefix
        & $p.cli @a reference stroke | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'Engine verification failed' }
    } finally { $env:PHOTOMIND_CLI = $null }
    [IO.File]::WriteAllText($next, $id)
    if ([IO.File]::Exists($pointer)) {
        [IO.File]::Replace($next, $pointer, (Join-Path $tmp 'previous'))
    } else { [IO.File]::Move($next, $pointer) }
    return $p
} catch {
    if (![IO.File]::Exists($pointer) -or [IO.File]::ReadAllText($pointer) -ne $id) {
        Remove-Item -LiteralPath $tmp -Recurse -Force
    }
    throw
}
