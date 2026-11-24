# Facturely.XmlServer vs FOP, warm in-process: FOP default, FOP sys-fonts and every XsBench build given, one after another;
# 1 warm-up round + $Rounds timed rounds each (the tables use rounds 6-10: .NET tiered JIT and FOP's JIT need a few rounds).
#   -XsBenches  label=path\XsBench.exe,label=path\XsBench.exe,...   (e.g. xmlserver-net8=work\xsbench\net8.0\XsBench.exe)
#   -Parallel   1 = sequential; N = N conversions at a time (throughput)
#   $env:XP_LICENSE_KEY - licence key; $env:XS_FONTS - font folder of XmlServer
param([Parameter(Mandatory=$true)][string]$List,
      [Parameter(Mandatory=$true)][string]$Results,
      [Parameter(Mandatory=$true)][string]$FopHome,
      [Parameter(Mandatory=$true)][string]$FopClasses,
      [Parameter(Mandatory=$true)][string]$XsBenches,
      [string]$Java = 'java',
      [int]$Rounds = 10,
      [int]$Parallel = 1,
      [switch]$NoFop,
      [switch]$FopOnly)   # only the two FOP series
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'common.ps1')
New-Item -ItemType Directory -Force $Results | Out-Null
$sfx = if ($Parallel -gt 1) { "-p$Parallel" } else { '' }
$cp = "$FopClasses;$FopHome\build\*;$FopHome\lib\*"
$runs = @()
if (-not $NoFop) {
    $runs += ,@('fop', '')
    $runs += ,@('fop-sysfonts', (Join-Path $PSScriptRoot 'fop-sysfonts.xconf'))
}
if (-not $FopOnly) { foreach ($x in $XsBenches.Split(',')) { $p = $x.Split('=', 2); $runs += ,@($p[0], $p[1]) } }
foreach ($r in $runs) {
    $label = $r[0]
    $load = Wait-LowLoad
    Write-Host ("$label$sfx  cpu load before: {0:F1}%" -f $load)
    $csv = "$Results\xs-$label$sfx.csv"
    if ($label -like 'fop*') {
        $al = @('-cp', $cp, 'FopBench', $List, "$Results\out-$label$sfx", 1, $Rounds, $csv)
        if ($r[1]) { $al += $r[1] }
        if ($Parallel -gt 1) { $al += @('-parallel', $Parallel); if ($r[1]) { $al += '-perthread' } }   # with a config file: factories per worker (see FopBench.java)
        $res = Invoke-Timed $Java $al (Split-Path $List -Parent)
    } else {
        $res = Invoke-Timed $r[1] @($List, "$Results\out-$label$sfx", 1, $Rounds, $csv, $label, $Parallel) (Split-Path $r[1] -Parent)
    }
    ($res.Out + "`r`n" + $res.Err + ("`r`nload_before={0:F1} exit={1}" -f $load, $res.Exit)) | Out-File "$Results\xs-$label$sfx.log" -Encoding utf8
    Write-Host $res.Out
}
'done'
