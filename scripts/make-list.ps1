# Writes the absolute-path list the benchmark scripts take, from data\fileset.txt (paths relative to the "fop" folder
# of the unpacked fop-2.10-bin.zip). advanced/cid-fonts.fo is not in the file set (FOP 2.10 refuses its DOCTYPE).
#   powershell -File scripts\make-list.ps1 [-FopHome downloads\fop-2.10\fop] [-FileSet data\fileset.txt] [-Out work\list.txt]
param([string]$FopHome = (Join-Path (Split-Path $PSScriptRoot -Parent) 'downloads\fop-2.10\fop'),
      [string]$FileSet = (Join-Path (Split-Path $PSScriptRoot -Parent) 'data\fileset.txt'),
      [string]$Out = (Join-Path (Split-Path $PSScriptRoot -Parent) 'work\list.txt'))
$ErrorActionPreference = 'Stop'
$FopHome = (Resolve-Path $FopHome).Path
New-Item -ItemType Directory -Force (Split-Path $Out -Parent) | Out-Null
$files = Get-Content $FileSet | Where-Object { $_.Trim() } | ForEach-Object { Join-Path $FopHome ($_.Trim() -replace '/', '\') }
foreach ($f in $files) { if (-not (Test-Path $f)) { throw "missing input: $f" } }
$files | Out-File $Out -Encoding ascii
Write-Host "$($files.Count) files -> $Out"
