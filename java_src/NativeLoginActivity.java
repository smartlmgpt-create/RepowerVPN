package io.polyvpn;
import android.app.Activity;
import android.content.res.ColorStateList;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.RippleDrawable;
import android.os.Bundle;
import android.text.InputType;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;

public class NativeLoginActivity extends Activity {
    private static final int BG = Color.parseColor("#0B0F14"), CARD = Color.parseColor("#141C26");
    private static final int FIELD = Color.parseColor("#1A2432"), LINE = Color.parseColor("#223042");
    private static final int TXT = Color.parseColor("#E8F0FA"), DIM = Color.parseColor("#8FA2B8");
    private static final int DIM2 = Color.parseColor("#5D7188"), ACC = Color.parseColor("#38E0AF"), ACC2 = Color.parseColor("#2D9CDB");
    private boolean isPassVisible = false;

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        getWindow().setStatusBarColor(BG);
        getWindow().setNavigationBarColor(BG);
        boolean rtl = "fa".equals(MozillaAuthManager.appLang(this));
        ScrollView scroll = new ScrollView(this);
        scroll.setBackgroundColor(BG);
        scroll.setFillViewport(true);
        LinearLayout outer = new LinearLayout(this);
        outer.setOrientation(LinearLayout.VERTICAL);
        outer.setPadding(dp(20), dp(36), dp(20), dp(28));
        outer.setGravity(Gravity.CENTER);
        outer.setLayoutDirection(rtl ? View.LAYOUT_DIRECTION_RTL : View.LAYOUT_DIRECTION_LTR);

        LinearLayout card = new LinearLayout(this);
        card.setOrientation(LinearLayout.VERTICAL);
        card.setPadding(dp(22), dp(26), dp(22), dp(26));
        card.setBackground(box(CARD, LINE, 22));

        TextView badge = new TextView(this);
        badge.setText("MOZILLA ACCOUNT");
        badge.setTextColor(ACC);
        badge.setTextSize(10.5f);
        badge.setTypeface(null, Typeface.BOLD);
        badge.setGravity(Gravity.CENTER);
        card.addView(badge);

        TextView title = new TextView(this);
        title.setText(MozillaAuthManager.loc(this, "\u0648\u0631\u0648\u062F \u0628\u0647 \u062D\u0633\u0627\u0628 \u0645\u0648\u0632\u06CC\u0644\u0627", "Sign in to Mozilla", "\u0412\u0445\u043E\u0434 \u0432 \u0430\u043A\u043A\u0430\u0443\u043D\u0442 Mozilla"));
        title.setTextSize(22);
        title.setTextColor(TXT);
        title.setTypeface(null, Typeface.BOLD);
        title.setGravity(Gravity.CENTER);
        title.setPadding(0, dp(6), 0, dp(4));
        card.addView(title);

        TextView sub = new TextView(this);
        sub.setText(MozillaAuthManager.loc(this, "\u0628\u0631\u0627\u06CC \u0641\u0639\u0627\u0644\u200C\u0633\u0627\u0632\u06CC \u06F5\u06F0 \u06AF\u06CC\u06AF\u0627\u0628\u0627\u06CC\u062A \u0627\u06CC\u0645\u06CC\u0644 \u0648 \u0631\u0645\u0632 \u0631\u0627 \u0648\u0627\u0631\u062F \u06A9\u0646\u06CC\u062F.", "Enter your email and password to activate 50 GB.", "\u0412\u0432\u0435\u0434\u0438\u0442\u0435 email \u0438 \u043F\u0430\u0440\u043E\u043B\u044C \u0434\u043B\u044F 50 \u0413\u0411."));
        sub.setTextSize(12.5f);
        sub.setTextColor(DIM);
        sub.setGravity(Gravity.CENTER);
        sub.setPadding(0, 0, 0, dp(22));
        card.addView(sub);

        card.addView(lbl(MozillaAuthManager.loc(this, "\u0627\u06CC\u0645\u06CC\u0644", "Email", "Email")));
        EditText e = new EditText(this);
        e.setHint("name@example.com");
        e.setHintTextColor(DIM2);
        e.setTextColor(TXT);
        e.setTextSize(14);
        e.setSingleLine(true);
        e.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS);
        e.setBackground(box(FIELD, LINE, 14));
        e.setPadding(dp(16), dp(13), dp(16), dp(13));
        LinearLayout.LayoutParams p1 = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        p1.setMargins(0, 0, 0, dp(16));
        card.addView(e, p1);

        card.addView(lbl(MozillaAuthManager.loc(this, "\u0631\u0645\u0632 \u0639\u0628\u0648\u0631", "Password", "\u041F\u0430\u0440\u043E\u043B\u044C")));
        LinearLayout passBox = new LinearLayout(this);
        passBox.setOrientation(LinearLayout.HORIZONTAL);
        passBox.setBackground(box(FIELD, LINE, 14));
        passBox.setGravity(Gravity.CENTER_VERTICAL);

        EditText p = new EditText(this);
        p.setHint("\u2022\u2022\u2022\u2022\u2022\u2022\u2022\u2022");
        p.setHintTextColor(DIM2);
        p.setTextColor(TXT);
        p.setTextSize(14);
        p.setSingleLine(true);
        p.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_PASSWORD);
        p.setBackgroundColor(Color.TRANSPARENT);
        p.setPadding(dp(16), dp(13), dp(10), dp(13));
        passBox.addView(p, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));

        final String showTxt = MozillaAuthManager.loc(this, "\u0646\u0645\u0627\u06CC\u0634", "Show", "\u041F\u043E\u043A\u0430\u0437\u0430\u0442\u044C");
        final String hideTxt = MozillaAuthManager.loc(this, "\u0645\u062E\u0641\u06CC", "Hide", "\u0421\u043A\u0440\u044B\u0442\u044C");
        TextView toggle = new TextView(this);
        toggle.setText(showTxt);
        toggle.setTextColor(ACC);
        toggle.setTextSize(11.5f);
        toggle.setTypeface(null, Typeface.BOLD);
        toggle.setPadding(dp(12), dp(6), dp(12), dp(6));
        toggle.setBackground(box(Color.parseColor("#0F1D28"), LINE, 10));
        LinearLayout.LayoutParams tp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        tp.setMargins(dp(8), 0, dp(8), 0);
        toggle.setOnClickListener(v -> {
            isPassVisible = !isPassVisible;
            Typeface tf = p.getTypeface();
            p.setInputType(isPassVisible ? (InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD) : (InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_PASSWORD));
            p.setTypeface(tf);
            toggle.setText(isPassVisible ? hideTxt : showTxt);
            toggle.setTextColor(isPassVisible ? ACC2 : ACC);
            p.setSelection(p.getText().length());
        });
        passBox.addView(toggle, tp);

        LinearLayout.LayoutParams p2 = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        p2.setMargins(0, 0, 0, dp(22));
        card.addView(passBox, p2);

        Button btn = new Button(this);
        btn.setText(MozillaAuthManager.loc(this, "\u0648\u0631\u0648\u062F \u0628\u0647 \u062D\u0633\u0627\u0628", "Sign In", "\u0412\u043E\u0439\u0442\u0438"));
        btn.setTextColor(Color.parseColor("#07141B"));
        btn.setTextSize(15);
        btn.setTypeface(null, Typeface.BOLD);
        btn.setAllCaps(false);
        GradientDrawable grad = new GradientDrawable(GradientDrawable.Orientation.LEFT_RIGHT, new int[]{ACC, ACC2});
        grad.setCornerRadius(dp(14));
        btn.setBackground(new RippleDrawable(ColorStateList.valueOf(Color.parseColor("#44FFFFFF")), grad, null));
        btn.setOnClickListener(v -> {
            String em = e.getText().toString().trim(), pw = p.getText().toString();
            if (em.length() > 0 && pw.length() > 0) {
                btn.setEnabled(false);
                btn.setText(MozillaAuthManager.loc(this, "\u062F\u0631 \u062D\u0627\u0644 \u0627\u062A\u0635\u0627\u0644\u2026", "Signing in...", "\u0412\u0445\u043E\u0434\u2026"));
                MozillaAuthManager.performNativeLogin(this, em, pw);
            } else {
                Toast.makeText(this, MozillaAuthManager.loc(this, "\u0644\u0637\u0641\u0627\u064B \u0627\u06CC\u0645\u06CC\u0644 \u0648 \u0631\u0645\u0632 \u0631\u0627 \u0648\u0627\u0631\u062F \u06A9\u0646\u06CC\u062F", "Please enter email and password", "\u0412\u0432\u0435\u0434\u0438\u0442\u0435 email \u0438 \u043F\u0430\u0440\u043E\u043B\u044C"), Toast.LENGTH_SHORT).show();
            }
        });
        card.addView(btn, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(48)));
        outer.addView(card, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
        scroll.addView(outer);
        setContentView(scroll);
    }

    private TextView lbl(String s) {
        TextView t = new TextView(this);
        t.setText(s); t.setTextColor(DIM); t.setTextSize(12); t.setTypeface(null, Typeface.BOLD);
        t.setPadding(dp(4), 0, dp(4), dp(6));
        return t;
    }

    private GradientDrawable box(int fill, int stroke, int r) {
        GradientDrawable g = new GradientDrawable();
        g.setShape(GradientDrawable.RECTANGLE); g.setCornerRadius(dp(r)); g.setColor(fill); g.setStroke(dp(1), stroke);
        return g;
    }

    private int dp(int v) { return Math.round(v * getResources().getDisplayMetrics().density); }
}