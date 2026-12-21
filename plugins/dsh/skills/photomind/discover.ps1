# Return an argv prefix, never a string for Invoke-Expression.
$ErrorActionPreference = 'Stop'
function Require-Path($path) {
    if ($path -notmatch '^(?:[A-Za-z]:[\\/]|\\\\)' -or
        !(Test-Path -LiteralPath $path -PathType Leaf) -or
        [IO.Path]::GetExtension($path) -ne '.exe') {
        throw "Expected an absolute path to a trusted .exe: $path"
    }
    return (Get-Item -LiteralPath $path).FullName
}

$desktop = $env:PHOTOMIND_DESKTOP
if ($desktop) {
    $desktop = Require-Path $desktop
} else {
    $roots = @("$env:LOCALAPPDATA\PhotoMind.Studio", "$env:LOCALAPPDATA\Programs\PhotoMind",
               "$env:ProgramFiles\PhotoMind")
    foreach ($root in $roots) {
        foreach ($relative in 'current\PhotoMind.exe','PhotoMind.exe') {
            $candidate = Join-Path $root $relative
            if (Test-Path -LiteralPath $candidate -PathType Leaf) {
                $desktop = $candidate
                break
            }
        }
        if ($desktop) { break }
    }
}

function Candidates {
    if ($env:PHOTOMIND_CLI) {
        Require-Path $env:PHOTOMIND_CLI
        return
    }
    $base = Join-Path $env:LOCALAPPDATA 'PhotoMind\headless'
    $pointer = Join-Path $base 'active'
    if (Test-Path -LiteralPath $pointer -PathType Leaf) {
        $id = [IO.File]::ReadAllText($pointer).Trim()
        if ($id -match '^engine\.[a-f0-9]{32}$') { Join-Path $base "$id\runtime\python.exe" }
    }
    if ($desktop) {
        $folder = Split-Path -LiteralPath $desktop
        Join-Path $folder 'runtime\python.exe'
        Join-Path $folder 'current\runtime\python.exe'
    }
    foreach ($dir in ($env:Path -split ';')) {
        if ($dir -notmatch '^[A-Za-z]:[\\/]' -or [IO.Path]::GetFullPath($dir) -eq $PWD.Path) { continue }
        Join-Path $dir 'impasto.exe'
    }
}
foreach ($candidate in (Candidates)) {
    if (!(Test-Path -LiteralPath $candidate -PathType Leaf)) { continue }
    $cli = Require-Path $candidate
    $prefix = @()
    if ([IO.Path]::GetFileName($cli) -eq 'python.exe') {
        $prefix = @('-I','-B','-X','utf8','-m','impasto')
    }
    try { $version = & $cli @prefix --version } catch { continue }
    if ($LASTEXITCODE -eq 0 -and $version -is [string] -and $version -match '^Impasto 0\.9\.\d+$') {
        return [pscustomobject]@{ cli=$cli; prefix=$prefix; version=$version; desktop=$desktop }
    }
}
throw 'Expected Impasto 0.9.x. Check PHOTOMIND_CLI or request a Headless installation.'
