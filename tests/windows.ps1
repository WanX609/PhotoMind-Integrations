# Run using Windows PowerShell 5.1 on a Windows runner. No PhotoMind install needed.
$ErrorActionPreference = 'Stop'
$discover = Join-Path $PSScriptRoot '..\shared\discover.ps1'
$dir = Join-Path $env:TEMP ("PhotoMind Test " + [guid]::NewGuid())
$runtime = Join-Path $dir 'current\runtime'
New-Item -ItemType Directory -Path $runtime | Out-Null
try {
    $env:PHOTOMIND_DESKTOP = Join-Path $dir 'PhotoMind.exe'
    $env:PHOTOMIND_CLI = $null
    New-Item -ItemType File -Path $env:PHOTOMIND_DESKTOP | Out-Null
    $python = Join-Path $runtime 'python.exe'
    # Compile out of process so the runner never loads and locks the fixture.
    $source = Join-Path $dir 'TestCli.cs'
    @'
public class TestCli {
    public static int Main(string[] args) {
        var expected = System.Environment.GetEnvironmentVariable("PM_ARGS");
        if (string.Join(" ", args) == "-I -B -X utf8 -m impasto reference stroke") return 0;
        if (string.Join(" ", args) != expected) return 2;
        System.Console.WriteLine(System.Environment.GetEnvironmentVariable("PM_VERSION"));
        return 0;
    }
}
'@ | Set-Content -Encoding ASCII -LiteralPath $source
    & "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo "/out:$python" $source
    if ($LASTEXITCODE -ne 0) { throw 'Fixture compilation failed' }
    $env:PM_VERSION = 'Impasto 0.9.0'
    $env:PM_ARGS = '-I -B -X utf8 -m impasto --version'
    $p = & $discover
    # Windows runners can expose TEMP as an 8.3 alias. Compare resolved file names.
    if ($p.cli -ne (Get-Item -LiteralPath $python).FullName -or
        $p.desktop -ne (Get-Item -LiteralPath $env:PHOTOMIND_DESKTOP).FullName) {
        throw "Portable mismatch: $($p.cli) / $python, $($p.desktop) / $env:PHOTOMIND_DESKTOP"
    }
    $a = $p.prefix
    if ((& $p.cli @a --version) -ne $env:PM_VERSION) { throw 'Unusable CLI prefix' }
    $env:PHOTOMIND_CLI = Join-Path $dir 'impasto.exe'
    Copy-Item $python $env:PHOTOMIND_CLI
    $env:PM_ARGS = '--version'
    $p = & $discover
    if ($p.cli -ne (Get-Item -LiteralPath $env:PHOTOMIND_CLI).FullName -or $p.prefix.Count -ne 0) { throw 'Override mismatch' }
    $env:PM_VERSION = 'Impasto 0.8.0'
    try { & $discover; throw 'Old version accepted' }
    catch { if ($_.Exception.Message -notlike 'Expected Impasto*') { throw } }

    # Use the compiled fixture in a real ZIP, mock only the release transport.
    $env:PHOTOMIND_CLI = $null
    $env:PHOTOMIND_DESKTOP = $null
    $env:LOCALAPPDATA = $dir
    $env:PM_VERSION = 'Impasto 0.9.0'
    $env:PM_ARGS = '-I -B -X utf8 -m impasto --version'
    $fixture = Join-Path $dir 'fixture.zip'
    Compress-Archive -LiteralPath $runtime -DestinationPath $fixture
    $digest = (Get-FileHash $fixture).Hash
    function Invoke-WebRequest {
        param([switch]$UseBasicParsing, $TimeoutSec, $Uri, $OutFile)
        if ($Uri -like '*.sha256') {
            return [pscustomobject]@{Content="$digest  photomind-windows-x86_64.zip"}
        }
        Copy-Item -LiteralPath $fixture -Destination $OutFile
    }
    $install = Join-Path $PSScriptRoot '..\shared\install.ps1'
    try { & $install; throw 'Missing consent' }
    catch { if ($_.Exception.Message -notlike 'Explicit consent*') { throw } }
    # Some Agent shells omit both variables on a supported x64 host.
    $architecture, $wow64 = $env:PROCESSOR_ARCHITECTURE, $env:PROCESSOR_ARCHITEW6432
    try {
        $env:PROCESSOR_ARCHITECTURE = $null
        $env:PROCESSOR_ARCHITEW6432 = $null
        $first = & $install -Install
    } finally {
        $env:PROCESSOR_ARCHITECTURE = $architecture
        $env:PROCESSOR_ARCHITEW6432 = $wow64
    }
    if ($first.cli -notlike '*headless\engine.*\runtime\python.exe') { throw 'Wrong runtime' }
    if ((& $discover).cli -ne $first.cli) { throw 'Discovery failed' }
    $second = & $install -Update
    if ($second.cli -eq $first.cli) { throw 'Update failed' }
    $digest = 'invalid'
    try { & $install -Update; throw 'Accepted corrupt download' }
    catch { if ($_.Exception.Message -ne 'SHA256 mismatch') { throw } }
    if ((& $discover).cli -ne $second.cli) { throw 'Lost active installation' }
} finally {
    Remove-Item -LiteralPath $dir -Recurse -Force
}
