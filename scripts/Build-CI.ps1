[CmdletBinding()]
param(
    [Parameter(Position = 0, Mandatory)][ValidateSet('ARM', 'x86', 'x64')][string]$Architecture,
    [Parameter(Position = 1, Mandatory)][ValidateSet('Debug', 'Release')][string]$Configuration,
    [Parameter(Position = 2, Mandatory)][string]$MSBuild,
    [Parameter(Position = 3, Mandatory)][string]$TargetSdk
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$projectDir = Join-Path $root 'src/Petrichor.App'
$sourceProject = Join-Path $projectDir 'Petrichor.App.csproj'
$temporaryProject = Join-Path $projectDir '.Petrichor.CI.csproj'

# Newer hosted UAP SDKs already provide the Windows metadata reference. Keeping the
# historical explicit Reference makes the XAML compiler see Windows.winmd twice.
$source = Get-Content -LiteralPath $sourceProject -Raw
$overlay = [regex]::Replace($source, '<Reference\s+Include="Windows">.*?</Reference>', '', [Text.RegularExpressions.RegexOptions]::Singleline)
if ($overlay -eq $source) { throw 'Explicit Windows Reference was not found in the project.' }
[IO.File]::WriteAllText($temporaryProject, $overlay, [Text.UTF8Encoding]::new($false))

try {
    $options = @(
        $temporaryProject, '/restore', '/t:Build', '/nologo', '/nr:false', '/v:minimal', '/m:1',
        "/p:Configuration=$Configuration",
        "/p:Platform=$Architecture",
        "/p:TargetPlatformVersion=$TargetSdk",
        '/p:UseDotNetNativeToolchain=true',
        '/p:AppxPackageSigningEnabled=false',
        '/p:GenerateAppxPackageOnBuild=true',
        '/p:AppxBundle=Never'
    )
    & $MSBuild @options
    if ($LASTEXITCODE -ne 0) { throw "Build failed for $Architecture" }

    Get-ChildItem -LiteralPath (Join-Path $projectDir 'AppPackages') -Directory -Filter '.Petrichor.CI_*' |
        ForEach-Object {
            $name = $_.Name -replace '^\.Petrichor\.CI_', 'Petrichor.App_'
            Move-Item -LiteralPath $_.FullName -Destination (Join-Path $_.Parent.FullName $name)
        }
    Get-ChildItem -LiteralPath (Join-Path $projectDir 'AppPackages') -Recurse -File -Filter '.Petrichor.CI_*.appx' |
        ForEach-Object {
            $name = $_.Name -replace '^\.Petrichor\.CI_', 'Petrichor.App_'
            Move-Item -LiteralPath $_.FullName -Destination (Join-Path $_.DirectoryName $name)
        }
    Write-Host "Petrichor CI built $Architecture with UAP SDK $TargetSdk using a temporary reference overlay."
} finally {
    Remove-Item -LiteralPath $temporaryProject -Force -ErrorAction SilentlyContinue
}
