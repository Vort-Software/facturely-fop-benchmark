# Quiet-machine runs of 2026-11-28 (Facturely.XmlServer 1.0.1-rc.5) and 2026-12-11 (1.0.1 from nuget.org) vs Apache FOP 2.10.
# Warm in-process (XsBench / FopBench, 1 warm-up + $Rounds rounds) and cold CLI (one process per file), $Reps repetitions,
# interleaved: rep 1 of every scenario, then rep 2, ... Before every block the machine must be quiet (Assert-Quiet).
#   XmlServer GC modes: wks = workstation GC (console default); srv = server GC + DATAS (DOTNET_gcServer=1,
#   DOTNET_GCDynamicAdaptationMode=1; the recommended host setting, as in the package samples).
param([Parameter(Mandatory=$true)][string]$List,
      [Parameter(Mandatory=$true)][string]$Results,
      [Parameter(Mandatory=$true)][string]$FopHome,
      [Parameter(Mandatory=$true)][string]$FopClasses,
      [Parameter(Mandatory=$true)][string]$Java,
      [Parameter(Mandatory=$true)][string]$Xs8,      # XsBench.exe built against lib\net8.0 of the package
      [Parameter(Mandatory=$true)][string]$Xs10,     # XsBench.exe built against lib\net10.0
      [string]$XpExe = '',                            # optional: engine CLI XP.exe (same commit) for the cold series / byte check
      [int]$Reps = 3,
      [int]$Rounds = 15,
      [int[]]$Par = @(1, 4, 8),
      [switch]$NoWarm,
      [switch]$NoCold)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'common.ps1')
New-Item -ItemType Directory -Force $Results | Out-Null
$QuietLog = "$Results\quiet.log"
$sysconf = Join-Path $PSScriptRoot 'fop-sysfonts.xconf'
$cpWarm = "$FopClasses;$FopHome\build\*;$FopHome\lib\*"
$cpCold = ((Get-ChildItem "$FopHome\build\*.jar") + (Get-ChildItem "$FopHome\lib\*.jar") | ForEach-Object { $_.FullName }) -join ';'
$heavy = 'BaselineBatch|^XP\.exe$|WINWORD|POWERPNT|EXCEL|testhost|vstest|MSBuild|VBCSCompiler|PdfRender|Pdf2'

function Write-Q([string]$s) { $line = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '  ' + $s; Write-Host $line; $line | Out-File $QuietLog -Append -Encoding utf8 }

# Quiet machine: no heavy foreign processes (suite / chain / Word / dotnet test / builds), CPU over 30 s on average < 10 %.
# Otherwise wait 60 s and check again (logged).
function Assert-Quiet([string]$Block) {
    $me = $PID
    while ($true) {
        $procs = @(Get-CimInstance Win32_Process | Where-Object {
            ($_.Name -match $heavy) -or ($_.Name -eq 'dotnet.exe' -and $_.CommandLine -match ' test|build|msbuild|vstest') -or
            ($_.Name -eq 'java.exe') -or ($_.Name -eq 'XsBench.exe') })
        $c = Get-Counter '\Processor(_Total)\% Processor Time' -SampleInterval 1 -MaxSamples 30
        $v = $c.CounterSamples | ForEach-Object { $_.CookedValue }
        $avg = ($v | Measure-Object -Average).Average; $max = ($v | Measure-Object -Maximum).Maximum
        $pl = ($procs | ForEach-Object { "$($_.Name)#$($_.ProcessId)" }) -join ' '
        if ($procs.Count -eq 0 -and $avg -lt 10) {
            Write-Q ("QUIET  {0,-28} cpu avg {1:F1}% max {2:F1}% over 30 s; heavy processes: none" -f $Block, $avg, $max)
            return $avg
        }
        Write-Q ("BUSY   {0,-28} cpu avg {1:F1}% max {2:F1}%; heavy: {3} - pause 60 s" -f $Block, $avg, $max, $(if ($pl) { $pl } else { 'none' }))
        $top = Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 | ForEach-Object { "$($_.Name)#$($_.Id)" }
        Write-Q ("       top cumulative CPU: " + ($top -join ' '))
        Start-Sleep -Seconds 60
    }
}

function Set-Gc([string]$g) {
    Remove-Item Env:DOTNET_gcServer, Env:DOTNET_GCDynamicAdaptationMode -ErrorAction SilentlyContinue
    if ($g -eq 'srv') { $env:DOTNET_gcServer = '1'; $env:DOTNET_GCDynamicAdaptationMode = '1' }
}

$warmSeries = @('fop', 'fop-sysfonts', 'xs-net8-wks', 'xs-net8-srv', 'xs-net10-wks', 'xs-net10-srv')
if (-not $NoWarm) {
    for ($rep = 1; $rep -le $Reps; $rep++) {
        foreach ($p in $Par) {
            $load = Assert-Quiet "warm rep$rep p$p"
            foreach ($s in $warmSeries) {
                $tag = "$s-p$p-r$rep"
                $csv = "$Results\warm\$tag.csv"; $out = "$Results\warm\out-$s-p$p"
                New-Item -ItemType Directory -Force "$Results\warm" | Out-Null
                Set-Gc ''
                if ($s -like 'fop*') {
                    $al = @('-cp', $cpWarm, 'FopBench', $List, $out, 1, $Rounds, $csv)
                    if ($s -eq 'fop-sysfonts') { $al += $sysconf }
                    if ($p -gt 1) { $al += @('-parallel', $p); if ($s -eq 'fop-sysfonts') { $al += '-perthread' } }
                    $res = Invoke-Timed $Java $al (Split-Path $List -Parent)
                } else {
                    $exe = if ($s -like 'xs-net8-*') { $Xs8 } else { $Xs10 }
                    Set-Gc ($s.Split('-')[-1])
                    $res = Invoke-Timed $exe @($List, $out, 1, $Rounds, $csv, $s, $p) (Split-Path $exe -Parent)
                    Set-Gc ''
                }
                ($res.Out + "`r`n" + $res.Err + ("`r`nquiet_avg_before_block={0:F1} exit={1}" -f $load, $res.Exit)) | Out-File "$Results\warm\$tag.log" -Encoding utf8
                $last = ($res.Out -split "`n" | Where-Object { $_ -match 'wall|total' } | Select-Object -Last 1)
                Write-Host ("{0,-26} exit {1}  {2}" -f $tag, $res.Exit, $last)
            }
        }
    }
}

if (-not $NoCold) {
    $files = Get-Content $List | Where-Object { $_.Trim() }
    $coldEng = @('fop', 'fop-sysfonts', 'xs-net10-srv', 'xs-net10-wks', 'xs-net8-srv')
    if ($XpExe) { $coldEng += 'xp' }
    $ccsv = "$Results\cold.csv"
    if (-not (Test-Path $ccsv)) { 'engine,mode,round,file,ms,ok,exit,cpuload' | Out-File $ccsv -Encoding ascii }
    $tmp = "$Results\cold\tmp"; New-Item -ItemType Directory -Force $tmp | Out-Null
    for ($rep = 1; $rep -le $Reps; $rep++) {
        $load = Assert-Quiet "cold rep$rep"
        foreach ($f in $files) {
            $dir = Split-Path $f -Parent
            $base = (Split-Path $dir -Leaf) + '_' + [IO.Path]::GetFileNameWithoutExtension($f)
            $one = "$tmp\$base.txt"; if (-not (Test-Path $one)) { $f | Out-File $one -Encoding ascii }
            foreach ($e in $coldEng) {
                $od = "$Results\cold\$e"; New-Item -ItemType Directory -Force $od | Out-Null
                $out = "$od\$base.pdf"
                Set-Gc ''
                if ($e -like 'fop*') {
                    $al = @("-Denv.windir=$env:WINDIR", '-cp', $cpCold, 'org.apache.fop.cli.Main')
                    if ($e -eq 'fop-sysfonts') { $al += @('-c', $sysconf) }
                    $al += @('-fo', $f, '-pdf', $out)
                    $res = Invoke-Timed $Java $al $dir
                } elseif ($e -eq 'xp') {
                    $res = Invoke-Timed $XpExe @($f, $out) $dir
                } else {
                    # XsBench as a one-shot CLI: one file, no warm-up, one round (process start + JIT + service + conversion + write)
                    $exe = if ($e -like 'xs-net8-*') { $Xs8 } else { $Xs10 }
                    Set-Gc ($e.Split('-')[-1])
                    $res = Invoke-Timed $exe @($one, $od, 0, 1, "$tmp\$e.csv", $e, 1) $dir
                    Set-Gc ''
                    $xo = "$od\$((Split-Path $dir -Leaf))_$([IO.Path]::GetFileNameWithoutExtension($f)).pdf"
                    $out = $xo
                }
                $ok = [int]($res.Exit -eq 0 -and (Test-Path $out) -and (Get-Item $out).Length -gt 0)
                ('{0},cold,{1},{2},{3:F3},{4},{5},{6:F1}' -f $e, $rep, ((Split-Path $dir -Leaf) + '/' + (Split-Path $f -Leaf)), $res.Ms, $ok, $res.Exit, $load) | Out-File $ccsv -Append -Encoding ascii
            }
        }
        Write-Host "cold rep $rep done"
    }
}
Set-Gc ''
Write-Q 'ALL DONE'
