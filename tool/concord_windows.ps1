<#
.SYNOPSIS
Builds the portable Windows Concord development bundle.
.DESCRIPTION
Initialize the pinned submodules and run flutter pub get before building.
Use native PowerShell and Flutter 3.50.1 for the same architecture. Have the
Flutter Windows and test artifacts, Rust toolchains and Cargo dependencies
cached, with Visual Studio C++ tools, CMake and LLVM on the host. Upstream
also requires NASM on x64, or clang-cl and Ninja on ARM64.
.PARAMETER SmokeTest
Exercise the packaged Concord executable against loopback-only fixtures.
.PARAMETER Target
The Dart entry point, which CMake takes only under the name main_concord.dart.
.EXAMPLE
.\tool\concord_windows.ps1 -SmokeTest
#>
[CmdletBinding()]
param(
    [switch]$SmokeTest,
    [switch]$Release,
    [string]$Target = 'lib/main_concord.dart',
    [string]$BuildName,
    [string]$BuildNumber
)

$ErrorActionPreference = 'Stop'

function Invoke-Checked([string]$Program, [string[]]$Arguments) {
    & $Program @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "$Program exited with code $LASTEXITCODE."
    }
}

switch ($env:PROCESSOR_ARCHITECTURE) {
    'AMD64' { $arch = 'x64'; $triple = 'x86_64-pc-windows-msvc' }
    'ARM64' { $arch = 'arm64'; $triple = 'aarch64-pc-windows-msvc' }
    default { throw 'Run this script with native PowerShell on x64 or ARM64 Windows.' }
}

foreach ($program in @('git', 'rustup', 'flutter')) {
    if (-not (Get-Command $program -ErrorAction SilentlyContinue)) {
        throw "$program is required on PATH."
    }
}

$root = Split-Path -Parent $PSScriptRoot
$concord = Join-Path $root 'concord'
$concordTarget = Join-Path $concord 'target'
$buildDir = if ($Release) { 'build/concord-release' } else { 'build/concord-dev' }
$configuration = if ($Release) { 'Release' } else { 'Debug' }
$exe = Join-Path $concordTarget "$triple/$($configuration.ToLowerInvariant())/concord.exe"
$helperTarget = Join-Path $root 'build/concord-helper'
$helper = Join-Path $helperTarget "$triple/$($configuration.ToLowerInvariant())/helper.exe"
$bundle = Join-Path $root "$buildDir/windows/$arch/concord/runner/$configuration"
$packagedExe = Join-Path $bundle 'concord.exe'
$pubspec = Join-Path $root 'pubspec.yaml'
$previousAppData = $env:APPDATA
$previousExe = $env:MYNTRA_CONCORD_EXE
$previousHelper = $env:MYNTRA_CONCORD_HELPER
$previousCoreName = $env:CORE_NAME
$previousCoreHash = $env:CORE_SHA256
$previousOffline = $env:CARGO_NET_OFFLINE

Push-Location $root
try {
    $submodule = Invoke-Checked git @('submodule', 'status', '--', 'concord')
    if ($submodule -notmatch '^ [0-9a-f]+ concord(?: |$)') {
        throw 'Initialize Concord at the commit pinned by this checkout: git submodule update --init concord'
    }

    if (-not $Release) { $env:CARGO_NET_OFFLINE = 'true' }
    Push-Location $concord
    try {
        $cargoArgs = @('run', '1.100.0', 'cargo', 'build', '--locked',
            '-p', 'concord-desktop', '--target', $triple, '--target-dir', $concordTarget)
        if ($Release) { $cargoArgs += '--release' }
        Invoke-Checked rustup $cargoArgs
    } finally {
        Pop-Location
    }

    # The service only runs the Core this Helper was built beside.
    $env:CORE_NAME = 'concord.exe'
    $env:CORE_SHA256 = (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash.ToLowerInvariant()
    $helperArgs = @('run', '1.100.0', 'cargo', 'build', '--locked',
        '--manifest-path', 'services/helper/Cargo.toml', '--features', 'windows-service',
        '--target', $triple, '--target-dir', $helperTarget)
    if ($Release) { $helperArgs += '--release' }
    Invoke-Checked rustup $helperArgs

    $original = [IO.File]::ReadAllBytes($pubspec)
    $pubspecText = [IO.File]::ReadAllText($pubspec)
    $setupDefine = [regex]'(?m)^(    setup:\r?\n      build_assets: )(true|false)(\r?$)'
    if ($setupDefine.Matches($pubspecText).Count -ne 1) {
        throw 'Cannot find the setup build_assets switch in pubspec.yaml.'
    }
    $concordPubspec = $setupDefine.Replace($pubspecText, '${1}false${3}', 1)
    $overrideSetup = $concordPubspec -cne $pubspecText
    try {
        if ($overrideSetup) {
            [IO.File]::WriteAllText($pubspec, $concordPubspec)
        }
        # Flutter's Windows architecture migration deletes its build directory's sibling runner.
        $env:APPDATA = Join-Path $root "$buildDir/flutter-config"
        New-Item -ItemType Directory -Path $env:APPDATA -Force | Out-Null
        Invoke-Checked flutter @('--suppress-analytics', '--no-version-check', 'config',
            "--build-dir=$buildDir")
        $env:MYNTRA_CONCORD_EXE = $exe
        $env:MYNTRA_CONCORD_HELPER = $helper
        $flutterArgs = @('--suppress-analytics', '--no-version-check', 'build', 'windows',
            '--no-pub', '--flavor=concord', "--target=$Target")
        if ($Release) {
            $flutterArgs += @('--release', '--dart-define-from-file=env.json',
                "--build-name=$BuildName", "--build-number=$BuildNumber")
        } else {
            $flutterArgs += @('--debug', '--dart-define=SAFE_MODE=true')
        }
        Invoke-Checked flutter $flutterArgs

        $runner = if ($Release) { 'Myntra Concord.exe' } else { 'Myntra.exe' }
        $dartCode = if ($Release) { 'data/app.so' } else { 'data/flutter_assets/kernel_blob.bin' }
        foreach ($file in @($runner, 'concord.exe', 'MyntraConcordHelper.exe',
                'flutter_windows.dll', 'rust_api.dll',
                'data/icudtl.dat', 'geodata/cn_domain.mrs', 'geodata/cn_ip.mrs', $dartCode)) {
            if (-not (Test-Path -LiteralPath (Join-Path $bundle $file) -PathType Leaf)) {
                throw "Missing from the Concord bundle: $file"
            }
        }
        foreach ($file in @('MyntraCore.exe', 'MyntraHelperService.exe', 'libcronet.dll',
                'manifest.json', 'EnableLoopback.exe')) {
            if (Test-Path -LiteralPath (Join-Path $bundle $file)) {
                throw "Unexpected legacy artifact in the Concord bundle: $file"
            }
        }
        if ((Get-FileHash -LiteralPath $exe).Hash -ne (Get-FileHash -LiteralPath $packagedExe).Hash) {
            throw 'The packaged executable does not match the pinned Concord build.'
        }
        if ($SmokeTest) {
            Invoke-Checked flutter @('--suppress-analytics', '--no-version-check', 'test', '--no-pub',
                '--dart-define=SAFE_MODE=true', "--dart-define=CONCORD_CORE=$packagedExe",
                'tool/concord_smoke_test.dart')
        }
    } finally {
        if ($overrideSetup) {
            if ([IO.File]::ReadAllText($pubspec) -cne $concordPubspec) {
                throw 'pubspec.yaml changed during the build. Restore the setup build_assets setting manually.'
            }
            [IO.File]::WriteAllBytes($pubspec, $original)
        }
    }

    if ($Release) { return }
    $dist = Join-Path $root 'dist'
    New-Item -ItemType Directory -Path $dist -Force | Out-Null
    $archive = Join-Path $dist "Myntra-Concord-Windows-$arch-dev.zip"
    Compress-Archive -Path (Join-Path $bundle '*') -DestinationPath $archive -Force
    Write-Output "Bundle: $bundle"
    Write-Output "Archive: $archive"
} finally {
    $env:APPDATA = $previousAppData
    $env:MYNTRA_CONCORD_EXE = $previousExe
    $env:MYNTRA_CONCORD_HELPER = $previousHelper
    $env:CORE_NAME = $previousCoreName
    $env:CORE_SHA256 = $previousCoreHash
    $env:CARGO_NET_OFFLINE = $previousOffline
    Pop-Location
}
