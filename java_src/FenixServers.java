package io.polyvpn;

import org.json.JSONArray;
import org.json.JSONObject;

import java.net.Inet4Address;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.net.Socket;
import java.net.URL;
import java.util.AbstractMap;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;

import javax.net.ssl.SNIHostName;
import javax.net.ssl.SNIServerName;
import javax.net.ssl.SSLParameters;
import javax.net.ssl.SSLSocket;
import javax.net.ssl.SSLSocketFactory;

public class FenixServers {
    public static final String FASTEST = "fastest";
    private static final String LIST_URL =
            "https://firefox.settings.services.mozilla.com/v1/buckets/main/collections/vpn-serverlist/records";
    private static final long MAX_AGE_MS = 12L * 3600_000L;

    public static class Server {
        public String country;
        public String name;
        public String host;
        public String address;
        public int port;
        public long latencyMs = -1L;
    }

    public static Server getFastestServer() throws Exception {
        return getFastestServer(null);
    }

    public static Server getFastestServer(FenixStore store) throws Exception {
        String json = null;
        if (store != null) {
            String cached = store.serversJson();
            long age = System.currentTimeMillis() - store.serversAt();
            if (cached != null && cached.length() > 0 && age < MAX_AGE_MS) {
                json = cached;
            }
        }
        if (json == null) {
            URL url = new URL(LIST_URL);
            try (FenixHttp.Response r = FenixHttp.execute(new FenixHttp.Request(url, "GET"))) {
                if (r.code == 406) throw new FenixAuth.ChallengeNeeded(url.getHost());
                if (r.code < 200 || r.code >= 300) throw new Exception("Server list HTTP " + r.code);
                json = r.text();
                if (store != null && json.length() > 0) store.saveServers(json);
            } catch (FenixAuth.ChallengeNeeded ch) {
                throw ch;
            } catch (Exception e) {
                if (store != null && store.serversJson() != null) json = store.serversJson();
                else throw e;
            }
        }

        List<Server> list = parseServers(json);
        if (list.isEmpty()) throw new Exception("No servers found");

        final SSLSocketFactory factory = FenixRoots.socketFactory();
        ExecutorService pool = Executors.newFixedThreadPool(8);
        try {
            List<Future<Server>> futures = new ArrayList<>();
            for (final Server s : list) {
                futures.add(pool.submit(() -> {
                    InetAddress ip = firstV4(s.host);
                    if (ip != null) {
                        s.address = ip.getHostAddress();
                        long ms = handshakeMs(s.host, s.port, ip, factory, 3500);
                        s.latencyMs = ms;
                    }
                    return s;
                }));
            }

            Server best = null;
            for (Future<Server> f : futures) {
                try {
                    Server tested = f.get(6, TimeUnit.SECONDS);
                    if (tested.latencyMs > 0 && (best == null || tested.latencyMs < best.latencyMs)) {
                        best = tested;
                    }
                } catch (Exception ignored) {}
            }
            if (best != null) return best;
        } finally {
            pool.shutdownNow();
        }

        for (Server s : list) {
            InetAddress ip = firstV4(s.host);
            if (ip != null) {
                s.address = ip.getHostAddress();
                return s;
            }
        }
        return list.get(0);
    }

    private static List<Server> parseServers(String json) throws Exception {
        JSONObject root = new JSONObject(json);
        JSONArray data = root.optJSONArray("data");
        if (data == null) return new ArrayList<>();
        Map<String, Server> byCountry = new LinkedHashMap<>();

        for (int i = 0; i < data.length(); i++) {
            JSONObject rec = data.getJSONObject(i);
            JSONObject country = rec.optJSONObject("country");
            if (country == null) country = rec;
            String code = country.optString("code", "").toUpperCase();
            String cname = country.optString("name", "");
            if (code.length() == 0 || cname.toLowerCase().contains("anycast")) continue;
            JSONArray cities = country.optJSONArray("cities");
            if (cities == null) continue;

            boolean picked = false;
            for (int j = 0; j < cities.length() && !picked; j++) {
                JSONArray servers = cities.getJSONObject(j).optJSONArray("servers");
                if (servers == null) continue;
                for (int k = 0; k < servers.length() && !picked; k++) {
                    JSONObject s = servers.getJSONObject(k);
                    if (s.optBoolean("quarantined", false)) continue;
                    String host = s.optString("hostname", "");
                    int port = s.optInt("port", 443);
                    if (host.trim().length() > 0 && port > 0 && port <= 65535) {
                        Server srv = new Server();
                        srv.country = code;
                        srv.name = cname;
                        srv.host = host;
                        srv.port = port;
                        if (!byCountry.containsKey(code)) byCountry.put(code, srv);
                        picked = true;
                    }
                }
            }
        }
        return new ArrayList<>(byCountry.values());
    }

    private static InetAddress firstV4(String host) {
        try {
            InetAddress[] all = InetAddress.getAllByName(host);
            for (InetAddress a : all) if (a instanceof Inet4Address) return a;
            return all.length > 0 ? all[0] : null;
        } catch (Exception e) {
            return null;
        }
    }

    private static long handshakeMs(String host, int port, InetAddress ip, SSLSocketFactory factory, int timeoutMs) {
        try (Socket raw = new Socket()) {
            long start = System.nanoTime();
            raw.connect(new InetSocketAddress(ip, port), timeoutMs);
            raw.setSoTimeout(timeoutMs);
            try (SSLSocket tls = (SSLSocket) factory.createSocket(raw, host, port, false)) {
                SSLParameters p = tls.getSSLParameters();
                List<SNIServerName> names = new ArrayList<>();
                names.add(new SNIHostName(host));
                p.setServerNames(names);
                tls.setSSLParameters(p);
                tls.startHandshake();
            }
            return Math.max(1L, (System.nanoTime() - start) / 1_000_000L);
        } catch (Exception e) {
            return -1L;
        }
    }
}