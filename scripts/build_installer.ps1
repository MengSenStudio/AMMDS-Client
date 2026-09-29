# AMMDS 客户端安装包一键生成脚本（Windows PowerShell）
#
# 用途：一次性完成客户端安装包的构建与归档，产物集中输出到 client/dist：
#   * Android：AMMDS-Android-<版本>.apk（单文件，可直接安装到手机）
#   * Windows：AMMDS-Windows-<版本>.zip（绿色安装包：可执行文件与 Flutter /
#     插件运行库共多个文件，必须整体打包成一个压缩包才能分发）
#
# 使用方式：
#   pwsh -File client/scripts/build_installer.ps1
#   pwsh -File client/scripts/build_installer.ps1 -Targets android
#   pwsh -File client/scripts/build_installer.ps1 -Clean
#
# 说明：
#   1. 版本号取自 pubspec.yaml 的 version 字段（1.0.0+1 → 1.0.0），
#      因此升级版本只需修改 pubspec.yaml，产物名会自动跟随；
#   2. 每次执行都会重建 dist 目录，避免新旧版本产物混在一起；
#   3. Android 端需要 Android SDK，Windows 端需要 Visual Studio 的
#      「使用 C++ 的桌面开发」工作负载。

[CmdletBinding()]
param(
    # 要构建的目标平台，可多选
    [ValidateSet('android', 'windows')]
    [string[]]$Targets = @('android', 'windows'),

    # 构建前执行 flutter clean（依赖变动或产物异常时建议开启）
    [switch]$Clean,

    # 跳过 flutter pub get
    [switch]$SkipPubGet
)

$ErrorActionPreference = 'Stop'

# client/ 根目录（脚本位于 client/scripts）
$clientRoot = Split-Path -Parent $PSScriptRoot
$distDir = Join-Path $clientRoot 'dist'
$pubspecPath = Join-Path $clientRoot 'pubspec.yaml'

function Assert-Command {
    param([string]$Name)
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "未找到命令 $Name：请先安装 Flutter SDK 并将其加入 PATH"
    }
}

function Get-AppVersion {
    if (-not (Test-Path $pubspecPath)) {
        throw "未找到 pubspec.yaml：$pubspecPath"
    }
    $match = Select-String -Path $pubspecPath -Pattern '^version:\s*(.+)$' |
        Select-Object -First 1
    if (-not $match) {
        throw 'pubspec.yaml 中缺少 version 字段'
    }
    # 1.0.0+1 → 1.0.0
    return ($match.Matches[0].Groups[1].Value.Trim() -split '\+')[0]
}

function Invoke-FlutterBuild {
    param([string[]]$FlutterArguments)
    Write-Host "> flutter $($FlutterArguments -join ' ')" -ForegroundColor Cyan
    & flutter @FlutterArguments
    if ($LASTEXITCODE -ne 0) {
        throw "flutter $($FlutterArguments -join ' ') 执行失败（退出码 $LASTEXITCODE）"
    }
}

function New-GreenInstallerZip {
    param([string]$SourceDir, [string]$DestinationZip)
    if (Test-Path $DestinationZip) {
        Remove-Item $DestinationZip -Force
    }
    # 只打包运行期文件：`flutter test -d windows` 等命令会在 Flutter 的暂存目录里
    # 留下调试用 kernel_blob.bin（约 90MB），release 构建会把它一并复制到产物目录，
    # 直接压缩会让绿色安装包体积翻三倍并夹带调试信息（release 运行并不需要它）。
    $staging = Join-Path ([System.IO.Path]::GetTempPath()) "ammds-win-pkg-$([System.Guid]::NewGuid().ToString('N'))"
    New-Item -ItemType Directory -Path $staging -Force | Out-Null
    try {
        Get-ChildItem $SourceDir -Recurse -File | Where-Object {
            $_.Name -ne 'kernel_blob.bin' -and $_.Extension -ne '.pdb'
        } | ForEach-Object {
            $relative = $_.FullName.Substring($SourceDir.Length).TrimStart('\', '/')
            $destination = Join-Path $staging $relative
            New-Item -ItemType Directory -Force -Path (Split-Path $destination) | Out-Null
            Copy-Item $_.FullName $destination -Force
        }
        # 只压缩目录内容：解压后即为可直接运行的绿色目录，不会多套一层父目录
        Compress-Archive -Path (Join-Path $staging '*') `
            -DestinationPath $DestinationZip -CompressionLevel Optimal
    }
    finally {
        Remove-Item $staging -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function Build-AndroidInstaller {
    param([string]$Version, [string]$OutputDir)
    Invoke-FlutterBuild -FlutterArguments @('build', 'apk', '--release')
    $apk = Join-Path $clientRoot 'build\app\outputs\flutter-apk\app-release.apk'
    if (-not (Test-Path $apk)) {
        throw "未找到 Android 构建产物：$apk"
    }
    $target = Join-Path $OutputDir "AMMDS-Android-$Version.apk"
    Copy-Item $apk $target -Force
    Write-Host "已生成 $target" -ForegroundColor Green
}

function Build-WindowsInstaller {
    param([string]$Version, [string]$OutputDir)
    $releaseDir = Join-Path $clientRoot 'build\windows\x64\runner\Release'
    # 先清空上一次的产物目录：`flutter test -d windows` 等命令会把调试产物
    # （如 data/flutter_assets/kernel_blob.bin，可达 90MB）写进同一个目录，
    # 不清空就会被打进绿色安装包，体积翻三倍还夹带调试信息。
    if (Test-Path $releaseDir) {
        Remove-Item $releaseDir -Recurse -Force
    }
    Invoke-FlutterBuild -FlutterArguments @('build', 'windows', '--release')
    if (-not (Test-Path $releaseDir)) {
        throw "未找到 Windows 构建产物目录：$releaseDir"
    }
    $target = Join-Path $OutputDir "AMMDS-Windows-$Version.zip"
    New-GreenInstallerZip -SourceDir $releaseDir -DestinationZip $target
    Write-Host "已生成 $target" -ForegroundColor Green
}

Assert-Command -Name 'flutter'
$version = Get-AppVersion
Write-Host "AMMDS 客户端版本：$version" -ForegroundColor Cyan

# 产物集中输出：先清空再重建，保证 dist 内只有本次生成的文件
if (Test-Path $distDir) {
    Remove-Item $distDir -Recurse -Force
}
New-Item -ItemType Directory -Path $distDir -Force | Out-Null

Push-Location $clientRoot
try {
    if ($Clean) {
        Invoke-FlutterBuild -FlutterArguments @('clean')
    }
    if (-not $SkipPubGet) {
        Invoke-FlutterBuild -FlutterArguments @('pub', 'get')
    }
    foreach ($target in $Targets) {
        switch ($target) {
            'android' { Build-AndroidInstaller -Version $version -OutputDir $distDir }
            'windows' { Build-WindowsInstaller -Version $version -OutputDir $distDir }
        }
    }
}
finally {
    Pop-Location
}

Write-Host ''
Write-Host "安装包目录：$distDir" -ForegroundColor Green
Get-ChildItem $distDir | ForEach-Object {
    '  {0}  ({1:N1} MB)' -f $_.Name, ($_.Length / 1MB)
}
