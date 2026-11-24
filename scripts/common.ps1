# Shared helpers for the benchmark scripts.
[Threading.Thread]::CurrentThread.CurrentCulture = [Globalization.CultureInfo]::InvariantCulture

# Total CPU load of the machine in percent, sampled over $Seconds.
function Get-CpuLoad([int]$Seconds = 3) {
    $s = Get-Counter '\Processor(_Total)\% Processor Time' -SampleInterval $Seconds -MaxSamples 1
    return [double]$s.CounterSamples[0].CookedValue
}

# Waits (up to $MaxWaitSec) until machine-wide CPU load is below $Threshold percent; returns the last sample.
# The load is always recorded with the results, so a series run under load can be identified and repeated.
# Defaults: 35 % and 600 s; override with the environment variables BENCH_LOAD_THRESHOLD and BENCH_MAX_WAIT_SEC.
function Wait-LowLoad([double]$Threshold = $(if ($env:BENCH_LOAD_THRESHOLD) { [double]$env:BENCH_LOAD_THRESHOLD } else { 35 }),
                      [int]$MaxWaitSec = $(if ($env:BENCH_MAX_WAIT_SEC) { [int]$env:BENCH_MAX_WAIT_SEC } else { 600 })) {
    $t0 = Get-Date
    while ($true) {
        $l = Get-CpuLoad
        if ($l -lt $Threshold) { return $l }
        if (((Get-Date) - $t0).TotalSeconds -gt $MaxWaitSec) { Write-Warning ("load still {0:F1}%" -f $l); return $l }
        Write-Host ("cpu load {0:F1}% - waiting" -f $l)
        Start-Sleep -Seconds 20
    }
}

# Starts a process (no shell), waits for it, returns wall-clock milliseconds from Start() to exit.
function Invoke-Timed([string]$Exe, [string[]]$ArgList, [string]$WorkDir) {
    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName = $Exe
    $psi.Arguments = ($ArgList | ForEach-Object { if ($_ -match '[\s;"]') { '"' + ($_ -replace '"', '\"') + '"' } else { $_ } }) -join ' '
    $psi.WorkingDirectory = $WorkDir
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.CreateNoWindow = $true
    $p = New-Object Diagnostics.Process
    $p.StartInfo = $psi
    $sw = [Diagnostics.Stopwatch]::StartNew()
    [void]$p.Start()
    $o = $p.StandardOutput.ReadToEndAsync()
    $e = $p.StandardError.ReadToEndAsync()
    $p.WaitForExit()
    $sw.Stop()
    return [pscustomobject]@{ Ms = $sw.Elapsed.TotalMilliseconds; Exit = $p.ExitCode; Out = $o.Result; Err = $e.Result }
}
