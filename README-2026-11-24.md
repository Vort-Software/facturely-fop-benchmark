# Facturely.XmlServer vs Apache FOP 2.10: XSL-FO to PDF speed benchmark

An honest, reproducible speed comparison of two XSL-FO processors on the same input: **Apache FOP 2.10** and
**Facturely.XmlServer**. The input is the set of sample documents that ships with Apache FOP itself, so neither side
picked documents that favour it. Everything needed to repeat the measurement is in this repository: the harnesses,
the run and analysis scripts, and the raw timings of the published runs.

The results include the cases where Facturely.XmlServer is slower.

## Results

Seconds per pass over all 53 documents (median round wall time; lower is better). Warm, in-process: one long-lived
process per engine. XmlServer runs on .NET 8 and .NET 10, with the workstation and with the server garbage collector.

| Mode | FOP default (fonts not embedded) | FOP sys-fonts (embedded TrueType) | XmlServer .NET 8 | XmlServer .NET 10 |
|---|---:|---:|---:|---:|
| sequential, workstation GC | 0.49 | 1.16 | 0.89 | 0.84 |
| sequential, server GC | 0.49 | 1.16 | 0.75 | 0.77 |
| 4 in parallel, workstation GC | 0.22 | 0.53 | 0.61 | 0.66 |
| 4 in parallel, server GC | 0.22 | 0.53 | 0.30 | 0.34 |
| 8 in parallel, workstation GC | 0.15 | 0.39 | 0.74 | 0.77 |
| 8 in parallel, server GC | 0.15 | 0.39 | 0.26 | 0.35 |

Sequential rows: median of timed rounds 6-10. Parallel rows: median of timed rounds 11-15 (see [Method](#method)).
FOP does not use a .NET garbage collector, so its numbers are repeated in both GC rows of each mode. Producing these numbers: `python scripts/analyze.py data/results.csv`.

### Summary

- **Faster than FOP with embedded fonts, sequentially, with either garbage collector**: 0.84-0.89 s (workstation GC)
  and 0.75-0.77 s (server GC), against 1.16 s.
- **Faster than FOP with embedded fonts in parallel with the server GC**: 0.30-0.34 s against 0.53 s at 4 threads,
  0.26-0.35 s against 0.39 s at 8 threads.
- **Slower than FOP without font embedding** in every mode (FOP default: 0.49 s sequential, 0.22 s / 0.15 s at 4 / 8
  threads). FOP's default configuration uses the 14 standard PDF fonts and does not embed them, which is the cheapest
  possible font handling, and its PDFs then depend on the fonts available to the viewer.
- **Slower in parallel with the workstation GC** (0.61-0.77 s against 0.39-0.53 s for FOP with embedded fonts):
  workstation garbage collections pause every conversion in the process. Hosts that convert in parallel should use the
  server GC (`<ServerGarbageCollection>true</ServerGarbageCollection>` or `DOTNET_gcServer=1`; ASP.NET Core uses it by
  default).

### Cold command line (secondary)

One new process per document; wall clock from process start to exit, including JVM / .NET start-up and JIT. Sum of
the 53 per-file medians of 3 runs. Data: [`data/cold.csv`](data/cold.csv).

| | FOP default | FOP sys-fonts | Facturely command-line converter (.NET 10, ReadyToRun) |
|---|---:|---:|---:|
| Sum of per-file medians | 32.7 s | 46.7 s | 16.4 s |
| Median single file | 559 ms | 814 ms | 287 ms |

Notes on this table: XmlServer is a library and has no command line, so this row used the sample `Convert` tool of
the Facturely engine's portable .NET 10 package, published ReadyToRun (pre-compiled; the same tool compiled to IL only
took 31.8 s). It ran in evaluation mode with the installed Windows fonts, was an earlier development build than the
warm tables (November 23, before the last optimisation rounds), and ran at a lower background load (10-21 %) than
the FOP series (18-32 %). Start-up dominates these times; they say little about conversion speed itself.

## Environment

| | |
|---|---|
| CPU | AMD Ryzen 7 7700, 8 cores / 16 threads, 3.8 GHz base |
| RAM | 32 GB |
| OS | Windows 11 Pro, version 10.0.26200, x64 |
| Disk | Local SSD; inputs and outputs on the local disk |
| Apache FOP | 2.10, `fop-2.10-bin.zip` from archive.apache.org, SHA-512 verified against the published `.sha512` |
| Java | Eclipse Temurin 21.0.13.1+2 (64-bit HotSpot), **default JVM flags** (G1 GC, heap sized by the JVM). The harness is compiled with `javac --release 8`. |
| Facturely.XmlServer | Facturely.XmlServer development build of November 24, 2026, `lib/net8.0` and `lib/net10.0` |
| .NET | .NET 8.0.31 and .NET 10.0.12 runtimes, x64; SDK 10.0.401. Tiered JIT with dynamic PGO (the defaults). |
| Python | Python 3 with `pypdf` (page counts and output checks only) |

Measured on November 24, 2026.

## File set

The input is every `.fo` file under `examples/fo/` of the Apache FOP 2.10 binary distribution, except one:
**53 files**, listed in [`data/fileset.txt`](data/fileset.txt) (paths relative to the `fop` folder of the archive).
The documents are 1-18 pages long; one pass produces 227 pages with FOP and 213 with Facturely.XmlServer.

| Excluded | Why |
|---|---|
| `examples/fo/advanced/cid-fonts.fo` | FOP 2.10 refuses it: the file has a DOCTYPE declaration and FOP's XML parser runs with `disallow-doctype-decl`. (Facturely converts it.) |

Notes on files in the set:

- `advanced/giro.fo` refers to `mk1logo.tif`, which is not in the distribution. Both engines report the missing image
  and produce the page without it.
- `advanced/bleed-and-crop-marks.fo` and `advanced/rounded-corners.fo` use FOP extensions (`fox:`); see
  [Output equivalence](#output-equivalence).
- `examples/embedding`, `examples/plan` and `examples/mathml` are not plain XSL-FO examples and were not used.

The Apache FOP examples are not copied into this repository; `scripts/get-fop.ps1` downloads the official archive.

## Method

**Harnesses.** Both time the full conversion of one document: reading and parsing the FO file, layout, and writing the
PDF to disk.

- **FOP** ([`scripts/FopBench.java`](scripts/FopBench.java)): one JVM. One `FopFactory` per input folder (base URI =
  that folder, so relative image references resolve as with `fop.bat`), created before the first round; a new `Fop`
  per document. A JAXP identity transform feeds the FO file into `fop.getDefaultHandler()`; output goes to a buffered
  file stream.
- **Facturely.XmlServer** ([`scripts/XsBench/`](scripts/XsBench/Program.cs)): one `FacturelyService` instance for the
  whole process, as a server keeps it. Each document goes through
  `ConvertFileAsync(path, new ConvertOptions { Format = "pdf", Trust = TemplateTrust.BuiltIn })` and the PDF bytes are
  written to disk inside the timed call. `Trust = BuiltIn` (trusted content) is needed because the FOP samples refer to
  images with `../graphics/...`, outside the document's folder, which the `User` sandbox does not allow.

**Output settings.** Plain PDF for both: no PDF/A, no tagging, no encryption. Page settings come from the FO files.
Fonts are the one setting that cannot be made identical, so FOP runs in two configurations:

- **FOP default**: no configuration file. The 14 standard PDF fonts (Helvetica, Times, Courier ...), **not embedded**.
- **FOP sys-fonts**: [`scripts/fop-sysfonts.xconf`](scripts/fop-sysfonts.xconf) maps Helvetica / sans-serif,
  Times / serif and Courier / monospace to the Windows TrueType fonts Arial, Times New Roman and Courier New from
  `C:\Windows\Fonts`, **embedded as subsets**. This is what Facturely does with these families, so it is the
  like-for-like configuration. Symbol and ZapfDingbats stay base-14 in FOP.
- **Facturely.XmlServer**: default behaviour, font folder `C:\Windows\Fonts`. The standard PDF font names resolve to
  the same TrueType fonts (plus fallback fonts for missing glyphs), all embedded as subsets.

[`data/pages.csv`](data/pages.csv) lists pages, size and fonts (embedded or not) of every output.

**Rounds.** Every series runs in a process of its own: 1 warm-up round over all 53 files, then 15 timed rounds. The
time of a round is the wall time for the whole list.

- Sequential series report the median of rounds 6-10. The .NET tiered JIT and FOP's JIT both keep getting faster over
  the first rounds.
- Parallel series report the median of rounds 11-15, because the server-GC series were still speeding up at round 10.
  The same window is used for FOP's parallel series, which also kept speeding up.
- The other window is printed by `analyze.py` as well. Sequentially it changes little (rounds 11-15: FOP default 0.43,
  FOP sys-fonts 1.14, XmlServer 0.83-0.87 workstation GC, 0.74 server GC). In parallel, rounds 6-10 are clearly slower
  for both engines (FOP sys-fonts 0.59 / 0.53 s at 4 / 8 threads; XmlServer server GC 0.49-0.60 / 0.50-0.62 s). With
  that shorter warm-up, XmlServer with the server GC is ahead of FOP sys-fonts at 4 threads but not at 8.

**Parallelism.** 1, 4 and 8 conversions at a time over the same list.

- XmlServer: one `FacturelyService`; N tasks take documents from the shared list.
- FOP default: the factories are shared by all N threads of a fixed thread pool.
- FOP sys-fonts: per-thread factories, see [FOP thread-safety note](#fop-thread-safety-note).

**Garbage collector.** XmlServer series run with the workstation GC (the default for console apps) and with the
server GC (`DOTNET_gcServer=1`). FOP runs with its JVM's default collector (G1). Neither engine was otherwise tuned.

**Machine load.** The machine was not idle during the published runs: unrelated background jobs used 23-33 % of the
total CPU before each series (the `cpu_load_before` column of `data/results.csv`). Each script waits up to 10 minutes
for the load to drop below 35 % and records it. The series ran one after another in one session, so all of them
saw similar load, but absolute times are somewhat pessimistic for both engines and the sequential and parallel numbers
should be compared within this run, not with runs on other machines.

## Output equivalence

Every conversion in every series succeeded (no failures in `data/results.csv`), and no output is empty or loses text. The PDFs are not identical, and the timings
compare the time each engine took to produce its own output from the same input:

- **Page counts**: FOP 227 pages per pass (226 with sys-fonts), Facturely.XmlServer 213. Eleven documents differ by
  one to three pages (`basic/extensive`, `basic/hyphen`, `basic/images`, `basic/link`, `basic/list`,
  `basic/pdfoutline`, `basic/readme`, `footnotes/simple`, `markers/hide`, `tables/borders`: fewer pages with
  Facturely; `tables/keep`: one more). Most of this comes from the default font size below.
- **Values the XSL-FO specification leaves to the processor** differ:

  | | Apache FOP | Facturely |
  |---|---|---|
  | Default font size when none is set | 12 pt | 10 pt |
  | Page size when `page-width` / `page-height` are missing | 8.26 x 11 in | A4 |
  | Border width `medium` | 1 pt | 3 pt |

- **FOP extensions (`fox:`) are not supported** by Facturely: `advanced/bleed-and-crop-marks.fo` comes out without the
  crop marks and colour bars that FOP draws.
- The Facturely outputs are byte-identical (apart from the trailer `/ID`) between .NET 8 and .NET 10, between the
  workstation and server GC, and between sequential and parallel runs (`scripts/compare-noid.py`).

## FOP thread-safety note

With a configuration file, a `FopFactory` of FOP 2.10 is **not safe to share across threads**: when two documents start
at the same moment on one configured factory, the renderer configuration (a Xerces DOM) is read concurrently and
some conversions fail with `IllegalArgumentException: type: -1` or `NullPointerException`. Creating several configured
factories at the same moment also failed. For the FOP sys-fonts parallel series each worker thread therefore has its own
factories (`FopBench -perthread`), all created one after another before the first round. With that, all conversions
succeed. FOP default (no configuration file) shares one factory per folder across threads without errors.

## How to reproduce

Requirements: Windows (the scripts use PowerShell and the Windows CPU counter; `fop-sysfonts.xconf` points to
`C:\Windows\Fonts`), a Java 21 runtime and a JDK 11 or later (`java` / `javac` on PATH or passed as parameters), the
.NET SDK 10 with the .NET 8 and .NET 10 runtimes, and Python 3 with `pypdf` (`pip install pypdf`).

1. **Download Apache FOP 2.10 and verify it.** The script downloads `fop-2.10-bin.zip` and its `.sha512` from
   <https://archive.apache.org/dist/xmlgraphics/fop/binaries/>, checks the SHA-512 and unpacks to `downloads/`:

   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\get-fop.ps1
   ```

   Expected SHA-512: `cb79831948bbc8d637a76cefc3e626b8e3b3b2c0eae48c641f3cf55a777d6fc904021b777ac96787c94d30756483a83f152fb6950f0c4b954dd4654b57027baa`

2. **Obtain Facturely.XmlServer.** A trial is available at <https://facturely.io>. You need `Facturely.XmlServer.dll`
   for `net8.0` and `net10.0` (the `lib/net8.0` and `lib/net10.0` folders of the package).

3. **Set the licence key**, or run without it in evaluation mode (the output then carries an evaluation watermark,
   which adds a little work per page; the published runs used a licensed instance):

   ```powershell
   $env:XP_LICENSE_KEY = '<your key>'
   $env:XS_FONTS = 'C:\Windows\Fonts'      # optional, this is the default
   ```

4. **Build the harnesses, write the file list and run every series:**

   ```powershell
   .\scripts\build.ps1 -XsDll8 <package>\lib\net8.0\Facturely.XmlServer.dll -XsDll10 <package>\lib\net10.0\Facturely.XmlServer.dll
   .\scripts\make-list.ps1
   .\scripts\run-all.ps1
   ```

   All paths default to folders inside the repository (`downloads\`, `work\`); every script takes them as parameters
   (`-FopHome`, `-Work`, `-List`, `-Results`, `-Java`, `-Javac`). Outputs go to `work\results\{fop,wks,srv}`.

5. **Make the tables:**

   ```powershell
   python -I scripts\analyze.py work\results --csv work\results.csv
   python -I scripts\pdfinfo.py work\pages.csv fop-default=work\results\fop\out-fop fop-sysfonts=work\results\fop\out-fop-sysfonts xmlserver=work\results\wks\out-xmlserver-net8
   python -I scripts\compare-noid.py work\results\wks\out-xmlserver-net8 work\results\srv\out-xmlserver-net10-p8
   ```

6. **Cold command line (optional):**

   ```powershell
   .\scripts\cold.ps1 -CliExe <path>\Convert.exe -CliArgs '{in} -output {out}'
   ```

   Without `-CliExe` only the two FOP series run. In the published table the FOP and Facturely cold series ran one
   after the other in the same session; the script alternates the engines per file instead.

## Repository contents

| Path | What |
|---|---|
| `scripts/get-fop.ps1` | Downloads Apache FOP 2.10, verifies the SHA-512, unpacks it |
| `scripts/build.ps1` | Builds `FopBench` (Java) and `XsBench` (.NET 8 / .NET 10) |
| `scripts/make-list.ps1` | Writes the list of absolute input paths from `data/fileset.txt` |
| `scripts/run-all.ps1` | Runs every warm series (1 / 4 / 8 threads, workstation / server GC) |
| `scripts/run-xs.ps1` | Runs one set of series (used by `run-all.ps1`) |
| `scripts/cold.ps1` | Cold command-line series |
| `scripts/common.ps1` | CPU load sampling and process timing helpers |
| `scripts/FopBench.java` | FOP harness |
| `scripts/XsBench/` | Facturely.XmlServer harness (references the DLL by path) |
| `scripts/fop-sysfonts.xconf` | FOP configuration for the sys-fonts series |
| `scripts/analyze.py` | Tables from `data/results.csv` or from a run folder |
| `scripts/pdfinfo.py` | Pages, size and fonts of output PDFs |
| `scripts/compare-noid.py` | Byte comparison of two folders of PDFs with the trailer `/ID` masked |
| `data/results.csv` | Every timing of the published warm runs |
| `data/cold.csv` | Per-file medians of the cold command-line runs |
| `data/pages.csv` | Pages, size and fonts of every output of one pass |
| `data/fileset.txt` | The 53 input files |

### Data dictionary

`data/results.csv`, one row per conversion plus one `_wall` row per round:

| Column | Meaning |
|---|---|
| `engine` | `fop-default`, `fop-sysfonts`, `xmlserver-net8`, `xmlserver-net10` |
| `gc` | `wks` (workstation) or `srv` (server) for XmlServer; empty for FOP |
| `threads` | conversions at a time: 1, 4 or 8 |
| `round` | `warmup1`, then timed rounds `1`-`15` |
| `file` | input file (`folder/name.fo`), or `_wall` for the wall time of the whole round |
| `ms` | milliseconds. For a file row: the time of that conversion (in parallel series this includes waiting for shared resources). For `_wall`: the round's wall time. |
| `ok` | 1 = converted, 0 = failed (there are no failures) |
| `cpu_load_before` | total machine CPU load in percent, sampled before the series started |

`data/cold.csv`: `file`, and the median of 3 runs in milliseconds for `fop_default_ms`, `fop_sysfonts_ms` and
`facturely_cli_ms`.

`data/pages.csv`: `engine`, `pdf`, `pages`, `bytes`, number of embedded and non-embedded fonts, font names
(`*` = embedded). The `xmlserver` rows are the .NET 8 outputs; all other XmlServer outputs are identical to them.

## Caveats

- These are **small documents** (1-18 pages, FOP's feature demos). The results say little about large documents
  (hundreds of pages, long tables), where layout dominates and per-document overhead matters less.
- **One machine, Windows only, under background load.**
- The outputs are not identical (see [Output equivalence](#output-equivalence)).
- Facturely.XmlServer was measured as a development build; numbers for released versions may differ.

## Changelog

- **2026-11-24**: first publication. Numbers measured on the development build named above, after several rounds
  of performance work on the engine in November 2026. The main-branch build from before the last two rounds, measured
  in the same session, was about 1.3x slower sequentially (1.14-1.18 s with the workstation GC).

## License

The scripts, harnesses, data and this README are released under the [MIT License](LICENSE).

**Third-party software.** Apache FOP and its example documents are licensed under the
[Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0). They are **not included** in this repository;
`scripts/get-fop.ps1` downloads them from the Apache archive. The FOP harness links against the FOP jars at build and
run time only. Facturely.XmlServer is commercial software and is not included; obtain it from <https://facturely.io>.
Apache FOP is a trademark of The Apache Software Foundation; this benchmark is not affiliated with or endorsed by it.
