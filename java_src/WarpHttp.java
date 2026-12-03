package io.polyvpn;

import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.net.Socket;
import java.net.URL;
import java.util.Iterator;

import javax.net.SocketFactory;
import javax.net.ssl.SSLSocket;
import javax.net.ssl.SSLSocketFactory;

/**
 * WARP identity relay — Cloudflare WARP account API (api.cloudflareclient.com) for the JS side.
 *
 * The WebView UI asks for this through AppBridge.warpReq(id,url,method,body,headersJson):
 *   POST   /v0a4471/reg            register a device (WireGuard Curve25519 key)
 *   PATCH  /v0a4471/reg/<id>       switch the fresh account on ({\"warp_enabled\":true})
 *
 * PATCH is the reason this class exists: Android's HttpURLConnection rejects any method
 * outside its fixed whitelist ("Invalid HTTP method: PATCH"), so the request is written on a
 * raw TLS socket by hand. The TLS layer reuses NotifyJob.ssl() (the app's own root store) when
 * the activity is around, otherwise the platform default — Cloudflare's certificate is public
 * anyway; the extra roots only help on networks with private CAs.
 *
 * Routing (same idea as MainActivity$Bridge$10): while the VPN is connected the request goes
 * through the tunnel's loopback HTTP proxy 127.0.0.1:10809 first — on a filtered line the WARP
 * API host answers only from inside the tunnel; direct stays the fallback and the first choice
 * when nothing is connected. The first route that returns ANY HTTP answer (200/4xx/5xx) wins:
 * a status code from Cloudflare carries more information than the timeout of the next route.
 *
 * The answer is delivered to the page with
 *   window.__warpResp(id, code, body, err)
 * where code is 0 when no HTTP answer was read and err describes the transport failure.
 */
public final class WarpHttp implements Runnable {

    private static final String HOST = "api.cloudflareclient.com";
    private static final int HTTPS_PORT = 443;
    private static final int PROXY_PORT = 10809;           /* Xray http-in of the running core */
    private static final int CONNECT_TIMEOUT = 10000;      /* socket / CONNECT tunnel */
    private static final int READ_TIMEOUT = 15000;
    private static final int MAX_BODY = 4 * 1024 * 1024;   /* same cap as Bridge$10 */

    private static final String UA = "WARP for Android";
    private static final String CLIENT_VERSION = "a-6.35-4471";

    private final String id, url, method, body, extraHeaders;

    public WarpHttp(String id, String url, String method, String body, String extraHeaders) {
        this.id = id == null ? "" : id;
        this.url = url == null ? "" : url;
        this.method = (method == null || method.length() == 0) ? "GET" : method.toUpperCase();
        this.body = body == null ? "" : body;
        this.extraHeaders = extraHeaders == null ? "" : extraHeaders;
    }

    @Override
    public void run() {
        int code = 0;
        String out = "";
        String err = "";
        /* tunnel first only while a config is actually connected (VpnSvc.state) */
        boolean vpnUp = false;
        try {
            String st = VpnSvc.state;
            vpnUp = st != null && st.startsWith("connected");
        } catch (Throwable t) {
            vpnUp = false;
        }
        for (int attempt = 0; attempt < 2; attempt++) {
            boolean viaProxy = vpnUp ? (attempt == 0) : (attempt == 1);
            try {
                String[] r = doRequest(viaProxy);
                code = Integer.parseInt(r[0]);
                out = r[1];
                err = "";
                break;                               /* any real HTTP answer wins */
            } catch (Throwable t) {
                err = t.getClass().getSimpleName() + ": " + (t.getMessage() == null ? "" : t.getMessage());
                if (err.length() > 180) err = err.substring(0, 180);
                VpnSvc.log("warp " + method + " " + (viaProxy ? "vpn" : "direct") + " failed: " + err);
            }
        }
        if (code == 0) err = err.length() == 0 ? "no connection" : err;
        reply(code, out, err);
    }

    /** @return {"<code>", "<body>"} */
    private String[] doRequest(boolean viaProxy) throws Exception {
        URL u = new URL(url);
        String host = u.getHost();
        int port = u.getPort() > 0 ? u.getPort() : HTTPS_PORT;
        String path = u.getFile();
        if (path == null || path.length() == 0) path = "/";

        Socket base;
        if (viaProxy) {
            base = new Socket();
            base.connect(new InetSocketAddress("127.0.0.1", PROXY_PORT), CONNECT_TIMEOUT);
            base.setSoTimeout(READ_TIMEOUT);
            connectThroughProxy(base, host, port);
        } else {
            base = new Socket();
            base.connect(new InetSocketAddress(InetAddress.getByName(host), port), CONNECT_TIMEOUT);
            base.setSoTimeout(READ_TIMEOUT);
        }

        SSLSocket tls;
        try {
            SSLSocketFactory f = null;
            try {
                android.content.Context ctx = MainActivity.current;
                if (ctx != null) f = NotifyJob.ssl(ctx).getSocketFactory();
            } catch (Throwable ignore) {
                f = null;
            }
            if (f == null) f = (SSLSocketFactory) SSLSocketFactory.getDefault();
            tls = (SSLSocket) f.createSocket(base, host, port, true);
        } catch (Throwable t) {
            try { base.close(); } catch (Throwable ignore) {}
            throw t;
        }
        try {
            tls.startHandshake();
            writeRequest(tls, host, path);
            return readResponse(tls);
        } finally {
            try { tls.close(); } catch (Throwable ignore) {}
        }
    }

    /** HTTP CONNECT tunnel over the loopback Xray proxy, then hand the socket to TLS. */
    private void connectThroughProxy(Socket s, String host, int port) throws Exception {
        String req = "CONNECT " + host + ":" + port + " HTTP/1.1\r\n"
                + "Host: " + host + ":" + port + "\r\n"
                + "User-Agent: " + UA + "\r\n\r\n";
        OutputStream os = s.getOutputStream();
        os.write(req.getBytes("UTF-8"));
        os.flush();
        InputStream is = s.getInputStream();
        ByteArrayOutputStream head = new ByteArrayOutputStream();
        byte[] buf = new byte[512];
        int prev = -1, n;
        while ((n = is.read(buf)) > 0) {
            head.write(buf, 0, n);
            int last = head.size() - 1;
            if (last >= 3 && head.toByteArray()[last] == '\n') {
                /* crude but sufficient: stop at CRLFCRLF */
                byte[] h = head.toByteArray();
                for (int i = 3; i <= last; i++) {
                    if (h[i] == '\n' && h[i - 1] == '\r' && h[i - 2] == '\n' && h[i - 3] == '\r') {
                        n = -1;
                        break;
                    }
                }
                if (n == -1) break;
            }
            prev = n;
        }
        String status = new String(head.toByteArray(), "UTF-8");
        if (!status.startsWith("HTTP/1.1 200") && !status.startsWith("HTTP/1.0 200")) {
            throw new Exception("proxy CONNECT refused: " + firstLine(status));
        }
    }

    private void writeRequest(Socket s, String host, String path) throws Exception {
        StringBuilder h = new StringBuilder();
        h.append(method).append(' ').append(path).append(" HTTP/1.1\r\n");
        h.append("Host: ").append(host).append("\r\n");
        h.append("User-Agent: ").append(UA).append("\r\n");
        h.append("cf-client-version: ").append(CLIENT_VERSION).append("\r\n");
        h.append("Accept: application/json\r\n");
        h.append("Connection: close\r\n");
        if (body.length() > 0) {
            h.append("Content-Type: application/json; charset=UTF-8\r\n");
            h.append("Content-Length: ").append(body.getBytes("UTF-8").length).append("\r\n");
        }
        if (extraHeaders.length() > 0) {
            try {
                JSONObject ex = new JSONObject(extraHeaders);
                Iterator<String> keys = ex.keys();
                while (keys.hasNext()) {
                    String k = keys.next();
                    String v = String.valueOf(ex.opt(k));
                    /* never let a caller smuggle a second request line or a body boundary */
                    if (k.contains("\r") || k.contains("\n") || v.contains("\r") || v.contains("\n")) continue;
                    h.append(k).append(": ").append(v).append("\r\n");
                }
            } catch (Throwable ignore) {
            }
        }
        h.append("\r\n");
        OutputStream os = s.getOutputStream();
        os.write(h.toString().getBytes("UTF-8"));
        if (body.length() > 0) os.write(body.getBytes("UTF-8"));
        os.flush();
    }

    /** Reads the whole answer (Connection: close). Handles Content-Length and chunked bodies. */
    private String[] readResponse(Socket s) throws Exception {
        InputStream is = s.getInputStream();
        ByteArrayOutputStream raw = new ByteArrayOutputStream();
        byte[] buf = new byte[8192];
        int n, total = 0;
        while ((n = is.read(buf)) > 0) {
            raw.write(buf, 0, n);
            total += n;
            if (total > MAX_BODY + 16384) break;
        }
        byte[] all = raw.toByteArray();

        int split = -1;
        for (int i = 0; i + 3 < all.length; i++) {
            if (all[i] == '\r' && all[i + 1] == '\n' && all[i + 2] == '\r' && all[i + 3] == '\n') {
                split = i;
                break;
            }
        }
        if (split < 0) throw new Exception("malformed HTTP answer");
        String head = new String(all, 0, split, "UTF-8");
        String statusLine = head.split("\r\n")[0];
        int code = 0;
        try {
            String[] parts = statusLine.trim().split("\\s+");
            code = Integer.parseInt(parts[1]);
        } catch (Throwable ignore) {
        }

        byte[] bodyBytes = new byte[all.length - (split + 4)];
        System.arraycopy(all, split + 4, bodyBytes, 0, bodyBytes.length);

        boolean chunked = head.toLowerCase().contains("transfer-encoding: chunked");
        int contentLength = -1;
        int clenIdx = head.toLowerCase().indexOf("content-length:");
        if (!chunked && clenIdx >= 0) {
            try {
                String tail = head.substring(clenIdx + 15).split("\r\n")[0].trim();
                contentLength = Integer.parseInt(tail);
            } catch (Throwable ignore) {
            }
        }
        String bodyStr;
        if (chunked) {
            bodyStr = new String(dechunk(bodyBytes), "UTF-8");
        } else if (contentLength >= 0 && contentLength <= bodyBytes.length) {
            bodyStr = new String(bodyBytes, 0, contentLength, "UTF-8");
        } else {
            bodyStr = new String(bodyBytes, "UTF-8");
        }
        if (bodyStr.length() > MAX_BODY) bodyStr = bodyStr.substring(0, MAX_BODY);
        return new String[]{String.valueOf(code), bodyStr};
    }

    /** RFC 7230 chunked transfer decoding (sizes in hex, CRLF separated, trailers ignored). */
    private static byte[] dechunk(byte[] in) throws Exception {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        int i = 0;
        while (i < in.length) {
            int eol = i;
            while (eol + 1 < in.length && !(in[eol] == '\r' && in[eol + 1] == '\n')) eol++;
            if (eol + 1 >= in.length) break;
            String sizeLine = new String(in, i, eol - i, "UTF-8").trim();
            int semi = sizeLine.indexOf(';');
            if (semi >= 0) sizeLine = sizeLine.substring(0, semi);
            int size;
            try {
                size = Integer.parseInt(sizeLine, 16);
            } catch (Throwable t) {
                throw new Exception("bad chunk size: " + sizeLine);
            }
            if (size == 0) break;
            i = eol + 2;
            if (i + size > in.length) size = in.length - i;
            out.write(in, i, size);
            i += size;
            i += 2;                                    /* CRLF after the chunk body */
        }
        return out.toByteArray();
    }

    private static String firstLine(String s) {
        if (s == null) return "";
        int i = s.indexOf('\n');
        return (i > 0 ? s.substring(0, i) : s).trim();
    }

    private void reply(int code, String body, String err) {
        try {
            MainActivity.js("window.__warpResp && window.__warpResp("
                    + JSONObject.quote(id) + ","
                    + code + ","
                    + JSONObject.quote(body == null ? "" : body) + ","
                    + JSONObject.quote(err == null ? "" : err) + ")");
        } catch (Throwable ignore) {
        }
    }
}
