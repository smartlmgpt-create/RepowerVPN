package io.polyvpn;

import android.app.Activity;
import android.graphics.Color;
import android.graphics.drawable.GradientDrawable;
import android.os.Bundle;
import android.view.ViewGroup;
import android.webkit.WebChromeClient;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;

public class OAuthWebViewActivity extends Activity {
    private WebView webView;
    private FenixWebViewAuth webAuth;
    private volatile boolean finishingAuth;

    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        String targetUrl = getIntent() != null ? getIntent().getStringExtra("check_url") : null;
        if (targetUrl == null || targetUrl.trim().length() == 0) {
            targetUrl = FenixWebViewAuth.ACCOUNTS_URL;
        }

        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setBackgroundColor(Color.parseColor("#1C1B1F"));

        TextView urlBar = new TextView(this);
        urlBar.setText(MozillaAuthManager.loc(this,
                "\u062D\u0633\u0627\u0628 \u0641\u0627\u06CC\u0631\u0641\u0627\u06A9\u0633: ",
                "Firefox Account: ",
                "\u0410\u043A\u043A\u0430\u0443\u043D\u0442 Firefox: ") + targetUrl);
        urlBar.setBackgroundColor(Color.parseColor("#2B2930"));
        urlBar.setTextColor(Color.LTGRAY);
        urlBar.setPadding(30, 30, 30, 30);
        root.addView(urlBar);

        webView = new WebView(this);
        FenixWebViewAuth.configureWebView(webView);
        FenixGuardian.WEBVIEW_USER_AGENT = webView.getSettings().getUserAgentString();

        webView.setWebChromeClient(new WebChromeClient());
        webView.setWebViewClient(new WebViewClient() {
            @Override
            public void onPageFinished(WebView view, String url) {
                view.evaluateJavascript("try{Object.defineProperty(navigator,'webdriver',{get:()=>undefined});}catch(e){}", null);
                FenixWebViewAuth.syncAllCookies(view);
            }
        });

        webAuth = new FenixWebViewAuth(this);
        webAuth.start(webView, (email, sessionToken) -> completeWithSession(email, sessionToken));

        webView.loadUrl(targetUrl);
        root.addView(webView, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        Button doneBtn = new Button(this);
        doneBtn.setText(MozillaAuthManager.loc(this,
                "\u0627\u062F\u0627\u0645\u0647 / \u062A\u0644\u0627\u0634 \u0645\u062C\u062F\u062F",
                "Continue / Retry",
                "\u041F\u0440\u043E\u0434\u043E\u043B\u0436\u0438\u0442\u044C / \u041F\u043E\u0432\u0442\u043E\u0440\u0438\u0442\u044C"));
        doneBtn.setTextColor(Color.WHITE);
        doneBtn.setTextSize(16);
        GradientDrawable btnBg = new GradientDrawable();
        btnBg.setShape(GradientDrawable.RECTANGLE);
        btnBg.setCornerRadius(24f);
        btnBg.setColor(Color.parseColor("#059669"));
        doneBtn.setBackground(btnBg);

        LinearLayout.LayoutParams btnParams = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 140);
        btnParams.setMargins(30, 30, 30, 30);

        doneBtn.setOnClickListener(v -> {
            String vpnCookies = FenixWebViewAuth.syncAllCookies(webView);
            if (vpnCookies != null && vpnCookies.length() > 0) {
                FenixGuardian.WEBVIEW_COOKIES = vpnCookies;
            }
            FenixGuardian.WEBVIEW_USER_AGENT = webView.getSettings().getUserAgentString();

            webAuth.evaluateNow(json -> {
                String s = FenixWebViewAuth.decodeJsString(json);
                if (s.length() > 0) {
                    try {
                        org.json.JSONObject o = new org.json.JSONObject(s);
                        String em = o.optString("e", "");
                        String tok = o.optString("s", "");
                        if (tok.length() > 0) {
                            completeWithSession(em, tok);
                            return;
                        }
                    } catch (Exception ignored) {}
                }

                String pe = MozillaAuthManager.getPendingEmail();
                String pp = MozillaAuthManager.getPendingPass();
                if (pe != null && pe.length() > 0 && pp != null && pp.length() > 0) {
                    Toast.makeText(this, MozillaAuthManager.loc(this,
                            "\u062A\u0627\u06CC\u06CC\u062F \u0630\u062E\u06CC\u0631\u0647 \u0634\u062F! \u062A\u0644\u0627\u0634 \u0645\u062C\u062F\u062F \u0628\u0631\u0627\u06CC \u0648\u0631\u0648\u062F\u2026",
                            "Check saved! Retrying sign-in...",
                            "\u041F\u0440\u043E\u0432\u0435\u0440\u043A\u0430 \u0441\u043E\u0445\u0440\u0430\u043D\u0435\u043D\u0430! \u041F\u043E\u0432\u0442\u043E\u0440\u043D\u044B\u0439 \u0432\u0445\u043E\u0434\u2026"), Toast.LENGTH_SHORT).show();
                    MozillaAuthManager.performNativeLogin(this, pe, pp);
                } else {
                    Toast.makeText(this, MozillaAuthManager.loc(this,
                            "\u0644\u0637\u0641\u0627\u064B \u0627\u0628\u062A\u062F\u0627 \u0648\u0631\u0648\u062F \u062F\u0631 \u0635\u0641\u062D\u0647 \u0631\u0627 \u06A9\u0627\u0645\u0644 \u06A9\u0646\u06CC\u062F.",
                            "Please complete sign-in on the page first.",
                            "\u0421\u043D\u0430\u0447\u0430\u043B\u0430 \u0437\u0430\u0432\u0435\u0440\u0448\u0438\u0442\u0435 \u0432\u0445\u043E\u0434 \u043D\u0430 \u0441\u0442\u0440\u0430\u043D\u0438\u0446\u0435."), Toast.LENGTH_LONG).show();
                }
            });
        });
        root.addView(doneBtn, btnParams);
        setContentView(root);
    }

    private void completeWithSession(final String email, final String sessionToken) {
        if (finishingAuth) return;
        finishingAuth = true;
        Toast.makeText(this, MozillaAuthManager.loc(this,
                "\u0646\u0634\u0633\u062A \u067E\u06CC\u062F\u0627 \u0634\u062F\u060C \u062F\u0631 \u062D\u0627\u0644 \u0641\u0639\u0627\u0644\u200C\u0633\u0627\u0632\u06CC \u06F5\u06F0 \u06AF\u06CC\u06AF\u0627\u0628\u0627\u06CC\u062A\u2026",
                "Session detected, activating 50GB...",
                "\u0421\u0435\u0441\u0441\u0438\u044F \u043D\u0430\u0439\u0434\u0435\u043D\u0430, \u0430\u043A\u0442\u0438\u0432\u0430\u0446\u0438\u044F 50 \u0413\u0411\u2026"), Toast.LENGTH_SHORT).show();
        new Thread(() -> {
            try {
                FenixStore store = new FenixStore(this);
                FenixAuth auth = new FenixAuth(store);
                auth.signInWithSession(email, sessionToken);
                String aid = store.activeId();
                if (aid != null) {
                    FenixGuardian.fetchAndSaveQuotaQuietly(store, aid, auth.accessToken(aid));
                }
                MozillaAuthManager.notifyUi(this);
                final String okMsg = MozillaAuthManager.loc(this,
                        "\u0645\u0648\u0641\u0642! \u06F5\u06F0 \u06AF\u06CC\u06AF\u0627\u0628\u0627\u06CC\u062A \u0641\u0639\u0627\u0644 \u0634\u062F.",
                        "Success! 50GB Activated.",
                        "\u0413\u043E\u0442\u043E\u0432\u043E! 50 \u0413\u0411 \u0430\u043A\u0442\u0438\u0432\u0438\u0440\u043E\u0432\u0430\u043D\u043E.");
                runOnUiThread(() -> {
                    Toast.makeText(this, okMsg, Toast.LENGTH_LONG).show();
                    finish();
                });
            } catch (Exception e) {
                finishingAuth = false;
                final String msg = e.getMessage() != null ? e.getMessage() : e.getClass().getSimpleName();
                runOnUiThread(() -> Toast.makeText(this, "Auth error: " + msg, Toast.LENGTH_LONG).show());
            }
        }).start();
    }

    @Override
    protected void onDestroy() {
        if (webAuth != null) webAuth.stop();
        if (webView != null) webView.destroy();
        super.onDestroy();
    }
}