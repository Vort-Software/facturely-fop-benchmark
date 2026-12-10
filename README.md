# Facturely.XmlServer vs Apache FOP 2.10: speed benchmark on FOP's own sample files

Re-measured on 2026-11-28 with the **released package Facturely.XmlServer 1.0.1-rc.5** on a quiet machine (CPU load
2-3 % before every series). The scripts needed to repeat the runs are in `scripts\`, and every timing is in `data/results.csv`.
The earlier results of 2026-11-23/24 (a development build, measured while the machine was busy with other work) are kept
in `README-2026-11-24.md`. The section "Changes since 2026-11-24" below compares the two.

## Summary

The test set is the 53 sample FO documents shipped with Apache FOP 2.10. Times are seconds per pass over all 53 files.
Each value is the median of 3 independent runs, and the range of the 3 runs is given after it. Lower is better.

| Mode | FOP default (base-14 fonts, **not embedded**) | FOP sys-fonts (TrueType, **embedded**) | XmlServer, server GC + DATAS (net8 / net10) | XmlServer, workstation GC (net8 / net10) |
|---|---:|---:|---:|---:|
| Warm, sequential | **0.40** (0.39-0.41) | 1.00 (0.99-1.01) | 0.63 / 0.63 | 0.68 / 0.67 |
| Warm, 4 conversions in parallel | **0.17** (0.17-0.17) | 0.43 (0.43-0.46) | 0.25 / 0.30 | 0.39 / 0.39 |
| Warm, 8 conversions in parallel | **0.12** (0.12-0.13) | 0.35 (0.33-0.45) | 0.32 / 0.31 | 0.45 / 0.51 |
| Cold CLI, one process per file, sum of 53 per-file medians | **28.9 s** | 37.8 s | 36.0 s / 42.6 s | - / 41.6 s |

* **Against FOP with embedded fonts** (comparable output: both embed TrueType subsets), Facturely.XmlServer is
  **faster when it runs warm**:
  * sequentially by 1.5-1.6x (0.63-0.68 s against 1.00 s), with either garbage collector;
  * with 4 conversions at a time by 1.5-1.7x with the server GC (0.25-0.30 s against 0.43 s), and by about 10 % with the
    workstation GC;
  * with 8 at a time it is only slightly faster with the server GC (0.31-0.32 s against 0.35 s, and the ranges of the runs
    overlap), and **slower with the workstation GC** (0.45-0.51 s against 0.35 s).
* **FOP's default configuration, which embeds no fonts, is faster than Facturely.XmlServer in every mode**: 1.6x
  sequentially, 1.5-1.8x with 4 threads, 2.5x with 8 threads, and 1.25-1.5x on the cold command line. Without embedded
  fonts FOP does much less work, and its output cannot be PDF/A.
* **Cold command line** (a new process for every file): .NET 8 is 5 % faster than FOP with embedded fonts (36.0 s against
  37.8 s). .NET 10 is 10-13 % slower (41.6-42.6 s), and FOP default is the fastest (28.9 s). Start-up dominates these
  times (see the caveats).
* Per file, sequentially, Facturely.XmlServer is faster than FOP sys-fonts on 44-47 of the 53 files and faster than FOP
  default on 6-7.

Suggested sentence for the website, if it is published:

> *"On Apache FOP's own 53 sample documents, run warm in a server process, Facturely.XmlServer 1.0.1 produces PDF with
> embedded fonts about 1.6x faster than Apache FOP 2.10 with the same embedded fonts, sequentially and with 4 conversions in
> parallel (server garbage collector). With 8 parallel conversions the two are within about 10 %. Apache FOP's default set-up,
> which does not embed fonts, remains faster. Method, scripts and raw data: <link>."*

## What was measured

### Engines and versions

| | Apache FOP | Facturely.XmlServer |
|---|---|---|
| Version | 2.10, `fop-2.10-bin.zip` from archive.apache.org (SHA-512 checked against the published `.sha512`), the same unpacked copy as on 2026-11-24 | **1.0.1-rc.5**, `Facturely.XmlServer.1.0.1-rc.5.nupkg` as released (commit ee1bd0813). The harness references `lib\net8.0` / `lib\net10.0` of the package (DLL SHA-256 checked against the package) |
| Runtime | Eclipse Temurin 21.0.13.1+2, 64-bit HotSpot, **default JVM flags** (G1 GC, heap size picked by the JVM) | .NET 8.0.31 and .NET 10.0.12, x64, tiered JIT with dynamic PGO (the defaults) |
| Warm harness | `FopBench.java`: one `FopFactory` per input folder, created once, and a new `Fop` per file. A JAXP identity transform feeds the .fo file into `fop.getDefaultHandler()`, and the output goes to a buffered file stream. | `XsBench`: one `FacturelyService` (licence key set, so no evaluation watermark; `FixedCreationTime` set). Each file goes through `ConvertFileAsync(path, new ConvertOptions { Format = "pdf", Trust = TemplateTrust.BuiltIn })`, and the PDF bytes are written to disk inside the timed call. |
| Cold command line | `java -Denv.windir=%WINDIR% -cp <fop\build\*.jar;fop\lib\*.jar> org.apache.fop.cli.Main [-c fop-sysfonts.xconf] -fo in.fo -pdf out.pdf`. This is exactly the command `fop.bat` runs, without the cmd.exe wrapper. | `XsBench` used as a one-shot tool: a list with one file, no warm-up, one round. It starts the process, creates the service, converts and writes the PDF. The time is the process wall time. |

Both harnesses time the full conversion of one file: reading and parsing the FO, layout, and writing the PDF to disk.

**Garbage collector of the .NET host** (the library leaves it to the host):

* **workstation GC**: the default of a console app (and of pythonnet);
* **server GC + DATAS**: `DOTNET_gcServer=1` and `DOTNET_GCDynamicAdaptationMode=1`, which is the same as
  `<ServerGarbageCollection>true</ServerGarbageCollection>` and `<GarbageCollectionAdaptationMode>1</GarbageCollectionAdaptationMode>`
  in the project file. This is the setting the package samples and the package README recommend. ASP.NET Core apps use the
  server GC by default, and .NET 9+ turns DATAS on with it. Every XsBench log records `serverGC=True/False`.

FOP does not use the .NET collector. It ran with its JVM defaults, and neither engine was tuned further.

### Output settings (same target for both)

Plain PDF: no PDF/A, no PDF/UA or tagging, no encryption. Page settings come from the FO files. Fonts are the one setting
that cannot be made identical, so FOP runs in two configurations:

* **FOP default**: no configuration file. FOP uses the 14 standard PDF fonts (Helvetica, Times, Courier...)
  **without embedding them**, which is the cheapest possible font handling.
* **FOP sys-fonts**: `scripts\fop-sysfonts.xconf` maps Helvetica / sans-serif, Times / serif and Courier / monospace to
  the Windows TrueType fonts Arial, Times New Roman and Courier New, **embedded as subsets**. That is what Facturely does
  with these families, so this is the like-for-like configuration. Symbol and ZapfDingbats stay base-14 in FOP.
* **Facturely.XmlServer**: `FontsPath = C:\Windows\Fonts`. The standard PDF font names resolve to installed TrueType
  fonts, all embedded as subsets.

`data/pages.csv` lists the page count, size and fonts of every warm sequential output (FOP default, FOP sys-fonts, XmlServer).

### File set

The same 53 files as on 2026-11-24 (`data/fileset.txt`), out of the 54 `.fo` files under `fop\examples\fo\`.
`advanced/cid-fonts.fo` is excluded because FOP 2.10 refuses it (DOCTYPE with `disallow-doctype-decl`). Every process and
conversion runs with its working directory set to the folder of the .fo file. `Trust = BuiltIn` is used because the
samples refer to `../graphics/...`, which the `User` sandbox would not load.

### Procedure

* **Warm**: one process per engine and configuration. 1 warm-up round over all 53 files, then **15 timed rounds**. The
  time of a round is the wall time for the whole list. For **sequential** runs the median of **rounds 6-10** is used. For
  **parallel** runs (N tasks or N threads take files from the shared list) the median of **rounds 11-15** is used,
  because the server GC and FOP's JIT were still getting faster up to about round 10. The method is the same as in the
  "round 3 / round 4" sections of the 2026-11-24 README.
* **Repetitions**: every warm series ran **3 times** as separate processes. The runs were interleaved: run 1 of all six
  series at parallelism 1, 4 and 8, then run 2, then run 3. The tables give the median of the 3 run values and their range.
* **Cold**: 3 repetitions over the 53 files. In each repetition the engines alternate per file (FOP default, FOP
  sys-fonts, XmlServer net10 server GC, net10 workstation GC, net8 server GC, engine CLI `XP.exe`). The reported value is
  the median of the 3 runs per file, summed over the files, with the sum of each repetition as the range.
* FOP sys-fonts with parallel threads uses one set of factories per worker thread (`-perthread`). FOP 2.10 fails when
  several documents start at the same moment on one configured `FopFactory` (see `README-2026-11-24.md`).

### Machine and quiet check

| | |
|---|---|
| CPU | AMD Ryzen 7 7700, 8 cores / 16 threads |
| RAM | 32 GB |
| OS | Windows 11 Pro 10.0.26200 |
| Disk | Local SSD; inputs and outputs in the user's temp folder |

Before **every block** (each repetition at each parallelism, and each cold repetition: 12 blocks), `bench-2811.ps1` checked
that no other heavy work was running (test runners, Office, builds, other batch converters) and that total CPU load over
30 s averaged below 10 %. Otherwise it waited and checked again. All 12 blocks passed on the first check. The load averaged
**2.0-2.9 %** (peaks 5.9-13.7 %; `data/quiet.log`). A watcher that polled every 10 s for such processes during the whole run
(01:58-02:26 local time) saw none. Idle local web services were running in the background and used no measurable CPU.

## Results

### Warm, sequential (s per pass; per run the median of rounds 6-10)

| Engine | Median of 3 runs | Range of runs | Pages / s | vs FOP default | vs FOP sys-fonts |
|---|---:|---:|---:|---:|---:|
| FOP 2.10 default (not embedded) | 0.398 | 0.388-0.407 | 570 | 1.00 | 0.40 |
| FOP 2.10 sys-fonts (embedded) | 1.000 | 0.992-1.007 | 226 | 2.51 | 1.00 |
| XmlServer net8, workstation GC | 0.675 | 0.668-0.677 | 315 | 1.70 | 0.68 |
| XmlServer net10, workstation GC | 0.671 | 0.653-0.672 | 317 | 1.69 | 0.67 |
| XmlServer net8, server GC + DATAS | 0.634 | 0.634-0.638 | 336 | 1.59 | 0.63 |
| XmlServer net10, server GC + DATAS | 0.629 | 0.628-0.632 | 339 | 1.58 | 0.63 |

### Warm, 4 conversions in parallel (s per pass; per run the median of rounds 11-15)

| Engine | Median of 3 runs | Range of runs | Pages / s | vs FOP default | vs FOP sys-fonts |
|---|---:|---:|---:|---:|---:|
| FOP 2.10 default (not embedded) | 0.166 | 0.165-0.168 | 1368 | 1.00 | 0.38 |
| FOP 2.10 sys-fonts (embedded) | 0.431 | 0.429-0.459 | 524 | 2.60 | 1.00 |
| XmlServer net8, workstation GC | 0.388 | 0.373-0.392 | 550 | 2.34 | 0.90 |
| XmlServer net10, workstation GC | 0.394 | 0.393-0.403 | 541 | 2.37 | 0.91 |
| XmlServer net8, server GC + DATAS | 0.251 | 0.246-0.261 | 847 | 1.52 | 0.58 |
| XmlServer net10, server GC + DATAS | 0.295 | 0.230-0.329 | 723 | 1.78 | 0.68 |

### Warm, 8 conversions in parallel (s per pass; per run the median of rounds 11-15)

| Engine | Median of 3 runs | Range of runs | Pages / s | vs FOP default | vs FOP sys-fonts |
|---|---:|---:|---:|---:|---:|
| FOP 2.10 default (not embedded) | 0.124 | 0.123-0.129 | 1836 | 1.00 | 0.35 |
| FOP 2.10 sys-fonts (embedded) | 0.352 | 0.333-0.445 | 642 | 2.84 | 1.00 |
| XmlServer net8, workstation GC | 0.445 | 0.439-0.481 | 478 | 3.60 | 1.27 |
| XmlServer net10, workstation GC | 0.506 | 0.480-0.522 | 421 | 4.09 | 1.44 |
| XmlServer net8, server GC + DATAS | 0.324 | 0.313-0.387 | 657 | 2.62 | 0.92 |
| XmlServer net10, server GC + DATAS | 0.306 | 0.288-0.475 | 696 | 2.48 | 0.87 |

Pages per pass: FOP default 227, FOP sys-fonts 226, XmlServer 213 (see "Output check"). No conversion failed in any run.

At 8 threads the XmlServer server-GC runs, and one FOP sys-fonts run, vary more between runs than the other series. The
medians are close (0.31-0.32 s against 0.35 s), so at 8 threads "slightly faster" is the most this data supports.

### Cold command line (one process per file; sum over the 53 files of the per-file median of 3 runs)

| Engine | Sum of medians (s) | Sums of the 3 runs (s) | Median file (ms) | vs FOP default | vs FOP sys-fonts |
|---|---:|---|---:|---:|---:|
| FOP 2.10 default | 28.9 | 29.1, 28.8, 28.9 | 481 | 1.00 | 0.77 |
| FOP 2.10 sys-fonts | 37.8 | 38.0, 37.7, 37.7 | 646 | 1.31 | 1.00 |
| XmlServer net8, server GC + DATAS | 36.0 | 36.3, 36.2, 35.9 | 642 | 1.25 | 0.95 |
| XmlServer net10, server GC + DATAS | 42.6 | 42.8, 42.4, 42.7 | 755 | 1.47 | 1.13 |
| XmlServer net10, workstation GC | 41.6 | 41.7, 41.7, 41.7 | 741 | 1.44 | 1.10 |
| Facturely engine CLI `XP.exe` (.NET Framework 4.8.1, x86; same engine commit) | 35.7 | 35.8, 35.7, 35.6 | 654 | 1.23 | 0.94 |

### Per file

`tables-2811.md` has the per-file tables: warm sequential (all six series, in ms) and cold (all six engines). Sequentially
Facturely.XmlServer is faster than FOP sys-fonts on 44-47 of 53 files, depending on runtime and GC. It is slower on
`footnotes/columns` (20-25 ms against 13.5 ms), `region_body/simplecol2` and `simplecol4` (14-16 ms against 9.5-10 ms)
and `basic/images` on .NET 10 (21 ms against 17.5 ms; .NET 8 is level). It is level with FOP sys-fonts on `basic/list`, `basic/pdfoutline`,
`basic/readme` and `region_body/simplecol3`. FOP default is faster on 46-47 files. Facturely is faster than FOP default on
`advanced/giro`, `advanced/bleed-and-crop-marks`, `basic/alignment`, `basic/instream`, `svg/embedding`, `markers/hide`
and (with some GC settings) `tables/space`.

## Output check

* **Byte identity**: with the trailer `/ID` masked (`scripts\compare-noid.py`), all 53 PDFs are **byte-identical** across
  every Facturely.XmlServer series: net8 = net10, workstation GC = server GC, sequential = 4 and 8 in parallel, and
  warm = cold. They are also identical to the output of the Facturely engine command-line tool `XP.exe` built from the
  same commit (.NET Framework 4.8.1 x86). The parallel runs and the GC settings therefore do not change the output.
* **Pages**: FOP 227 per pass (sys-fonts 226), Facturely.XmlServer 213 (217 on 2026-11-24). The 4 files
  `region_body/simplecol*.fo` now give 1 / 2 / 2 / 2 pages, the same as FOP. In the 2026-11-24 build they gave
  2 / 3 / 3 / 3, because the columns were not balanced the way FOP balances them. About ten other files still set some
  text smaller than FOP and need fewer pages (`basic/extensive`, `basic/link`, `basic/list`, `basic/pdfoutline`,
  `basic/readme`, ...). FOP is the reference for its own samples. See the quality check in `README-2026-11-24.md`, which
  otherwise still applies.
* `advanced/bleed-and-crop-marks.fo` has no crop marks in the Facturely output, because that is a FOP extension.
  `advanced/giro.fo` refers to an image that is not in the distribution, and both engines report it and leave it out.

## Changes since 2026-11-24

Seconds per pass, warm, net8 / net10. The 2026-11-24 rows come from `README-2026-11-24.md`. "2.1.2.330" is the package
released then, measured at 2-11 % background load with rounds 6-10. "dev build" is a development build, measured at 23-33 %
background load. "2026-11-28" is 1.0.1-rc.5 at 2-3 % load. FOP was re-measured in each session. Compare ratios to FOP
within a session rather than absolute times across sessions.

| Scenario | FOP default 24.11 / 28.11 | FOP sys-fonts 24.11 / 28.11 | XmlServer 2.1.2.330 (23.11) | XmlServer dev build (24.11) | XmlServer 1.0.1-rc.5 (28.11) |
|---|---:|---:|---:|---:|---:|
| Sequential, workstation GC | 0.42 (0.49) / 0.40 | 1.01 (1.16) / 1.00 | 1.22 / 1.24 | 0.89 / 0.84 | 0.68 / 0.67 |
| Sequential, server GC | | | 1.06 (dev build, net10) | 0.75 / 0.77 | 0.63 / 0.63 (+DATAS) |
| 4 in parallel, workstation GC | 0.18 (0.22) / 0.17 | 0.48 (0.53) / 0.43 | 0.82 / 0.85 | 0.61 / 0.66 | 0.39 / 0.39 |
| 4 in parallel, server GC | | | 0.51 (dev build, net10) | 0.30 / 0.34 | 0.25 / 0.30 (+DATAS) |
| 8 in parallel, workstation GC | 0.15 (0.15) / 0.12 | 0.38 (0.39) / 0.35 | 0.86 / 0.90 | 0.74 / 0.77 | 0.45 / 0.51 |
| 8 in parallel, server GC | | | 0.58 (dev build, net10) | 0.26 / 0.35 | 0.32 / 0.31 (+DATAS) |
| Ratio XmlServer / FOP sys-fonts, sequential (best GC) | | | 1.21 | 0.65 | 0.63 |

FOP values in brackets are from the dev-build session. Cold command line, sum over 53 files:

| | 24.11 (load 25-35 %) | 28.11 (load 2-3 %) |
|---|---:|---:|
| FOP default | 32.7-34.5 s | 28.9 s |
| FOP sys-fonts | 46.7-46.8 s | 37.8 s |
| Facturely engine `XP.exe` (.NET Framework x86) | 63.2 s (earlier build), 36.5 s (dev build, multicore JIT) | 35.7 s |
| Facturely.XmlServer, one process per file | not measured | 36.0 s (net8) / 41.6-42.6 s (net10) |

What changed:

* **Facturely**: the engine speed work of 2026-11-23..27 (perf rounds 2-14: paragraph text built once per paragraph,
  shared font tables, fewer allocations, column balancing) is in 1.0.1. Sequential warm time went from 1.22 s
  (2.1.2.330) to 0.63-0.68 s. Earlier 2026-11-24 the README said "FOP with embedded fonts is about 1.2x faster";
  it is now the other way round, by 1.5-1.6x.
* **FOP**: on the quiet machine FOP's warm times are about the same as in the low-load section of 2026-11-24 (0.40 s / 1.00 s
  against 0.42 s / 1.01 s). Its cold times are 15-20 % lower than in the loaded sessions, and the warm 8-thread times are
  lower too. The JVM was also updated (Temurin 21.0.12.1 JRE for the 2026-11-23 cold runs, 21.0.13.1 now). So the cold
  ratios of 2026-11-24 were too favourable to Facturely, and the table above uses the 28.11 values.
* **Garbage collector**: the server GC with DATAS is now the recommended host setting. With the workstation GC, XmlServer
  at 8 threads is slower than FOP sys-fonts (0.45-0.51 s against 0.35 s).

## Caveats: what these numbers do and do not mean

* They describe **small documents** (1-18 pages, 3-110 KB of FO), which is what FOP's samples are. They say little about
  large documents (hundreds of pages, big tables).
* **FOP default embeds no fonts**. "FOP sys-fonts" is the fair comparison for output that embeds fonts, which includes any
  PDF/A output. FOP default is faster than Facturely.XmlServer in every mode measured.
* **Cold times are mostly start-up**: the JVM plus FOP class loading, or the .NET runtime plus JIT compilation of the
  library (not ReadyToRun-compiled in the package). The cold XmlServer row uses the benchmark harness as a one-shot tool.
  The package ships no command-line converter for FO files. A server pays the start-up cost once, which is what the warm
  numbers show. .NET 8 started faster than .NET 10 here.
* **Parallel**: with the default workstation GC, garbage collections stop all conversions of the process, and XmlServer
  scales less than FOP. With 8 threads it is then slower than FOP sys-fonts. Hosts that convert in parallel should use the
  server GC (with DATAS), as the package README says.
* The outputs are not identical between the engines (page counts, see "Output check"). A ratio compares the time each
  engine took to produce its own output from the same input.
* One machine, Windows only. FOP and .NET were not tuned beyond the defaults and the GC setting described above. FOP's
  JIT keeps improving for a few more rounds, and a longer warm-up would help FOP a little.
* 1.0.1-rc.5 is a release candidate. The numbers apply to that package. The final 1.0.1 (on nuget.org since 2026-12-09) has
  engine changes and has not been re-measured yet.

## How to reproduce

Requirements: Windows, a Java 21 runtime, a JDK to compile `FopBench.java` (`--release 8`), the .NET 10 SDK with the
.NET 8 and .NET 10 runtimes, Python 3 with pypdf, and the Facturely.XmlServer package (`lib\net8.0`, `lib\net10.0`; on nuget.org:
`dotnet add package Facturely.XmlServer`) with a licence key. Without a key the timings are not comparable: since 1.0.1 a
conversion in evaluation mode produces page images of the first 3 pages only.

```powershell
# 1. FOP 2.10: download fop-2.10-bin.zip + .sha512 from https://archive.apache.org/dist/xmlgraphics/fop/binaries/ , check, unpack
#    to C:\bench\dl\fop; compile scripts\FopBench.java against fop\build\*.jar;fop\lib\*.jar into C:\bench\fopclasses
#    (scripts\build.ps1 shows the javac command)
# 2. list of the 53 input files with absolute paths
.\scripts\make-list.ps1 -FopHome C:\bench\dl\fop\fop-2.10\fop -FileSet .\data\fileset.txt -Out C:\bench\list.txt
# 3. the XmlServer harness against the package DLLs (unzip the .nupkg to C:\bench\pkg)
foreach ($f in 'net8.0','net10.0') {
  dotnet build scripts\XsBench -c Release -f $f -p:XsDll=C:\bench\pkg\lib\$f\Facturely.XmlServer.dll -o C:\bench\xsb\$f }
# 4. all series: warm 1/4/8 threads x 3 runs for FOP default, FOP sys-fonts, XmlServer net8/net10 x workstation / server GC + DATAS,
#    then cold x 3; a quiet-machine check (no heavy processes, CPU < 10 % over 30 s) before every block
$env:XP_LICENSE_KEY = '<licence key>'; $env:XS_FONTS = 'C:\Windows\Fonts'
.\scripts\bench-2811.ps1 -List C:\bench\list.txt -Results C:\bench\r2811 -FopHome C:\bench\dl\fop\fop-2.10\fop `
    -FopClasses C:\bench\fopclasses -Java <jdk>\bin\java.exe -Xs8 C:\bench\xsb\net8.0\XsBench.exe -Xs10 C:\bench\xsb\net10.0\XsBench.exe `
    -Reps 3 -Rounds 15 -Par 1,4,8            # optional: -XpExe <engine>\XP.exe adds the engine CLI to the cold series
# 5. tables and byte check
python scripts\analyze-2811.py C:\bench\r2811
python scripts\compare-noid.py C:\bench\r2811\warm\out-xs-net8-wks-p1 C:\bench\r2811\warm\out-xs-net10-srv-p8
```

## Files

* `README.md`: this file. `README-2026-11-24.md`: the previous README (development builds, engine .NET Framework harness,
  fast destination, quality check with images in the old folder / repository history).
* `data/results.csv`: every timing of 2026-11-28. Columns: `engine` (fop / fop-sysfonts / xs-net8-wks / xs-net10-wks /
  xs-net8-srv / xs-net10-srv for warm; plus xs-net10-srv, xs-net10-wks, xs-net8-srv, xp for cold), `mode` (warm =
  sequential, parallel4, parallel8, cold), `round` (warm: `warmup1`, 1-15; cold: repetition), `file` (`_wall` = wall
  time of a whole round), `ms`, `ok`, `rep` (run 1-3) and `cpuload` (cold: the 30 s average before the repetition).
* `tables-2811.md`: all tables of this README, plus the per-file tables (output of `analyze-2811.py`).
* `data/quiet.log`: the quiet-machine check before every block.
* `data/pages.csv`: pages, size and fonts of every warm sequential output (FOP default, FOP sys-fonts, XmlServer net10).
* `data/fileset.txt`: the 53 input files.
* `scripts\`: `bench-2811.ps1` (all series of this run), `analyze-2811.py` (tables), `XsBench\` (XmlServer harness; since
  2026-11-28 it also prints the GC mode), `FopBench.java`, `fop-sysfonts.xconf`, `common.ps1`, `compare-noid.py`,
  `pdfinfo.py`, `make-list.ps1`, `build.ps1`, `get-fop.ps1`, and the scripts of the 2026-11-24 runs (`cold.ps1`,
  `run-all.ps1`, `run-xs.ps1`, `analyze.py`).
