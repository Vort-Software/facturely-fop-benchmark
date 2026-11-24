# Builds both warm harnesses.
#   -XsDll      : Facturely.XmlServer.dll to benchmark (from the package: lib\net8.0 and lib\net10.0; or a build from source).
#                 Pass -XsDll8 / -XsDll10 to use a different DLL per target framework; -XsDll sets both.
#   -FopHome    : the "fop" folder of the unpacked fop-2.10-bin.zip (contains build\ and lib\), see get-fop.ps1.
#   -Javac      : javac of any JDK >= 11 (the harness is compiled for Java 8 bytecode). Default: javac on PATH.
#   -Work       : output folder (default work\ in the repository); FopBench.class goes to <Work>\fopclasses,
#                 XsBench to <Work>\xsbench\net8.0 and <Work>\xsbench\net10.0.
param([string]$XsDll = '',
      [string]$XsDll8 = '',
      [string]$XsDll10 = '',
      [string]$FopHome = (Join-Path (Split-Path $PSScriptRoot -Parent) 'downloads\fop-2.10\fop'),
      [string]$Javac = 'javac',
      [string]$Work = (Join-Path (Split-Path $PSScriptRoot -Parent) 'work'))
$ErrorActionPreference = 'Stop'
if (-not $XsDll8) { $XsDll8 = $XsDll }
if (-not $XsDll10) { $XsDll10 = $XsDll }
if (-not $XsDll8 -or -not $XsDll10) { throw 'pass -XsDll (or -XsDll8 and -XsDll10): path to Facturely.XmlServer.dll' }
$classes = Join-Path $Work 'fopclasses'
New-Item -ItemType Directory -Force $classes | Out-Null
& $Javac --release 8 -nowarn -cp "$FopHome\build\*;$FopHome\lib\*" -d $classes (Join-Path $PSScriptRoot 'FopBench.java')
if (-not (Test-Path "$classes\FopBench.class")) { throw 'FopBench.class not built' }
$proj = Join-Path $PSScriptRoot 'XsBench\XsBench.csproj'
foreach ($t in @(@('net8.0', $XsDll8), @('net10.0', $XsDll10))) {
    $out = Join-Path $Work "xsbench\$($t[0])"
    & dotnet build $proj -c Release -f $t[0] "-p:XsDll=$((Resolve-Path $t[1]).Path)" -o $out --nologo
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path "$out\XsBench.exe")) { throw "XsBench $($t[0]) not built" }
}
'built'
