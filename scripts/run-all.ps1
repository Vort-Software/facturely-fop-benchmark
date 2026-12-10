# Runs every warm series of the published tables, one after another:
#   for 1, 4 and 8 conversions at a time: FOP default + FOP sys-fonts (once), then Facturely.XmlServer net8 and net10
#   with the workstation GC and with the server GC (DOTNET_gcServer=1).
# Each series: 1 warm-up round + $Rounds timed rounds over the whole file list, in a process of its own.
#   -List       : list of absolute .fo paths (make-list.ps1)
#   -Results    : output folder; series go to <Results>\fop, <Results>\wks and <Results>\srv
#   -FopHome    : the "fop" folder of fop-2.10-bin.zip
#   -Work       : folder build.ps1 wrote to (fopclasses, xsbench\net8.0, xsbench\net10.0)
#   -Java       : java of a Java 21 runtime (default: java on PATH)
# Environment:
#   XP_LICENSE_KEY : Facturely licence key. Without it the library runs in evaluation mode (page images of the first 3 pages - timings not comparable).
#   XS_FONTS       : font folder for Facturely.XmlServer (default C:\Windows\Fonts).
param([string]$List = (Join-Path (Split-Path $PSScriptRoot -Parent) 'work\list.txt'),
      [string]$Results = (Join-Path (Split-Path $PSScriptRoot -Parent) 'work\results'),
      [string]$FopHome = (Join-Path (Split-Path $PSScriptRoot -Parent) 'downloads\fop-2.10\fop'),
      [string]$Work = (Join-Path (Split-Path $PSScriptRoot -Parent) 'work'),
      [string]$Java = 'java',
      [int[]]$Par = @(1, 4, 8),
      [string[]]$Gc = @('wks', 'srv'),
      [int]$Rounds = 15,
      [switch]$NoFop)
$ErrorActionPreference = 'Stop'
$S = $PSScriptRoot
if (-not $env:XP_LICENSE_KEY) { Write-Warning 'XP_LICENSE_KEY is not set: Facturely.XmlServer runs in evaluation mode: the output is page images of the first 3 pages, the timings are not comparable.' }
$benches = "xmlserver-net8=$Work\xsbench\net8.0\XsBench.exe,xmlserver-net10=$Work\xsbench\net10.0\XsBench.exe"
$common = @{ List = $List; FopHome = $FopHome; FopClasses = "$Work\fopclasses"; Java = $Java; Rounds = $Rounds }
foreach ($p in $Par) {
    if (-not $NoFop) {
        Remove-Item Env:DOTNET_gcServer -ErrorAction SilentlyContinue
        & "$S\run-xs.ps1" @common -Results "$Results\fop" -XsBenches 'none=none' -Parallel $p -FopOnly | Out-Null
    }
    foreach ($g in $Gc) {
        if ($g -eq 'srv') { $env:DOTNET_gcServer = '1' } else { Remove-Item Env:DOTNET_gcServer -ErrorAction SilentlyContinue }
        & "$S\run-xs.ps1" @common -Results "$Results\$g" -XsBenches $benches -Parallel $p -NoFop | Out-Null
    }
}
Remove-Item Env:DOTNET_gcServer -ErrorAction SilentlyContinue
'done'
