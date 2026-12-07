package io.polyvpn;

import org.json.JSONArray;
import org.json.JSONObject;
import java.util.List;

public class FenixConfig {
    public static final String REMARKS = "mlm-fenix-v4";

    public static String buildTunnelConfig(FenixServers.Server server, String proxyPass, int localPort) throws Exception {
        String dialAddress = (server.address != null && server.address.length() > 0) ? server.address : server.host;

        JSONObject json = new JSONObject();
        json.put("remarks", REMARKS);
        json.put("log", new JSONObject().put("loglevel", "warning"));

        JSONArray inbounds = new JSONArray();
        inbounds.put(new JSONObject()
                .put("tag", "http-in")
                .put("listen", "127.0.0.1")
                .put("port", 10809)
                .put("protocol", "http")
                .put("settings", new JSONObject()));
        inbounds.put(new JSONObject()
                .put("tag", "socks-in")
                .put("listen", "127.0.0.1")
                .put("port", localPort > 0 ? localPort : 1080)
                .put("protocol", "socks")
                .put("settings", new JSONObject().put("auth", "noauth").put("udp", true)));
        inbounds.put(new JSONObject()
                .put("tag", "tun")
                .put("protocol", "tun")
                .put("settings", new JSONObject().put("name", "xray0").put("mtu", 1500))
                .put("sniffing", new JSONObject()
                        .put("enabled", true)
                        .put("destOverride", new JSONArray().put("http").put("tls").put("quic"))
                        .put("routeOnly", false)));
        json.put("inbounds", inbounds);

        JSONArray certArray = new JSONArray();
        for (List<String> pemLines : FenixRoots.xrayCertificates()) {
            certArray.put(new JSONObject().put("usage", "verify").put("certificate", new JSONArray(pemLines)));
        }

        JSONArray outbounds = new JSONArray();
        outbounds.put(new JSONObject()
                .put("tag", "fenix-out")
                .put("protocol", "http")
                .put("settings", new JSONObject()
                        .put("servers", new JSONArray().put(new JSONObject()
                                .put("address", dialAddress)
                                .put("port", server.port)))
                        .put("headers", new JSONObject().put("Proxy-Authorization", "Bearer " + proxyPass)))
                .put("streamSettings", new JSONObject()
                        .put("network", "tcp")
                        .put("security", "tls")
                        .put("sockopt", new JSONObject()
                                .put("tcpKeepAliveInterval", 25)
                                .put("tcpKeepAliveIdle", 30)
                                .put("tcpNoDelay", true))
                        .put("tlsSettings", new JSONObject()
                                .put("serverName", server.host)
                                .put("alpn", new JSONArray().put("h2"))
                                .put("fingerprint", "chrome")
                                .put("certificates", certArray))));
        outbounds.put(new JSONObject()
                .put("tag", "direct")
                .put("protocol", "freedom")
                .put("settings", new JSONObject().put("domainStrategy", "UseIP")));
        outbounds.put(new JSONObject()
                .put("tag", "block")
                .put("protocol", "blackhole")
                .put("settings", new JSONObject().put("response", new JSONObject().put("type", "http"))));
        outbounds.put(new JSONObject().put("tag", "dns").put("protocol", "dns"));
        json.put("outbounds", outbounds);

        json.put("dns", new JSONObject()
                .put("servers", new JSONArray()
                        .put("https://1.1.1.1/dns-query")
                        .put("https://8.8.8.8/dns-query"))
                .put("queryStrategy", "UseIP"));

        JSONArray privIps = new JSONArray()
                .put("10.0.0.0/8").put("172.16.0.0/12").put("192.168.0.0/16")
                .put("127.0.0.0/8").put("169.254.0.0/16").put("100.64.0.0/10")
                .put("224.0.0.0/4").put("239.0.0.0/8").put("::/128").put("::1/128")
                .put("fc00::/7").put("fe80::/10").put("ff00::/8");

        JSONArray rules = new JSONArray();
        rules.put(new JSONObject()
                .put("type", "field")
                .put("inboundTag", new JSONArray().put("tun"))
                .put("port", 53)
                .put("outboundTag", "dns"));
        rules.put(new JSONObject().put("type", "field").put("ip", privIps).put("outboundTag", "direct"));
        rules.put(new JSONObject().put("type", "field").put("network", "udp").put("outboundTag", "block"));

        json.put("routing", new JSONObject().put("domainStrategy", "IPIfNonMatch").put("rules", rules));
        return json.toString();
    }
}