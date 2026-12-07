package io.polyvpn;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Color;
import android.net.Uri;
import android.os.Bundle;
import android.text.InputType;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.inputmethod.EditorInfo;
import android.webkit.CookieManager;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;

public class BrowserActivity extends Activity {

    public static final String EXTRA_USE_SOCKS5_PROXY = "USE_SOCKS5_PROXY";
    public static final String EXTRA_INITIAL_URL = "URL";

    private WebView webView;
    private EditText urlInput;
    private ProgressBar progressBar;
    private Button btnBack;
    private Button btnForward;

    public static void launch(final Activity activity, final String url, final boolean useSocks5) {
        if (activity == null) return;
        activity.runOnUiThread(() -> {
            Intent intent = new Intent(activity, BrowserActivity.class);
            intent.putExtra(EXTRA_USE_SOCKS5_PROXY, useSocks5);
            intent.putExtra(EXTRA_INITIAL_URL, (url == null || url.trim().isEmpty()) ? "https://ifconfig.me" : url);
            activity.startActivity(intent);
        });
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        buildUi();

        WebSettings s = webView.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setDatabaseEnabled(true);
        s.setMixedContentMode(WebSettings.MIXED_CONTENT_ALWAYS_ALLOW);
        CookieManager.getInstance().setAcceptCookie(true);
        CookieManager.getInstance().setAcceptThirdPartyCookies(webView, true);

        webView.setWebChromeClient(new WebChromeClient() {
            @Override
            public void onProgressChanged(WebView view, int newProgress) {
                progressBar.setProgress(newProgress);
                progressBar.setVisibility(newProgress > 0 && newProgress < 100 ? View.VISIBLE : View.GONE);
            }
        });

        webView.setWebViewClient(new WebViewClient() {
            @Override
            public void onPageFinished(WebView view, String url) {
                if (url != null) urlInput.setText(url);
                btnBack.setEnabled(view.canGoBack());
                btnForward.setEnabled(view.canGoForward());
            }

            @Override
            public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                Uri uri = request.getUrl();
                String scheme = uri != null ? uri.getScheme() : null;
                if (scheme != null) {
                    String lower = scheme.toLowerCase();
                    if (!"http".equals(lower) && !"https".equals(lower) && !"about".equals(lower) && !"blob".equals(lower)) {
                        try { startActivity(new Intent(Intent.ACTION_VIEW, uri)); } catch (Exception ignored) {}
                        return true;
                    }
                }
                return false;
            }
        });

        String initialUrl = getIntent().getStringExtra(EXTRA_INITIAL_URL);
        if (initialUrl == null || initialUrl.trim().isEmpty()) initialUrl = "https://ifconfig.me";
        webView.loadUrl(initialUrl);

        urlInput.setOnEditorActionListener((v, actionId, event) -> {
            if (actionId == EditorInfo.IME_ACTION_GO || actionId == EditorInfo.IME_ACTION_DONE) {
                loadEnteredUrl();
                return true;
            }
            return false;
        });
        btnBack.setOnClickListener(v -> { if (webView.canGoBack()) webView.goBack(); });
        btnForward.setOnClickListener(v -> { if (webView.canGoForward()) webView.goForward(); });
    }

    private void buildUi() {
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setBackgroundColor(Color.parseColor("#0F172A"));

        LinearLayout toolbar = new LinearLayout(this);
        toolbar.setOrientation(LinearLayout.HORIZONTAL);
        toolbar.setGravity(Gravity.CENTER_VERTICAL);
        int pad = dp(6);
        toolbar.setPadding(pad, pad, pad, pad);
        toolbar.setBackgroundColor(Color.parseColor("#1E293B"));

        btnBack = new Button(this);
        btnBack.setText("\u25C0");
        btnBack.setEnabled(false);
        toolbar.addView(btnBack, new LinearLayout.LayoutParams(dp(44), dp(40)));

        btnForward = new Button(this);
        btnForward.setText("\u25B6");
        btnForward.setEnabled(false);
        LinearLayout.LayoutParams fwdParams = new LinearLayout.LayoutParams(dp(44), dp(40));
        fwdParams.setMarginStart(dp(4));
        toolbar.addView(btnForward, fwdParams);

        urlInput = new EditText(this);
        urlInput.setHint("https://...");
        urlInput.setTextColor(Color.WHITE);
        urlInput.setHintTextColor(Color.parseColor("#94A3B8"));
        urlInput.setSingleLine(true);
        urlInput.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_URI);
        urlInput.setImeOptions(EditorInfo.IME_ACTION_GO);
        LinearLayout.LayoutParams urlParams = new LinearLayout.LayoutParams(0, dp(40), 1f);
        urlParams.setMarginStart(dp(6));
        toolbar.addView(urlInput, urlParams);

        root.addView(toolbar, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));

        progressBar = new ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal);
        progressBar.setMax(100);
        progressBar.setVisibility(View.GONE);
        root.addView(progressBar, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(3)));

        webView = new WebView(this);
        root.addView(webView, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));
        setContentView(root);
    }

    private int dp(int value) {
        return Math.round(TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, value, getResources().getDisplayMetrics()));
    }

    private void loadEnteredUrl() {
        String raw = urlInput.getText().toString().trim();
        if (raw.isEmpty()) return;
        if (!raw.startsWith("http://") && !raw.startsWith("https://")) raw = "https://" + raw;
        webView.loadUrl(raw);
    }

    @Override
    public void onBackPressed() {
        if (webView != null && webView.canGoBack()) webView.goBack();
        else super.onBackPressed();
    }

    @Override
    protected void onDestroy() {
        if (webView != null) webView.destroy();
        super.onDestroy();
    }
}