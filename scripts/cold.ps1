# Cold command-line benchmark (secondary table): one new process per conversion, wall clock from process start to exit,
# including JVM / .NET start-up, class loading / JIT and font set-up.
#   FOP      : java -cp <the jars fop.bat puts on the classpath> org.apache.fop.cli.Main [-c conf] -fo in.fo -pdf out.pdf
#              (what fop.bat runs, without the cmd.exe wrapper); "fop-default" without a configuration file,
#              "fop-sysfonts" with fop-sysfonts.xconf
#   Facturely: any command-line converter, -CliExe with -CliArgs, where {in} and {out} are replaced by the paths
#              (the published row used the sample Convert tool of the portable .NET 10 engine package: '{in} -output {out}')
# Every process starts in the folder of its .fo file. Engines alternate per file (file 1: every engine, file 2: ...),
# so slow changes in machine load affect all alike. Output: <OutDir>\cold.csv (one row per conversion).
param([string]$List = (Join-Path (Split-Path $PSScriptRoot -Parent) 'work\list.txt'),
      [string]$OutDir = (Join-Path (Split-Path $PSScriptRoot -Parent) 'work\cold'),
      [string]$FopHome = (Join-Path (Split-Path $PSScriptRoot -Parent) 'downloads\fop-2.10\fop'),
      [string]$Java = 'java',
      [string]$CliExe = '',
      [string]$CliArgs = '{in} -output {out}',
      [string]$Engines = 'fop-default,fop-sysfonts,facturely-cli',
      [int]$Runs = 3)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'common.ps1')
$files = Get-Content $List | Where-Object { $_.Trim() }
$cp = ((Get-ChildItem "$FopHome\build\*.jar") + (Get-ChildItem "$FopHome\lib\*.jar") | ForEach-Object { $_.FullName }) -join ';'
$conf = Join-Path $PSScriptRoot 'fop-sysfonts.xconf'
$engs = $Engines.Split(',') | Where-Object { $_ -ne 'facturely-cli' -or $CliExe }
New-Item -ItemType Directory -Force $OutDir | Out-Null
$csv = Join-Path $OutDir 'cold.csv'
if (-not (Test-Path $csv)) { 'engine,run,file,ms,ok,exit,cpu_load_before' | Out-File $csv -Encoding ascii }
for ($r = 1; $r -le $Runs; $r++) {
    $load = Wait-LowLoad
    Write-Host ("run $r  cpu load before: {0:F1}%" -f $load)
    foreach ($f in $files) {
        $dir = Split-Path $f -Parent
        $name = (Split-Path $dir -Leaf) + '/' + (Split-Path $f -Leaf)
        foreach ($e in $engs) {
            $out = Join-Path $OutDir "$e.pdf"
            Remove-Item $out -ErrorAction SilentlyContinue
            if ($e -like 'fop*') {
                $al = @("-Denv.windir=$env:WINDIR", '-cp', $cp, 'org.apache.fop.cli.Main')
                if ($e -eq 'fop-sysfonts') { $al += @('-c', $conf) }
                $al += @('-fo', $f, '-pdf', $out)
                $res = Invoke-Timed $Java $al $dir
            } else {
                $al = @($CliArgs.Split(' ') | Where-Object { $_ } | ForEach-Object { $_.Replace('{in}', $f).Replace('{out}', $out) })
                $res = Invoke-Timed $CliExe $al $dir
            }
            $ok = [int]($res.Exit -eq 0 -and (Test-Path $out) -and (Get-Item $out).Length -gt 0)
            if (-not $ok) { Write-Warning "$e $name failed: $($res.Err)" }
            ('{0},{1},{2},{3:F3},{4},{5},{6:F1}' -f $e, $r, $name, $res.Ms, $ok, $res.Exit, $load) | Out-File $csv -Append -Encoding ascii
        }
    }
}
'done'
