param(
    [Parameter(Mandatory = $true)]
    [string]$AppId,

    [Parameter(Mandatory = $true)]
    [string]$Version,

    [Parameter(Mandatory = $true)]
    [string]$Maintainer,

    [Parameter(Mandatory = $true)]
    [string]$StageDir,

    [Parameter(Mandatory = $true)]
    [string]$PkgStageDir,

    [Parameter(Mandatory = $true)]
    [string]$OutputIpk
)

$ErrorActionPreference = 'Stop'

$rootDir = (Get-Location).Path
$stagePath = Join-Path $rootDir $StageDir
$pkgStagePath = Join-Path $rootDir $PkgStageDir
$outputIpkPath = Join-Path $rootDir $OutputIpk
$outputDir = Split-Path -Parent $outputIpkPath
$webBuildPath = Join-Path $rootDir 'build/web'
$webosAssetsPath = Join-Path $rootDir 'webos'
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $stagePath, $pkgStagePath, $outputIpkPath
New-Item -ItemType Directory -Path $stagePath, $outputDir -Force | Out-Null

Copy-Item -Path (Join-Path $webBuildPath '*') -Destination $stagePath -Recurse -Force

$indexPath = Join-Path $stagePath 'index.html'
$indexHtml = [System.IO.File]::ReadAllText($indexPath, $utf8NoBom)
$indexHtml = $indexHtml.Replace('<base href="/">', '<base href="./">')
[System.IO.File]::WriteAllText($indexPath, $indexHtml, $utf8NoBom)

foreach ($asset in @('icon.png', 'largeIcon.png', 'splashBackground.png')) {
    Copy-Item -Path (Join-Path $webosAssetsPath $asset) -Destination $stagePath -Force
}

$appInfoSrc = Join-Path $webosAssetsPath 'appinfo.json'
$appInfo = [System.IO.File]::ReadAllText($appInfoSrc, $utf8NoBom)
$appInfo = [regex]::Replace($appInfo, '"version":\s*"[^"]*"', "`"version`": `"$Version`"")
[System.IO.File]::WriteAllText((Join-Path $stagePath 'appinfo.json'), $appInfo, $utf8NoBom)

if (Get-Command ares-package -ErrorAction SilentlyContinue) {
    & ares-package --no-minify -o $outputDir $stagePath
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
} else {
    $dataDir = Join-Path $pkgStagePath 'data'
    $dataAppDir = Join-Path $dataDir "usr/palm/applications/$AppId"
    $controlDir = Join-Path $pkgStagePath 'control'

    New-Item -ItemType Directory -Path $dataAppDir, $controlDir -Force | Out-Null
    Copy-Item -Path (Join-Path $stagePath '*') -Destination $dataAppDir -Recurse -Force

    $totalBytes = (Get-ChildItem -Path $dataDir -Recurse -File | Measure-Object -Property Length -Sum).Sum
    if ($null -eq $totalBytes) {
        $totalBytes = 0
    }
    $installedSize = [math]::Max(1, [int][math]::Ceiling($totalBytes / 1024))

    $controlLines = @(
        "Package: $AppId"
        "Version: $Version"
        "Section: misc"
        "Priority: optional"
        "Architecture: all"
        "Installed-Size: $installedSize"
        "Maintainer: $Maintainer"
        "Description: WordMonster for LG webOS TV"
        "webOS-Package-Format-Version: 2"
        "webOS-Packager-Version: 1.0.0"
    )
    $controlContent = ($controlLines -join "`n") + "`n"
    [System.IO.File]::WriteAllText((Join-Path $controlDir 'control'), $controlContent, $utf8NoBom)

    $debianBinaryPath = Join-Path $pkgStagePath 'debian-binary'
    [System.IO.File]::WriteAllText($debianBinaryPath, "2.0`n", [System.Text.Encoding]::ASCII)

    $controlTarPath = Join-Path $pkgStagePath 'control.tar.gz'
    $dataTarPath = Join-Path $pkgStagePath 'data.tar.gz'

    & tar -czf $controlTarPath --format gnutar --uid 0 --gid 0 --uname root --gname root -C $controlDir .
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }

    & tar -czf $dataTarPath --format gnutar --uid 0 --gid 0 --uname root --gname root -C $dataDir .
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }

    $ascii = [System.Text.Encoding]::ASCII
    $epoch = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $members = @(
        @{ Name = 'debian-binary'; Path = $debianBinaryPath }
        @{ Name = 'control.tar.gz'; Path = $controlTarPath }
        @{ Name = 'data.tar.gz'; Path = $dataTarPath }
    )

    $fs = [System.IO.File]::Open($outputIpkPath, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write)
    try {
        $magic = $ascii.GetBytes("!<arch>`n")
        $fs.Write($magic, 0, $magic.Length)

        foreach ($member in $members) {
            $data = [System.IO.File]::ReadAllBytes($member.Path)
            $header = ('{0,-16}{1,-12}{2,-6}{3,-6}{4,-8}{5,-10}' -f `
                $member.Name, $epoch, '0', '0', '100644', $data.Length) + [char]0x60 + "`n"
            $headerBytes = $ascii.GetBytes($header)
            if ($headerBytes.Length -ne 60) {
                throw "Invalid ar header length ($($headerBytes.Length)) for $($member.Name)"
            }
            $fs.Write($headerBytes, 0, $headerBytes.Length)
            $fs.Write($data, 0, $data.Length)
            if (($data.Length % 2) -ne 0) {
                $fs.WriteByte(0x0A)
            }
        }
    } finally {
        $fs.Dispose()
    }
}

Write-Output "Built: $OutputIpk"
