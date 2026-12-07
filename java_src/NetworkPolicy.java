package io.polyvpn;

import android.util.Log;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.lang.reflect.Field;
import java.net.InetSocketAddress;
import java.net.Proxy;
import java.net.Socket;
import java.net.URL;
import java.net.URLConnection;

/** Routes app-owned HTTP traffic through Xray whenever the VPN is active or transitioning. */
public final class NetworkPolicy {
    private static final String TAG = "RepowerNetwork";
    private static final Proxy TUNNEL_PROXY =
            new Proxy(Proxy.Type.HTTP, new InetSocketAddress("127.0.0.1", 10809));

    private NetworkPolicy() {}

    /**
     * Unknown service state is treated as tunnel-required: callers must not silently go direct.
     */
    public static boolean requiresTunnel() {
        try {
            Class<?> service = Class.forName("io.polyvpn.VpnSvc");
            Field field = service.getDeclaredField("state");
            field.setAccessible(true);
            Object value = field.get(null);
            if (!(value instanceof String)) {
                Log.w(TAG, "VPN state unavailable; refusing direct network access");
                return true;
            }
            return !"disconnected".equals(value);
        } catch (ClassNotFoundException | NoSuchFieldException | IllegalAccessException | SecurityException e) {
            Log.w(TAG, "Could not read VPN state; refusing direct network access", e);
            return true;
        }
    }

    public static URLConnection openConnection(URL url, boolean tunnelExpected) throws IOException {
        if (url == null) throw new IOException("URL is missing");
        boolean throughTunnel = tunnelExpected || requiresTunnel();
        return url.openConnection(throughTunnel ? TUNNEL_PROXY : Proxy.NO_PROXY);
    }

    public static void connectSocket(Socket socket, String host, int port, int timeoutMs) throws IOException {
        if (socket == null || host == null || host.length() == 0
                || host.indexOf('\r') >= 0 || host.indexOf('\n') >= 0 || port < 1 || port > 65535) {
            throw new IOException("Invalid TCP target");
        }

        if (!requiresTunnel()) {
            socket.connect(new InetSocketAddress(host, port), timeoutMs);
            return;
        }

        String authority = host.indexOf(':') >= 0 && !host.startsWith("[")
                ? "[" + host + "]" : host;
        socket.connect(new InetSocketAddress("127.0.0.1", 10809), timeoutMs);
        socket.setSoTimeout(timeoutMs);
        OutputStream output = socket.getOutputStream();
        output.write(("CONNECT " + authority + ":" + port + " HTTP/1.1\r\n"
                + "Host: " + authority + ":" + port + "\r\n\r\n").getBytes("UTF-8"));
        output.flush();

        InputStream input = socket.getInputStream();
        ByteArrayOutputStream header = new ByteArrayOutputStream();
        int state = 0;
        while (header.size() < 16384) {
            int value = input.read();
            if (value < 0) throw new IOException("Proxy closed the CONNECT request");
            header.write(value);
            if ((state == 0 || state == 2) && value == '\r') {
                state++;
            } else if ((state == 1 || state == 3) && value == '\n') {
                state++;
                if (state == 4) break;
            } else {
                state = 0;
            }
        }
        if (state != 4) throw new IOException("Proxy response headers are too large");

        String response = new String(header.toByteArray(), "UTF-8");
        if (!response.startsWith("HTTP/1.1 200") && !response.startsWith("HTTP/1.0 200")) {
            throw new IOException("Proxy CONNECT refused");
        }
    }
}
