package io.polyvpn;
import android.app.Activity;
import android.content.Intent;
import android.content.res.ColorStateList;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.RippleDrawable;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;
import java.util.List;
import java.util.Locale;

public class LoginChoiceActivity extends Activity {
    private static final int BG = Color.parseColor("#0B0F14"), CARD = Color.parseColor("#141C26");
    private static final int CARD2 = Color.parseColor("#1A2432"), LINE = Color.parseColor("#223042");
    private static final int TXT = Color.parseColor("#E8F0FA"), DIM = Color.parseColor("#8FA2B8");
    private static final int DIM2 = Color.parseColor("#5D7188"), ACC = Color.parseColor("#38E0AF");
    private static final int ACC2 = Color.parseColor("#2D9CDB"), ERR = Color.parseColor("#F06060");
    private LinearLayout accountsBox;

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        getWindow().setStatusBarColor(BG);
        getWindow().setNavigationBarColor(BG);
        boolean rtl = "fa".equals(MozillaAuthManager.appLang(this));
        ScrollView scroll = new ScrollView(this);
        scroll.setBackgroundColor(BG);
        scroll.setFillViewport(true);
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(dp(20), dp(28), dp(20), dp(28));
        root.setLayoutDirection(rtl ? View.LAYOUT_DIRECTION_RTL : View.LAYOUT_DIRECTION_LTR);

        TextView badge = tv("FIREFOX VPN \u00B7 50 GB", ACC, 11, true);
        badge.setPadding(dp(12), dp(5), dp(12), dp(5));
        badge.setBackground(pill(Color.parseColor("#112D28"), Color.parseColor("#205D4E"), 20));
        LinearLayout.LayoutParams bp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        bp.setMargins(0, 0, 0, dp(12));
        root.addView(badge, bp);

        root.addView(tv(MozillaAuthManager.loc(this, "\u0627\u0641\u0632\u0648\u062F\u0646 \u06CC\u0627 \u062A\u063A\u06CC\u06CC\u0631 \u062D\u0633\u0627\u0628 \u0641\u0627\u06CC\u0631\u0641\u0627\u06A9\u0633", "Add or switch account", "\u0414\u043E\u0431\u0430\u0432\u0438\u0442\u044C \u0438\u043B\u0438 \u0441\u043C\u0435\u043D\u0438\u0442\u044C \u0430\u043A\u043A\u0430\u0443\u043D\u0442"), TXT, 22, true));
        TextView sub = tv(MozillaAuthManager.loc(this, "\u062D\u0633\u0627\u0628 \u0641\u0639\u0627\u0644 \u0631\u0627 \u0627\u0646\u062A\u062E\u0627\u0628 \u06A9\u0646\u06CC\u062F \u06CC\u0627 \u062D\u0633\u0627\u0628 \u062C\u062F\u06CC\u062F \u0627\u0636\u0627\u0641\u0647 \u06A9\u0646\u06CC\u062F.", "Pick an active account or add a new one.", "\u0412\u044B\u0431\u0435\u0440\u0438\u0442\u0435 \u0430\u043A\u0442\u0438\u0432\u043D\u044B\u0439 \u0430\u043A\u043A\u0430\u0443\u043D\u0442 \u0438\u043B\u0438 \u0434\u043E\u0431\u0430\u0432\u044C\u0442\u0435 \u043D\u043E\u0432\u044B\u0439."), DIM, 13, false);
        sub.setPadding(0, dp(6), 0, dp(18));
        root.addView(sub);

        accountsBox = new LinearLayout(this);
        accountsBox.setOrientation(LinearLayout.VERTICAL);
        root.addView(accountsBox);
        renderAccounts();

        TextView hdr = tv(MozillaAuthManager.loc(this, "\u0631\u0648\u0634 \u0648\u0631\u0648\u062F \u062C\u062F\u06CC\u062F", "Sign-in methods", "\u0421\u043F\u043E\u0441\u043E\u0431\u044B \u0432\u0445\u043E\u0434\u0430"), DIM2, 12, true);
        hdr.setPadding(0, dp(6), 0, dp(10));
        root.addView(hdr);

        LinearLayout b2 = card(
            MozillaAuthManager.loc(this, "\u0648\u0631\u0648\u062F \u0645\u0633\u062A\u0642\u06CC\u0645 \u0628\u0627 \u0627\u06CC\u0645\u06CC\u0644", "Sign in directly", "\u041F\u0440\u044F\u043C\u043E\u0439 \u0432\u0445\u043E\u0434"),
            MozillaAuthManager.loc(this, "\u0648\u0631\u0648\u062F \u0633\u0631\u06CC\u0639 \u0628\u0627 \u0627\u06CC\u0645\u06CC\u0644 \u0648 \u0631\u0645\u0632 \u0639\u0628\u0648\u0631", "Fast native sign-in with email & password", "\u0411\u044B\u0441\u0442\u0440\u044B\u0439 \u0432\u0445\u043E\u0434 \u043F\u043E email \u0438 \u043F\u0430\u0440\u043E\u043B\u044E"), "@", true);
        b2.setOnClickListener(v -> { startActivity(new Intent(this, NativeLoginActivity.class)); finish(); });
        root.addView(b2);

        LinearLayout b1 = card(
            MozillaAuthManager.loc(this, "\u0648\u0631\u0648\u062F \u0628\u0627 \u0645\u0631\u0648\u0631\u06AF\u0631 (\u06CC\u0627 \u0633\u0627\u062E\u062A \u062D\u0633\u0627\u0628)", "Sign in with browser", "\u0412\u043E\u0439\u0442\u0438 \u0447\u0435\u0440\u0435\u0437 \u0431\u0440\u0430\u0443\u0437\u0435\u0440"),
            MozillaAuthManager.loc(this, "\u0635\u0641\u062D\u0647 \u0631\u0633\u0645\u06CC \u0645\u0648\u0632\u06CC\u0644\u0627 \u0628\u0631\u0627\u06CC \u0648\u0631\u0648\u062F \u06CC\u0627 \u0633\u0627\u062E\u062A \u062D\u0633\u0627\u0628", "Official Mozilla page; create an account too", "\u041E\u0444\u0438\u0446\u0438\u0430\u043B\u044C\u043D\u0430\u044F \u0441\u0442\u0440\u0430\u043D\u0438\u0446\u0430 Mozilla"), "\uD83C\uDF10", false);
        b1.setOnClickListener(v -> { startActivity(new Intent(this, OAuthWebViewActivity.class)); finish(); });
        root.addView(b1);

        TextView f = tv(MozillaAuthManager.loc(this, "\u0647\u0631 \u062D\u0633\u0627\u0628 \u0641\u0627\u06CC\u0631\u0641\u0627\u06A9\u0633 \u0631\u0627\u06CC\u06AF\u0627\u0646 \u0627\u0633\u062A \u0648 \u0645\u0627\u0647\u0627\u0646\u0647 \u06F5\u06F0 \u06AF\u06CC\u06AF\u0627\u0628\u0627\u06CC\u062A \u062D\u062C\u0645 \u062F\u0627\u0631\u062F.", "Free Firefox account with 50 GB/month.", "\u0411\u0435\u0441\u043F\u043B\u0430\u0442\u043D\u044B\u0439 \u0430\u043A\u043A\u0430\u0443\u043D\u0442 Firefox \u2014 50 \u0413\u0411/\u043C\u0435\u0441."), DIM2, 12, false);
        f.setPadding(0, dp(12), 0, 0);
        root.addView(f);
        scroll.addView(root);
        setContentView(scroll);
    }

    private void renderAccounts() {
        accountsBox.removeAllViews();
        FenixStore store = new FenixStore(this);
        List<FenixStore.Acct> list = store.accounts();
        String activeId = store.activeId();
        if (list.isEmpty()) return;
        TextView hdr = tv(MozillaAuthManager.loc(this, "\u062D\u0633\u0627\u0628\u200C\u0647\u0627\u06CC \u0630\u062E\u06CC\u0631\u0647\u200C\u0634\u062F\u0647", "Saved accounts", "\u0421\u043E\u0445\u0440\u0430\u043D\u0451\u043D\u043D\u044B\u0435 \u0430\u043A\u043A\u0430\u0443\u043D\u0442\u044B"), DIM2, 12, true);
        hdr.setPadding(0, 0, 0, dp(8));
        accountsBox.addView(hdr);

        for (final FenixStore.Acct a : list) {
            if (a.signedOut) continue;
            boolean act = a.id.equals(activeId);
            LinearLayout c = row(act ? Color.parseColor("#112622") : CARD, act ? ACC : LINE, 16);
            LinearLayout info = new LinearLayout(this);
            info.setOrientation(LinearLayout.VERTICAL);
            info.addView(tv(a.email != null && a.email.length() > 0 ? a.email : "Mozilla Account", TXT, 14, true));
            info.addView(tv(fmtQ(a.quota), act ? ACC : DIM, 11.5f, false));
            c.addView(info, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
            if (act) {
                TextView chip = tv(MozillaAuthManager.loc(this, "\u0641\u0639\u0627\u0644", "Active", "\u0410\u043A\u0442\u0438\u0432\u0435\u043D"), Color.parseColor("#07141B"), 10.5f, true);
                chip.setPadding(dp(10), dp(4), dp(10), dp(4));
                chip.setBackground(pill(ACC, ACC, 14));
                LinearLayout.LayoutParams cp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
                cp.setMargins(dp(6), 0, dp(6), 0);
                c.addView(chip, cp);
            }
            TextView del = tv("\u2715", ERR, 14, false);
            del.setPadding(dp(10), dp(6), dp(10), dp(6));
            del.setOnClickListener(v -> { store.remove(a.id); MozillaAuthManager.notifyUi(this); renderAccounts(); });
            c.addView(del);
            c.setOnClickListener(v -> {
                store.setActiveId(a.id);
                MozillaAuthManager.notifyUi(this);
                Toast.makeText(this, MozillaAuthManager.loc(this, "\u062D\u0633\u0627\u0628 \u0641\u0639\u0627\u0644 \u062A\u063A\u06CC\u06CC\u0631 \u06A9\u0631\u062F", "Switched account", "\u0410\u043A\u043A\u0430\u0443\u043D\u0442 \u043F\u0435\u0440\u0435\u043A\u043B\u044E\u0447\u0451\u043D"), Toast.LENGTH_SHORT).show();
                finish();
            });
            accountsBox.addView(c);
        }
    }

    private String fmtQ(FenixStore.Quota q) {
        if (q == null || q.remaining == null) return "50.00 GB";
        return String.format(Locale.US, "%.2f / %.0f GB", q.remaining / 1073741824.0, (q.limit != null && q.limit > 0) ? (q.limit / 1073741824.0) : 50.0);
    }

    private LinearLayout card(String t, String d, String icon, boolean pri) {
        LinearLayout c = row(pri ? CARD2 : CARD, pri ? ACC : LINE, 18);
        c.setPadding(dp(16), dp(16), dp(16), dp(16));
        TextView ic = tv(icon, pri ? ACC : ACC2, 18, true);
        ic.setGravity(Gravity.CENTER);
        ic.setBackground(pill(Color.parseColor("#0F1722"), LINE, 14));
        LinearLayout.LayoutParams ip = new LinearLayout.LayoutParams(dp(44), dp(44));
        ip.setMargins(dp(10), 0, dp(10), 0);
        c.addView(ic, ip);
        LinearLayout txt = new LinearLayout(this);
        txt.setOrientation(LinearLayout.VERTICAL);
        txt.addView(tv(t, TXT, 15, true));
        TextView dd = tv(d, DIM, 12, false);
        dd.setPadding(0, dp(3), 0, 0);
        txt.addView(dd);
        c.addView(txt, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        return c;
    }

    private LinearLayout row(int fill, int stroke, int r) {
        LinearLayout c = new LinearLayout(this);
        c.setOrientation(LinearLayout.HORIZONTAL);
        c.setGravity(Gravity.CENTER_VERTICAL);
        c.setPadding(dp(14), dp(12), dp(14), dp(12));
        c.setBackground(new RippleDrawable(ColorStateList.valueOf(Color.parseColor("#2638E0AF")), pill(fill, stroke, r), null));
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        lp.setMargins(0, 0, 0, dp(10));
        c.setLayoutParams(lp);
        return c;
    }

    private TextView tv(String s, int color, float sp, boolean bold) {
        TextView t = new TextView(this);
        t.setText(s);
        t.setTextColor(color);
        t.setTextSize(sp);
        if (bold) t.setTypeface(null, Typeface.BOLD);
        return t;
    }

    private GradientDrawable pill(int fill, int stroke, int r) {
        GradientDrawable g = new GradientDrawable();
        g.setShape(GradientDrawable.RECTANGLE);
        g.setCornerRadius(dp(r));
        g.setColor(fill);
        g.setStroke(dp(1), stroke);
        return g;
    }

    private int dp(int v) { return Math.round(v * getResources().getDisplayMetrics().density); }
}