# Facturely.XmlServer vs Apache FOP 2.10: speed benchmark on FOP's own sample files

Re-measured on 2026-12-11 with **Facturely.XmlServer 1.0.1 from nuget.org** (`dotnet add package Facturely.XmlServer`,
with a licence key) on a quiet machine (CPU load 2.6-4.3 % before every series). The method, scripts and file set are
those of the 2026-11-28 run of 1.0.1-rc.5. The scripts needed to repeat the runs are in `scripts\`, and every timing is
in `data/results.csv`. The 2026-11-28 results are kept in `README-2026-11-28.md` and `data/2026-11-28/`, and the
2026-11-23/24 results in `README-2026-11-24.md`. The section "Changes since 2026-11-28" below compares the runs.

## Summary

The test set is the 53 sample FO documents shipped with Apache FOP 2.10. Times are seconds per pass over all 53 files.
Each value is the median of 3 independent runs, and the range of the 3 runs is given after it. Lower is better.

| Mode | FOP default (base-14 fonts, **not embedded**) | FOP sys-fonts (TrueType, **embedded**) | XmlServer, server GC + DATAS (net8 / net10) | XmlServer, workstation GC (net8 / net10) |
|---|---:|---:|---:|---:|
| Warm, sequential | **0.38** (0.37-0.40) | 1.00 (0.99-1.00) | 0.66 / 0.65 | 0.70 / 0.69 |
| Warm, 4 conversions in parallel | **0.16** (0.16-0.16) | 0.44 (0.43-0.45) | 0.25 / 0.26 | 0.40 / 0.41 |
| Warm, 8 conversions in parallel | **0.12** (0.12-0.13) | 0.33 (0.33-0.35) | 0.28 / 0.31 | 0.46 / 0.52 |
| Cold CLI, one process per file, sum of 53 per-file medians | **28.0 s** | 36.9 s | 37.5 s / 44.3 s | - / 43.4 s |

* **Against FOP with embedded fonts** (comparable output: both embed TrueType subsets), Facturely.XmlServer is
  **faster when it runs warm**:
  * sequentially by 1.4-1.5x (0.65-0.70 s against 1.00 s), with either garbage collector;
  * with 4 conversions at a time by about 1.7x with the server GC (0.25-0.26 s against 0.44 s), and by 7-10 % with the
    workstation GC;
  * with 8 at a time by 7-18 % with the server GC (0.28-0.31 s against 0.33 s), and it is **slower with the workstation GC**
    (0.46-0.52 s against 0.33 s).
* **FOP's default configuration, which embeds no fonts, is faster than Facturely.XmlServer in every mode**: 1.7-1.9x
  sequentially, 1.6x (server GC) to 2.5x with 4 threads, 2.3x (server GC) to 4.2x with 8 threads, and 1.3-1.6x on the
  cold command line. Without embedded fonts FOP does much less work, and its output cannot be PDF/A.
* **Cold command line** (a new process for every file): .NET 8 is level with FOP with embedded fonts (37.5 s against
  36.9 s, 2 % slower). .NET 10 is 18-20 % slower (43.4-44.3 s), and FOP default is the fastest (28.0 s). Start-up
  dominates these times (see the caveats).
* Per file, sequentially, Facturely.XmlServer is faster than FOP sys-fonts on 44-46 of the 53 files and faster than FOP
  default on 5-7.

Suggested sentence for the website, if it is published:

> *"On Apache FOP's own 53 sample documents, run warm in a server process, Facturely.XmlServer 1.0.1 produces PDF with
> embedded fonts about 1.5x faster than Apache FOP 2.10 with the same embedded fonts when converting one document at a time,
> and about 1.7x faster with 4 conversions in parallel (server garbage collector). With 8 parallel conversions it is 7-18 %
> faster. Apache FOP's default set-up, which does not embed fonts, remains faster. Method, scripts and raw data: <link>."*

## What was measured

### Engines and versions

| | Apache FOP | Facturely.XmlServer |
|---|---|---|
| Version | 2.10, `fop-2.10-bin.zip` downloaded again from archive.apache.org (SHA-512 checked against the published `.sha512`) | **1.0.1**, `facturely.xmlserver.1.0.1.nupkg` downloaded from nuget.org (release tag `xmlserver-v1.0.1`, commit b44f8992b). The harness references `lib\net8.0` / `lib\net10.0` of the package (DLL SHA-256 checked against the package). Licence key set: the conversions are licensed, not evaluation output |
| Runtime | Eclipse Temurin 21.0.13.1+2 (the same version as on 2026-11-28), 64-bit HotSpot, **default JVM flags** (G1 GC, heap size picked by the JVM) | .NET 8.0.31 and .NET 10.0.12 (the same as on 2026-11-28), x64, tiered JIT with dynamic PGO (the defaults) |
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

The same 53 files as on 2026-11-24 and 2026-11-28 (`data/fileset.txt`), out of the 54 `.fo` files under `fop\examples\fo\`.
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
  sys-fonts, XmlServer net10 server GC, net10 workstation GC, net8 server GC). The 2026-11-28 run also had the engine
  command-line tool `XP.exe` built from the same commit. It is not part of the package and was not run this time. The reported value is
  the median of the 3 runs per file, summed over the files, with the sum of each repetition as the range.
* FOP sys-fonts with parallel threads uses one set of factories per worker thread (`-perthread`). FOP 2.10 fails when
  several documents start at the same moment on one configured `FopFactory` (see `README-2026-11-24.md`).

### Machine and quiet check

| | |
|---|---|
| CPU | AMD Ryzen 7 7700, 8 cores / 16 threads |
| RAM | 32 GB |
| OS | Windows 11 Pro 10.0.26300 (10.0.26200 on 2026-11-28) |
| Disk | Local NVMe SSD; FOP, inputs and outputs on a second local SSD (on 2026-11-28 in the user's temp folder) |

Before **every block** (each repetition at each parallelism, and each cold repetition: 12 blocks), `bench-2811.ps1` checked
that no other heavy work was running (test runners, Office, builds, other batch converters) and that total CPU load over
30 s averaged below 10 %. Otherwise it waited and checked again. The first check found a converter process and a compiler server left over from
earlier work. They were stopped, and the first block started 1.5 minutes later. The other 11 blocks passed on the first
check. Before the blocks the load averaged **2.6-4.3 %** (peaks 7.0-15.1 %; `data/quiet.log`). The run took 06:38-07:05
local time. Idle local web services were running in the background and used no measurable CPU.

## Results

### Warm, sequential (s per pass; per run the median of rounds 6-10)

| Engine | Median of 3 runs | Range of runs | Pages / s | vs FOP default | vs FOP sys-fonts |
|---|---:|---:|---:|---:|---:|
| FOP 2.10 default (not embedded) | 0.375 | 0.370-0.402 | 606 | 1.00 | 0.38 |
| FOP 2.10 sys-fonts (embedded) | 0.999 | 0.992-1.004 | 226 | 2.67 | 1.00 |
| XmlServer net8, workstation GC | 0.702 | 0.695-0.704 | 303 | 1.87 | 0.70 |
| XmlServer net10, workstation GC | 0.693 | 0.681-0.694 | 308 | 1.85 | 0.69 |
| XmlServer net8, server GC + DATAS | 0.660 | 0.646-0.663 | 323 | 1.76 | 0.66 |
| XmlServer net10, server GC + DATAS | 0.652 | 0.635-0.663 | 327 | 1.74 | 0.65 |

### Warm, 4 conversions in parallel (s per pass; per run the median of rounds 11-15)

| Engine | Median of 3 runs | Range of runs | Pages / s | vs FOP default | vs FOP sys-fonts |
|---|---:|---:|---:|---:|---:|
| FOP 2.10 default (not embedded) | 0.162 | 0.162-0.163 | 1400 | 1.00 | 0.37 |
| FOP 2.10 sys-fonts (embedded) | 0.439 | 0.431-0.450 | 515 | 2.70 | 1.00 |
| XmlServer net8, workstation GC | 0.398 | 0.389-0.411 | 535 | 2.45 | 0.91 |
| XmlServer net10, workstation GC | 0.412 | 0.401-0.426 | 517 | 2.54 | 0.94 |
| XmlServer net8, server GC + DATAS | 0.252 | 0.238-0.319 | 845 | 1.55 | 0.57 |
| XmlServer net10, server GC + DATAS | 0.264 | 0.234-0.318 | 807 | 1.63 | 0.60 |

### Warm, 8 conversions in parallel (s per pass; per run the median of rounds 11-15)

| Engine | Median of 3 runs | Range of runs | Pages / s | vs FOP default | vs FOP sys-fonts |
|---|---:|---:|---:|---:|---:|
| FOP 2.10 default (not embedded) | 0.124 | 0.123-0.125 | 1831 | 1.00 | 0.37 |
| FOP 2.10 sys-fonts (embedded) | 0.333 | 0.325-0.346 | 679 | 2.68 | 1.00 |
| XmlServer net8, workstation GC | 0.459 | 0.451-0.462 | 464 | 3.71 | 1.38 |
| XmlServer net10, workstation GC | 0.518 | 0.509-0.519 | 411 | 4.18 | 1.56 |
| XmlServer net8, server GC + DATAS | 0.283 | 0.280-0.311 | 754 | 2.28 | 0.85 |
| XmlServer net10, server GC + DATAS | 0.310 | 0.307-0.320 | 687 | 2.50 | 0.93 |

Pages per pass: FOP default 227, FOP sys-fonts 226, XmlServer 213 (see "Output check"). No conversion failed in any run.

With the server GC, one of the three runs at 4 threads (net8 and net10) and at 8 threads (net8) was slower than the
other two (0.31-0.32 s). The medians are used, and the ranges are given.

### Cold command line (one process per file; sum over the 53 files of the per-file median of 3 runs)

| Engine | Sum of medians (s) | Sums of the 3 runs (s) | Median file (ms) | vs FOP default | vs FOP sys-fonts |
|---|---:|---|---:|---:|---:|
| FOP 2.10 default | 28.0 | 28.1, 28.0, 28.0 | 467 | 1.00 | 0.76 |
| FOP 2.10 sys-fonts | 36.9 | 37.0, 36.9, 37.0 | 634 | 1.32 | 1.00 |
| XmlServer net8, server GC + DATAS | 37.5 | 37.7, 37.5, 37.6 | 672 | 1.34 | 1.02 |
| XmlServer net10, server GC + DATAS | 44.3 | 44.5, 44.0, 44.2 | 784 | 1.58 | 1.20 |
| XmlServer net10, workstation GC | 43.4 | 43.4, 43.3, 43.5 | 781 | 1.55 | 1.18 |

### Per file

`tables-1012.md` has the per-file tables: warm sequential (all six series, in ms) and cold (all five engines). Sequentially
Facturely.XmlServer is faster than FOP sys-fonts on 44-46 of 53 files, depending on runtime and GC. It is slower on
`footnotes/columns` (20-22 ms against 13 ms), `region_body/simplecol2`, `simplecol3` and `simplecol4` (9-16 ms against 9-10 ms),
`basic/pdfoutline`, `basic/readme` and `basic/list` (by up to 27 %, less with the server GC), and `basic/images`
on .NET 10 (22 ms against 17 ms; .NET 8 is faster than FOP). It is level with FOP sys-fonts on `footnotes/simple`. Facturely is faster than FOP default on `advanced/giro`, `advanced/bleed-and-crop-marks`,
`basic/alignment`, `basic/instream`, `svg/embedding`, and (with some runtimes and GC settings) `markers/hide` and
`tables/space`.

## Output check

* **Byte identity**: with the trailer `/ID` masked (`scripts\compare-noid.py`), all 53 PDFs are **byte-identical** across
  every Facturely.XmlServer series: net8 = net10, workstation GC = server GC, sequential = 4 and 8 in parallel, and
  warm = cold. The parallel runs and the GC settings therefore do not change the output.
* **Against 1.0.1-rc.5** (2026-11-28): every file has the same page count and the same fonts. 4 files differ in size by
  2-35 bytes (`advanced/giro`, `advanced/rounded-corners`, `basic/images`, `svg/embedding`).
* **Pages**: FOP 227 per pass (sys-fonts 226), Facturely.XmlServer 213 (213 on 2026-11-28, 217 on 2026-11-24). The 4 files
  `region_body/simplecol*.fo` now give 1 / 2 / 2 / 2 pages, the same as FOP. In the 2026-11-24 development build they gave
  2 / 3 / 3 / 3, because the columns were not balanced the way FOP balances them. About ten other files still set some
  text smaller than FOP and need fewer pages (`basic/extensive`, `basic/link`, `basic/list`, `basic/pdfoutline`,
  `basic/readme`, ...). FOP is the reference for its own samples. See the quality check in `README-2026-11-24.md`, which
  otherwise still applies.
* `advanced/bleed-and-crop-marks.fo` has no crop marks in the Facturely output, because that is a FOP extension.
  `advanced/giro.fo` refers to an image that is not in the distribution, and both engines report it and leave it out.

## Changes since 2026-11-28

Seconds per pass, warm, net8 / net10. FOP was re-measured in each session. The 2026-11-28 values come from
`README-2026-11-28.md`, which also has the comparison with 2026-11-24.

| Scenario | FOP default 28.11 / 11.12 | FOP sys-fonts 28.11 / 11.12 | XmlServer 1.0.1-rc.5 (28.11) | XmlServer 1.0.1 (11.12) |
|---|---:|---:|---:|---:|
| Sequential, workstation GC | 0.40 / 0.38 | 1.00 / 1.00 | 0.68 / 0.67 | 0.70 / 0.69 |
| Sequential, server GC + DATAS | | | 0.63 / 0.63 | 0.66 / 0.65 |
| 4 in parallel, workstation GC | 0.17 / 0.16 | 0.43 / 0.44 | 0.39 / 0.39 | 0.40 / 0.41 |
| 4 in parallel, server GC + DATAS | | | 0.25 / 0.30 | 0.25 / 0.26 |
| 8 in parallel, workstation GC | 0.12 / 0.12 | 0.35 / 0.33 | 0.45 / 0.51 | 0.46 / 0.52 |
| 8 in parallel, server GC + DATAS | | | 0.32 / 0.31 | 0.28 / 0.31 |
| Cold, sum over 53 files (s) | 28.9 / 28.0 | 37.8 / 36.9 | 36.0 / 42.6 (wks net10 41.6) | 37.5 / 44.3 (wks net10 43.4) |
| Ratio XmlServer / FOP sys-fonts, sequential (best GC) | | | 0.63 | 0.65 |

* Sequentially and on the cold command line, 1.0.1 took 3-5 % longer than 1.0.1-rc.5. FOP took 0-6 % less than on
  2026-11-28, on the same JVM and .NET versions. The Windows build also changed (10.0.26200 to 10.0.26300). Differences of
  this size are close to what changes between sessions, and this run does not separate the causes.
* In parallel with the server GC, 1.0.1 was as fast as rc.5 or faster (4 threads net10 0.30 to 0.26 s, 8 threads net8 0.32
  to 0.28 s). The runs at 4 and 8 threads vary more than the sequential ones (see the ranges).
* The conclusions of 2026-11-28 hold: warm, XmlServer with embedded fonts is faster than FOP with embedded fonts
  (now 1.4-1.5x sequentially, was 1.5-1.6x), FOP default is faster in every mode, and the workstation GC is slower than
  FOP sys-fonts at 8 threads.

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
* The numbers apply to the package 1.0.1 (on nuget.org since 2026-12-09), with a licence key. Without a key a conversion
  is evaluation output (page images of the first 3 pages), and its time is not comparable.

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
.\scripts\bench-2811.ps1 -List C:\bench\list.txt -Results C:\bench\r1012 -FopHome C:\bench\dl\fop\fop-2.10\fop `
    -FopClasses C:\bench\fopclasses -Java <jdk>\bin\java.exe -Xs8 C:\bench\xsb\net8.0\XsBench.exe -Xs10 C:\bench\xsb\net10.0\XsBench.exe `
    -Reps 3 -Rounds 15 -Par 1,4,8            # optional: -XpExe <engine>\XP.exe adds the engine CLI to the cold series
# 5. tables and byte check
python scripts\analyze-2811.py C:\bench\r1012 1.0.1 tables-1012.md
python scripts\compare-noid.py C:\bench\r1012\warm\out-xs-net8-wks-p1 C:\bench\r1012\warm\out-xs-net10-srv-p8
```

## Files

* `README.md`: this file. `README-2026-11-24.md`: the previous README (development builds, engine .NET Framework harness,
  fast destination, quality check with images in the old folder / repository history).
* `data/results.csv`: every timing of 2026-12-11. Columns: `engine` (fop / fop-sysfonts / xs-net8-wks / xs-net10-wks /
  xs-net8-srv / xs-net10-srv for warm; xs-net10-srv, xs-net10-wks, xs-net8-srv for cold; the 2026-11-28 data also has xp), `mode` (warm =
  sequential, parallel4, parallel8, cold), `round` (warm: `warmup1`, 1-15; cold: repetition), `file` (`_wall` = wall
  time of a whole round), `ms`, `ok`, `rep` (run 1-3) and `cpuload` (cold: the 30 s average before the repetition).
* `tables-1012.md`: all tables of this README, plus the per-file tables (output of `analyze-2811.py`). `tables-2811.md`:
  the same for 2026-11-28.
* `data/2026-11-28/`: `results.csv`, `pages.csv` and `quiet.log` of 2026-11-28. `README-2026-11-28.md`: the README of
  that run (1.0.1-rc.5, with the comparison against 2026-11-24).
* `data/quiet.log`: the quiet-machine check before every block.
* `data/pages.csv`: pages, size and fonts of every warm sequential output (FOP default, FOP sys-fonts, XmlServer net10).
* `data/fileset.txt`: the 53 input files.
* `scripts\`: `bench-2811.ps1` (all series of the 2026-11-28 and 2026-12-11 runs), `analyze-2811.py` (tables), `XsBench\` (XmlServer harness; since
  2026-11-28 it also prints the GC mode), `FopBench.java`, `fop-sysfonts.xconf`, `common.ps1`, `compare-noid.py`,
  `pdfinfo.py`, `make-list.ps1`, `build.ps1`, `get-fop.ps1`, and the scripts of the 2026-11-24 runs (`cold.ps1`,
  `run-all.ps1`, `run-xs.ps1`, `analyze.py`).

## Further reading

- [Moving from Apache FOP to .NET: what changes in the PDF](https://dev.to/facturely_team/moving-from-apache-fop-to-net-what-changes-in-the-pdf-591k): speed is one part of a move from FOP; this article
  covers the rest (defaults, page count, tables, fonts, `fox:` extensions, XSLT 2.0 / 3.0) and when to stay with FOP.
- [facturely-skills](https://github.com/Vort-Software/facturely-skills): a Claude Code skill and plain scripts that scan a FOP
  project and compare its PDFs with Facturely output.
