# Downloads Apache FOP 2.10 (binary distribution) from the Apache archive, verifies its published SHA-512 and unpacks it.
# Apache FOP and its examples are licensed under the Apache License 2.0; they are not part of this repository.
#   powershell -ExecutionPolicy Bypass -File scripts\get-fop.ps1 [-Dest downloads]
# Result: <Dest>\fop-2.10\fop (contains build\, lib\ and examples\fo\) - this folder is the -FopHome of the other scripts.
param([string]$Dest = (Join-Path (Split-Path $PSScriptRoot -Parent) 'downloads'))
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$base = 'https://archive.apache.org/dist/xmlgraphics/fop/binaries'
$zip = Join-Path $Dest 'fop-2.10-bin.zip'
New-Item -ItemType Directory -Force $Dest | Out-Null
if (-not (Test-Path $zip)) { Invoke-WebRequest "$base/fop-2.10-bin.zip" -OutFile $zip -UseBasicParsing }
Invoke-WebRequest "$base/fop-2.10-bin.zip.sha512" -OutFile "$zip.sha512" -UseBasicParsing
$expected = ((Get-Content "$zip.sha512" -Raw).Trim() -split '\s+')[0].ToLowerInvariant()
$actual = (Get-FileHash $zip -Algorithm SHA512).Hash.ToLowerInvariant()
if ($expected -ne $actual) { throw "SHA-512 mismatch for $zip`n expected $expected`n actual   $actual" }
Write-Host "SHA-512 OK: $actual"
# The value used for the published runs:
# cb79831948bbc8d637a76cefc3e626b8e3b3b2c0eae48c641f3cf55a777d6fc904021b777ac96787c94d30756483a83f152fb6950f0c4b954dd4654b57027baa
if (-not (Test-Path (Join-Path $Dest 'fop-2.10\fop\build'))) { Expand-Archive $zip -DestinationPath $Dest -Force }
$home2 = Join-Path $Dest 'fop-2.10\fop'
if (-not (Test-Path "$home2\examples\fo")) { throw "unexpected archive layout: $home2\examples\fo not found" }
Write-Host "FopHome: $home2"
