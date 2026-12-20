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

$cli = $env:PHOTOMIND_CLI
if (!$cli -and $desktop) {
    $folder = Split-Path -LiteralPath $desktop
    foreach ($relative in 'runtime\python.exe','current\runtime\python.exe') {
        $candidate = Join-Path $folder $relative
        if (Test-Path -LiteralPath $candidate -PathType Leaf) {
            $cli = $candidate
            break
        }
    }
}
if (!$cli) {
    foreach ($dir in ($env:Path -split ';')) {
        if ($dir -notmatch '^[A-Za-z]:[\\/]' -or [IO.Path]::GetFullPath($dir) -eq $PWD.Path) { continue }
        $candidate = Join-Path $dir 'impasto.exe'
        if (Test-Path -LiteralPath $candidate -PathType Leaf) {
            $cli = $candidate
            break
        }
    }
}
if (!$cli) {
    throw 'Install PhotoMind or set PHOTOMIND_CLI to impasto.exe or the Python executable in the desktop handoff. https://github.com/WanX609/PhotoMind'
}
$cli = Require-Path $cli
$prefix = @()
if ([IO.Path]::GetFileName($cli) -eq 'python.exe') {
    $prefix = @('-I','-B','-X','utf8','-m','impasto')
}
$version = & $cli @prefix --version
if ($LASTEXITCODE -ne 0 -or $version -notmatch '^Impasto 0\.9\.\d+$') {
    throw 'Expected Impasto 0.9.x. Check permissions and PHOTOMIND_CLI or update the plugin/engine.'
}
[pscustomobject]@{ cli=$cli; prefix=$prefix; version=$version; desktop=$desktop }
