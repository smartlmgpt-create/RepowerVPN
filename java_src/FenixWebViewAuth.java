package io.polyvpn;

import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.webkit.CookieManager;
import android.webkit.WebSettings;
import android.webkit.WebView;

public final class FenixWebViewAuth {

    private static final String TAG = "FenixWebAuth";
    public static final String ACCOUNTS_URL = "https://accounts.firefox.com/";

    private final Handler handler = new Handler(Looper.getMainLooper());
    private WebView webView;
    private boolean done;
    private Listener listener;

    private final Runnable poll = new Runnable() {
        @Override public void run() {
            if (done || webView == null) return;
            evaluateSession(new EvaluateCallback() {
                @Override public void onResult(String json) {
                    String s = decodeJsString(json);
                    if (s.length() > 0 && !done) {
                        try {
                            org.json.JSONObject o = new org.json.JSONObject(s);
                            String email = o.optString("e", "");
                            String token = o.getString("s");
                            if (token != null && token.length() > 0) {
                                done = true;
                                stop();
                                syncAllCookies(webView);
                                if (listener != null) listener.onSession(email, token);
                            }
                        } catch (Exception e) {
                            Log.w(TAG, "parse session failed: " + e.getMessage());
                        }
                    }
                }
            });
            if (!done) handler.postDelayed(this, 1000L);
        }
    };

    public FenixWebViewAuth(Context context) {}

    public interface Listener {
        void onSession(String email, String sessionToken);
    }

    public static void configureWebView(WebView wv) {
        if (wv == null) return;
        WebSettings s = wv.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setDatabaseEnabled(true);
        s.setLoadsImagesAutomatically(true);
        s.setMixedContentMode(WebSettings.MIXED_CONTENT_ALWAYS_ALLOW);
        s.setUserAgentString("Mozilla/5.0 (Linux; Android 13; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36");
        CookieManager cm = CookieManager.getInstance();
        cm.setAcceptCookie(true);
        cm.setAcceptThirdPartyCookies(wv, true);
    }

    public static String syncAllCookies(WebView wv) {
        CookieManager cm = CookieManager.getInstance();
        String[] hosts = { "accounts.firefox.com", "api.accounts.firefox.com", "oauth.accounts.firefox.com", "vpn.mozilla.org" };
        String vpnCookies = "";
        String ua = wv != null ? wv.getSettings().getUserAgentString() : null;
        for (String h : hosts) {
            String c = cm.getCookie("https://" + h);
            if (c != null && c.length() > 0) {
                FenixHttp.cookies.importFromWebView(h, c);
                if ("vpn.mozilla.org".equals(h)) vpnCookies = c;
            }
            if (ua != null && ua.length() > 0) {
                FenixHttp.checkPassed(h, ua);
            }
        }
        return vpnCookies;
    }

    public void start(WebView webView, Listener listener) {
        this.webView = webView;
        this.listener = listener;
        configureWebView(webView);
        this.done = false;
        handler.postDelayed(poll, 1200L);
    }

    public void stop() {
        done = true;
        handler.removeCallbacks(poll);
    }

    public static void importCookies(String host, String cookieHeader) {
        FenixHttp.cookies.importFromWebView(host, cookieHeader);
    }

    public static void checkPassed(String host, String userAgent) {
        FenixHttp.checkPassed(host, userAgent);
    }

    public void evaluateNow(final EvaluateCallback cb) {
        evaluateSession(cb);
    }

    private void evaluateSession(final EvaluateCallback cb) {
        try {
            webView.evaluateJavascript(READ_SESSION_JS, value -> cb.onResult(value));
        } catch (Throwable t) {
            cb.onResult(null);
        }
    }

    public interface EvaluateCallback { void onResult(String json); }

    private static final String READ_SESSION_JS =
            "(function(){try{" +
            "for(var i=0;i<localStorage.length;i++){" +
            "  var k=localStorage.key(i),v=localStorage.getItem(k);" +
            "  if(!v||v.indexOf('sessionToken')<0)continue;" +
            "  try{" +
            "    var o=JSON.parse(v);" +
            "    if(o&&o.sessionToken&&o.verified!==false&&o.sessionVerified!==false)return JSON.stringify({e:o.email||'',s:o.sessionToken});" +
            "    for(var p in o){var x=o[p];if(x&&x.sessionToken&&x.verified!==false&&x.sessionVerified!==false)return JSON.stringify({e:x.email||'',s:x.sessionToken});}" +
            "  }catch(e){}" +
            "}" +
            "return '';" +
            "}catch(e){return '';}})()";

    public static String decodeJsString(String raw) {
        if (raw == null || raw.trim().length() == 0 || "null".equals(raw)) return "";
        try {
            return new org.json.JSONArray("[" + raw + "]").getString(0);
        } catch (Exception e) {
            return "";
        }
    }
}