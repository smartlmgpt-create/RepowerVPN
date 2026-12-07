package io.polyvpn;

import android.content.Context;
import android.content.SharedPreferences;
import java.io.File;
import java.io.PrintWriter;
import java.io.StringWriter;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

/**
 * Captures any uncaught exception, writes a full stack trace to the app's
 * external files dir (visible with any file manager) and to SharedPreferences,
 * then delegates to the previous handler so the system dialog still appears.
 */
public final class CrashGuard {

    private CrashGuard() {}

    public static void install(Context ctx) {
        final Thread.UncaughtExceptionHandler previous =
                Thread.getDefaultUncaughtExceptionHandler();
        if (previous instanceof Guard) {
            return; // already installed
        }
        Thread.setDefaultUncaughtExceptionHandler(new Guard(ctx.getApplicationContext(), previous));
    }

    /** Returns the last saved crash report, or "" if none. */
    public static String lastReport(Context ctx) {
        try {
            return ctx.getSharedPreferences("crashguard", Context.MODE_PRIVATE)
                    .getString("last", "");
        } catch (Throwable t) {
            return "";
        }
    }

    private static final class Guard implements Thread.UncaughtExceptionHandler {
        private final Context app;
        private final Thread.UncaughtExceptionHandler previous;

        Guard(Context app, Thread.UncaughtExceptionHandler previous) {
            this.app = app;
            this.previous = previous;
        }

        @Override
        public void uncaughtException(Thread thread, Throwable throwable) {
            try {
                save(thread, throwable);
            } catch (Throwable ignored) {
                // never let the reporter itself crash
            }
            if (previous != null) {
                previous.uncaughtException(thread, throwable);
            }
        }

        private void save(Thread thread, Throwable throwable) {
            StringWriter sw = new StringWriter();
            PrintWriter pw = new PrintWriter(sw);
            pw.println("=== Repower crash report ===");
            pw.println("time: " + new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US)
                    .format(new Date()));
            pw.println("thread: " + thread.getName());
            pw.println("version: 5.1.2 (58) package: " + app.getPackageName());
            pw.println("thread.dump:");
            throwable.printStackTrace(pw);
            String report = sw.toString();

            File dir = app.getExternalFilesDir(null);
            if (dir == null) dir = app.getFilesDir();
            if (dir != null) {
                File out = new File(dir, "crash-latest.txt");
                PrintWriter fp = null;
                try {
                    fp = new PrintWriter(out, "UTF-8");
                    fp.print(report);
                    fp.flush();
                } catch (Throwable t) {
                    // ignore
                } finally {
                    if (fp != null) fp.close();
                }
            }

            SharedPreferences.Editor ed =
                    app.getSharedPreferences("crashguard", Context.MODE_PRIVATE).edit();
            String trimmed = report.length() > 60000 ? report.substring(0, 60000) : report;
            ed.putString("last", trimmed).apply();
        }
    }
}
