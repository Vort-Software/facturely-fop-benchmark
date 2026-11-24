// Warm in-process benchmark harness for Apache FOP 2.10.
// One JVM; one FopFactory per input folder (base URI = that folder, so relative references resolve as on the command line),
// created once and shared by all threads; a new Fop per file.
//
// Build: javac --release 8 -cp "<fop>/build/*;<fop>/lib/*" -d classes FopBench.java
// Run:   java -cp "classes;<fop>/build/*;<fop>/lib/*" FopBench <list.txt> <outdir> <warmup> <rounds> <results.csv> [fop.xconf] [-parallel N] [-perthread]
// list.txt: one absolute .fo path per line.
// -parallel N: N conversions at a time over the list (a fixed thread pool); each round also gets a "_wall" row with the wall time of
// the whole list (throughput). Without it the files run one after another on the main thread.
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.*;
import javax.xml.transform.*;
import javax.xml.transform.sax.SAXResult;
import javax.xml.transform.stream.StreamSource;
import org.apache.fop.apps.*;

public class FopBench {
    static final ConcurrentHashMap<String, FopFactory> factories = new ConcurrentHashMap<>();
    // -perthread: every worker thread has its own set of factories (worker index -> folder -> factory)
    static boolean perThread;
    static final java.util.concurrent.atomic.AtomicInteger workers = new java.util.concurrent.atomic.AtomicInteger();
    static final ThreadLocal<Integer> worker = ThreadLocal.withInitial(workers::getAndIncrement);
    static final ThreadLocal<TransformerFactory> tfs = ThreadLocal.withInitial(TransformerFactory::newInstance);
    static File conf;

    public static void main(String[] a) throws Exception {
        if (a.length < 5) { System.err.println("usage: FopBench list.txt outdir warmup rounds results.csv [fop.xconf] [-parallel N] [-perthread]"); System.exit(2); }
        long t0 = System.nanoTime();
        List<String> files = new ArrayList<>();
        for (String l : Files.readAllLines(Paths.get(a[0]), StandardCharsets.UTF_8)) if (!l.trim().isEmpty()) files.add(l.trim());
        File outDir = new File(a[1]); outDir.mkdirs();
        int warm = Integer.parseInt(a[2]), rounds = Integer.parseInt(a[3]);
        int par = 1;
        for (int i = 5; i < a.length; i++) {
            if (a[i].equals("-parallel")) par = Integer.parseInt(a[++i]);
            else if (a[i].equals("-perthread")) perThread = true;
            else conf = new File(a[i]);
        }
        String mode = par == 1 ? "warm" : "parallel" + par;
        // the factories are created up front, one after another, as a server creates its factory at start-up: FOP's
        // configuration loading is not safe when several factories are created at the same time (with a config file
        // concurrent creation fails with "font without font-triplet" / DOM NullPointerExceptions)
        // -perthread (used for the sys-fonts parallel runs): FOP 2.10 reads the renderer part of the configuration DOM when a
        // document starts, and two documents starting at the same moment on one FopFactory with a configuration file fail
        // (IllegalArgumentException "type: -1" / NullPointerException in the Xerces DOM). Each worker then gets its own factories.
        for (int w = 0; w < (perThread ? par : 1); w++)
            for (String f : files) factory(new File(f).getParentFile(), w);
        ExecutorService pool = par > 1 ? Executors.newFixedThreadPool(par) : null;
        System.out.printf(Locale.ROOT, "java %s, cores %d, init ms: %.1f%n", System.getProperty("java.version"),
            Runtime.getRuntime().availableProcessors(), (System.nanoTime() - t0) / 1e6);
        try (PrintWriter csv = new PrintWriter(new OutputStreamWriter(new FileOutputStream(a[4]), StandardCharsets.UTF_8))) {
            csv.println("engine,mode,round,file,ms,ok");
            for (int r = 0; r < warm + rounds; r++) {
                String round = r >= warm ? String.valueOf(r - warm + 1) : "warmup" + (r + 1);
                double[] ms = new double[files.size()];
                boolean[] ok = new boolean[files.size()];
                long w0 = System.nanoTime();
                if (pool == null) {
                    for (int i = 0; i < files.size(); i++) { long s = System.nanoTime(); ok[i] = convert(files.get(i), outDir); ms[i] = (System.nanoTime() - s) / 1e6; }
                } else {
                    List<Future<?>> fs = new ArrayList<>();
                    for (int i = 0; i < files.size(); i++) {
                        final int k = i;
                        fs.add(pool.submit(() -> { long s = System.nanoTime(); ok[k] = convert(files.get(k), outDir); ms[k] = (System.nanoTime() - s) / 1e6; }));
                    }
                    for (Future<?> f : fs) f.get();
                }
                double wall = (System.nanoTime() - w0) / 1e6, sum = 0;
                for (int i = 0; i < files.size(); i++) {
                    sum += ms[i];
                    csv.printf(Locale.ROOT, "fop,%s,%s,%s,%.3f,%d%n", mode, round, name(new File(files.get(i))), ms[i], ok[i] ? 1 : 0);
                }
                csv.printf(Locale.ROOT, "fop,%s,%s,_wall,%.3f,1%n", mode, round, wall);
                csv.flush();
                System.out.printf(Locale.ROOT, "%s wall ms: %.1f  sum ms: %.1f%n", round, wall, sum);
            }
        }
        if (pool != null) pool.shutdown();
    }

    static String name(File in) { return in.getParentFile().getName() + "/" + in.getName(); }

    static FopFactory factory(File dir) { return factory(dir, perThread ? worker.get() : 0); }

    static FopFactory factory(File dir, int w) {
        return factories.computeIfAbsent(w + "|" + dir.getPath(), k -> {
            try {
                return conf != null ? FopFactory.newInstance(dir.toURI(), new FileInputStream(conf)) : FopFactory.newInstance(dir.toURI());
            } catch (Exception e) { throw new RuntimeException(e); }
        });
    }

    static boolean convert(String f, File outDir) {
        File in = new File(f);
        String name = name(in);
        File out = new File(outDir, name.substring(0, name.lastIndexOf('.')).replace('/', '_') + ".pdf");
        try {
            FopFactory ff = factory(in.getParentFile());
            try (OutputStream os = new BufferedOutputStream(new FileOutputStream(out))) {
                FOUserAgent ua = ff.newFOUserAgent();
                Fop fop = ff.newFop(MimeConstants.MIME_PDF, ua, os);
                Transformer t = tfs.get().newTransformer();
                t.transform(new StreamSource(in), new SAXResult(fop.getDefaultHandler()));
            }
            return true;
        } catch (Exception ex) { System.err.println(f + ": " + ex); return false; }
    }
}
