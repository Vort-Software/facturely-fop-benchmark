// Warm benchmark of Facturely.XmlServer: one FacturelyService for the whole process, as a server keeps it.
//   XsBench <list.txt> <outdir> <warmupRounds> <timedRounds> <results.csv> <label> [parallel=1]
// list.txt: one absolute .fo path per line. Each file -> plain PDF ("pdf" format, no PDF/A) with ConvertFileAsync; the resources folder
// is the folder of the file. Trust = BuiltIn (trusted content: relative paths like ../graphics/x.png resolve as on the command line;
// the User sandbox only allows files inside the resources folder).
// parallel=1: files one after another, the time of each file is recorded. parallel=N: N conversions at a time over the list; the
// round time is the wall time of the whole list (throughput).
// Environment: XP_LICENSE_KEY (licence key; none = evaluation mode: page images of the first 3 pages, timings not comparable), XS_FONTS (font folder, default C:\Windows\Fonts).
using System.Diagnostics;
using System.Runtime;
using System.Globalization;
using Facturely.XmlServer;

class XsBench
{
    static async Task<int> Main(string[] a)
    {
        if (a.Length < 6) { Console.Error.WriteLine("usage: XsBench list.txt outdir warmup rounds results.csv label [parallel]"); return 2; }
        CultureInfo.CurrentCulture = CultureInfo.InvariantCulture;
        string[] files = File.ReadAllLines(a[0]).Where(l => l.Trim().Length > 0).Select(l => l.Trim()).ToArray();
        string outDir = a[1];
        int warm = int.Parse(a[2]), rounds = int.Parse(a[3]);
        string label = a[5];
        int par = a.Length > 6 ? int.Parse(a[6]) : 1;
        Directory.CreateDirectory(outDir);
        Stopwatch init = Stopwatch.StartNew();
        FacturelyService service = new FacturelyService(new FacturelyOptions
        {
            FontsPath = Environment.GetEnvironmentVariable("XS_FONTS") ?? @"C:\Windows\Fonts",
            LicenseKey = Environment.GetEnvironmentVariable("XP_LICENSE_KEY"),
            FixedCreationTime = new DateTime(2009, 1, 1),
            Timeout = TimeSpan.FromMinutes(5),
        });
        init.Stop();
        Console.WriteLine($"runtime {Environment.Version}, x64={Environment.Is64BitProcess}, cores={Environment.ProcessorCount}, evaluation={service.Evaluation}, edition={service.Edition}, init ms {init.Elapsed.TotalMilliseconds:F1}, serverGC={GCSettings.IsServerGC}, DOTNET_GCDynamicAdaptationMode={Environment.GetEnvironmentVariable("DOTNET_GCDynamicAdaptationMode") ?? "-"}");
        ConvertOptions options = new ConvertOptions { Format = "pdf", Trust = TemplateTrust.BuiltIn };

        using StreamWriter csv = new StreamWriter(a[4], false);
        csv.WriteLine("engine,mode,round,file,ms,ok");
        string mode = par == 1 ? "warm" : "parallel" + par;
        for (int r = 0; r < warm + rounds; r++)
        {
            string round = r >= warm ? (r - warm + 1).ToString() : "warmup" + (r + 1);
            var times = new (string file, double ms, bool ok)[files.Length];
            Stopwatch wall = Stopwatch.StartNew();
            if (par == 1)
            {
                for (int i = 0; i < files.Length; i++)
                    times[i] = await One(service, options, files[i], outDir);
            }
            else
            {
                int next = -1;
                Task[] workers = Enumerable.Range(0, par).Select(_ => Task.Run(async () =>
                {
                    int i;
                    while ((i = Interlocked.Increment(ref next)) < files.Length)
                        times[i] = await One(service, options, files[i], outDir);
                })).ToArray();
                await Task.WhenAll(workers);
            }
            wall.Stop();
            foreach (var t in times)
                csv.WriteLine(string.Format(CultureInfo.InvariantCulture, "{0},{1},{2},{3},{4:F3},{5}", label, mode, round, t.file, t.ms, t.ok ? 1 : 0));
            csv.WriteLine(string.Format(CultureInfo.InvariantCulture, "{0},{1},{2},{3},{4:F3},{5}", label, mode, round, "_wall", wall.Elapsed.TotalMilliseconds, 1));
            csv.Flush();
            Console.WriteLine($"{round} wall ms: {wall.Elapsed.TotalMilliseconds:F1}  sum ms: {times.Sum(t => t.ms):F1}  failed: {times.Count(t => !t.ok)}");
        }
        return 0;
    }

    static async Task<(string, double, bool)> One(FacturelyService service, ConvertOptions options, string f, string outDir)
    {
        string folder = Path.GetFileName(Path.GetDirectoryName(f));
        string name = folder + "/" + Path.GetFileName(f);
        Stopwatch sw = Stopwatch.StartNew();
        bool ok;
        try
        {
            ConvertResult r = await service.ConvertFileAsync(f, options);
            ok = r.Success;
            if (ok) await File.WriteAllBytesAsync(Path.Combine(outDir, folder + "_" + Path.GetFileNameWithoutExtension(f) + ".pdf"), r.Pdf);
            else Console.Error.WriteLine(name + ": " + string.Join("; ", r.Errors.Select(e => e.Kind + " " + e.Text)));
        }
        catch (Exception ex) { ok = false; Console.Error.WriteLine(name + ": " + ex.Message); }
        sw.Stop();
        return (name, sw.Elapsed.TotalMilliseconds, ok);
    }
}
