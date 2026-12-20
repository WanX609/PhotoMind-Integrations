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
} finally {
    Remove-Item -LiteralPath $dir -Recurse -Force
}
