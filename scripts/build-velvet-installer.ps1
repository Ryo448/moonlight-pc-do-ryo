param (
    [Parameter(Mandatory)]
    [string]$BuildDirectory,
    [Parameter(Mandatory)]
    [string]$QtBinDirectory,
    [Parameter(Mandatory)]
    [string]$VCRuntimeDirectory,
    [string]$OutputDirectory = (Join-Path $PSScriptRoot '../build/velvet-installer'),
    [switch]$SuppressValidation
)

$ErrorActionPreference = 'Stop'
$sourceDirectory = Split-Path -Parent $PSScriptRoot
$clientBuild = (Resolve-Path -LiteralPath $BuildDirectory).Path
$qtBin = (Resolve-Path -LiteralPath $QtBinDirectory).Path
$vcRuntime = (Resolve-Path -LiteralPath $VCRuntimeDirectory).Path
$output = (New-Item -ItemType Directory -Path $OutputDirectory -Force).FullName
$work = (New-Item -ItemType Directory -Path (Join-Path $output ([guid]::NewGuid().ToString()))).FullName
$deploy = (New-Item -ItemType Directory -Path (Join-Path $work 'payload')).FullName
$msiOutput = Join-Path $work 'msi'
$bundleOutput = Join-Path $work 'bundle'
$client = Join-Path $clientBuild 'app/release/Moonlight.exe'
$nativeDlls = Join-Path $sourceDirectory 'libs/windows/lib/x64'
$version = (Get-Content -LiteralPath (Join-Path $sourceDirectory 'app/version.txt') -Raw).Trim()

foreach ($file in $client, (Join-Path $qtBin 'windeployqt.exe'), (Join-Path $vcRuntime 'vcruntime140.dll')) {
    if (!(Test-Path -LiteralPath $file -PathType Leaf)) {
        throw "Required build file is missing: $file"
    }
}
if ([Diagnostics.FileVersionInfo]::GetVersionInfo($client).ProductVersion -notin $version, "$version.0") {
    throw "Rebuild Moonlight.exe at version $version before creating the installer."
}

& (Join-Path $qtBin 'windeployqt.exe') --release --dir $deploy --qmldir (Join-Path $sourceDirectory 'app/gui') --no-opengl-sw --no-sql --no-system-d3d-compiler --no-system-dxc-compiler --skip-plugin-types qmltooling,generic --no-ffmpeg --force-openssl --no-compiler-runtime --verbose 0 $client
if ($LASTEXITCODE -ne 0) {
    throw "windeployqt failed with exit code $LASTEXITCODE."
}
Get-ChildItem -LiteralPath $nativeDlls -Filter '*.dll' -File | Copy-Item -Destination $deploy
Get-ChildItem -LiteralPath $vcRuntime -Filter '*.dll' -File | Copy-Item -Destination $deploy
Copy-Item -LiteralPath (Join-Path $clientBuild 'AntiHooking/release/AntiHooking.dll') -Destination $deploy
Copy-Item -LiteralPath (Join-Path $sourceDirectory 'app/SDL_GameControllerDB/gamecontrollerdb.txt') -Destination $deploy
Copy-Item -LiteralPath (Join-Path $sourceDirectory 'LICENSE') -Destination (Join-Path $deploy 'LICENSE.txt')

# Use application-local VC runtime DLLs so the x64 installer can run offline.
$savedNugetPackages = $env:NUGET_PACKAGES
try {
    $env:NUGET_PACKAGES = Join-Path $output 'nuget'
    $msiArgs = @(
        'msbuild'
        (Join-Path $sourceDirectory 'wix/Moonlight/Moonlight.wixproj')
        '/restore'
        '/nologo'
        '/v:minimal'
        '/p:Configuration=release'
        '/p:Platform=x64'
        "/p:DEPLOY_FOLDER=$deploy"
        "/p:BUILD_FOLDER=$clientBuild"
        "/p:OutputPath=$msiOutput\"
        "/p:IntermediateOutputPath=$msiOutput\"
        "/p:MSBuildProjectExtensionsPath=$msiOutput\obj\"
    )
    if ($SuppressValidation) {
        $msiArgs += '/p:SuppressValidation=true'
    }
    & dotnet @msiArgs
    if ($LASTEXITCODE -ne 0) {
        throw "WiX MSI build failed with exit code $LASTEXITCODE."
    }

    $msi = Join-Path $msiOutput 'Moonlight.msi'
    & dotnet msbuild (Join-Path $sourceDirectory 'wix/MoonlightSetup/MoonlightSetup.wixproj') /restore /nologo /v:minimal /p:Configuration=release /p:Platform=x86 "/p:VelvetX64Msi=$msi" "/p:INSTALLER_FOLDER=$bundleOutput" "/p:BUILD_FOLDER=$bundleOutput" "/p:MSBuildProjectExtensionsPath=$bundleOutput\obj\"
    if ($LASTEXITCODE -ne 0) {
        throw "WiX bundle build failed with exit code $LASTEXITCODE."
    }
}
finally {
    $env:NUGET_PACKAGES = $savedNugetPackages
}

$installer = Join-Path $output "MoonlightVelvetSetup-$version-x64.exe"
Copy-Item -LiteralPath (Join-Path $bundleOutput 'MoonlightSetup.exe') -Destination $installer
Get-Item -LiteralPath $installer
