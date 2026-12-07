package io.polyvpn;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Context;
import android.content.Intent;
import android.text.InputType;
import android.util.Log;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.EditText;
import android.widget.Toast;

import org.json.JSONObject;

import java.lang.reflect.Method;
import java.util.ArrayList;

final class MozillaAuthManager {
    private static final String TAG = "MozillaAuth";
    private static String pendingEmail;
    private static String pendingPass;
    private static volatile boolean quotaRefreshBusy;

    private MozillaAuthManager() {}

    public static String getPendingEmail() { return pendingEmail; }
    public static String getPendingPass() { return pendingPass; }

    static String appLang(Context ctx) {
        try {
            if (ctx != null) {
                String l = ctx.getSharedPreferences("app", Context.MODE_PRIVATE).getString("lang", "fa");
                if ("en".equals(l) || "ru".equals(l) || "fa".equals(l)) return l;
            }
        } catch (Exception ignored) {}
        return "fa";
    }

    static String loc(Context ctx, String fa, String en, String ru) {
        String l = appLang(ctx);
        if ("en".equals(l)) return en;
        if ("ru".equals(l)) return ru;
        return fa;
    }

    static String status(Context context) {
        JSONObject result = new JSONObject();
        try {
            FenixStore store = new FenixStore(context);
            String aid = store.activeId();
            FenixStore.Acct acct = aid != null ? store.account(aid) : null;
            if (acct == null || acct.signedOut) {
                for (FenixStore.Acct a : store.accounts()) {
                    if (!a.signedOut) {
                        acct = a;
                        store.setActiveId(a.id);
                        break;
                    }
                }
            }
            if (acct != null && !acct.signedOut) {
                result.put("configured", true);
                result.put("signedIn", true);
                result.put("state", "signed_in");
                result.put("email", acct.email != null ? acct.email : "");
                if (acct.quota == null || (acct.quota.remaining == null && acct.quota.limit == null)) {
                    refreshQuotaAsync(context, acct.id);
                }
                if (acct.quota != null) {
                    if (acct.quota.remaining != null) result.put("quotaRemaining", acct.quota.remaining);
                    if (acct.quota.limit != null) result.put("quotaLimit", acct.quota.limit);
                    if (acct.quota.resetAt != null) result.put("quotaReset", acct.quota.resetAt);
                }
                return result.toString();
            }

            boolean hasExpired = !store.accounts().isEmpty();
            result.put("configured", true);
            result.put("signedIn", false);
            result.put("state", hasExpired ? "token_expired" : "signed_out");
        } catch (Exception e) {
            Log.e(TAG, "status error", e);
            try {
                result.put("configured", true);
                result.put("signedIn", false);
                result.put("state", "storage_error");
            } catch (Exception ignored) {}
        }
        return result.toString();
    }

        private static void refreshQuotaAsync(final Context context, final String accountId) {
        if (quotaRefreshBusy || context == null || accountId == null) return;
        quotaRefreshBusy = true;
        final Context app = context.getApplicationContext();
        new Thread(() -> {
            try {
                FenixStore store = new FenixStore(app);
                FenixAuth auth = new FenixAuth(store);
                String at = auth.accessToken(accountId);
                FenixGuardian.fetchAndSaveQuotaQuietly(store, accountId, at);
                notifyUi(app);
            } catch (Exception ignored) {
            } finally {
                quotaRefreshBusy = false;
            }
        }).start();
    }
    static void start(Activity activity) {
        if (activity == null) return;
        Intent intent = new Intent(activity, LoginChoiceActivity.class);
        activity.startActivity(intent);
    }

    static void logout(Context context) {
        try {
            FenixStore store = new FenixStore(context);
            for (FenixStore.Acct a : new ArrayList<>(store.accounts())) {
                store.remove(a.id);
            }
            store.setActiveId(null);
            try { MozillaTokenStore.clearAll(context); } catch (Exception ignored) {}
        } catch (Exception e) {
            Log.e(TAG, "logout error", e);
        }
        notifyUi(context);
    }

    static void notifyUi(Context context) {
        if (context == null) return;
        String json = status(context);
        String script = "window.__mozillaAuthChanged&&window.__mozillaAuthChanged("
                + JSONObject.quote(json) + ");if(window.renderFenixUI)window.renderFenixUI();";
        try {
            Class<?> activity = Class.forName("io.polyvpn.MainActivity");
            Method dispatch = activity.getDeclaredMethod("js", String.class);
            dispatch.setAccessible(true);
            dispatch.invoke(null, script);
        } catch (Throwable t) {
            Log.w(TAG, "notifyUi skipped: " + t.getClass().getSimpleName());
        }
    }

    static void performNativeLogin(Activity activity, String email, String password) {
        pendingEmail = email;
        pendingPass = password;

        new Thread(() -> {
            try {
                FenixStore store = new FenixStore(activity);
                FenixAuth auth = new FenixAuth(store);
                boolean needsCode = auth.signIn(email, password);
                if (needsCode) {
                    activity.runOnUiThread(() -> promptVerificationCode(activity, store, auth));
                    return;
                }
                activateAndFinish(activity, store, auth);
            } catch (Exception e) {
                handleLoginError(activity, e);
            }
        }).start();
    }

    private static void promptVerificationCode(Activity activity, FenixStore store, FenixAuth auth) {
        final EditText input = new EditText(activity);
        input.setHint(loc(activity,
                "\u06A9\u062F \u06F6 \u0631\u0642\u0645\u06CC \u0627\u06CC\u0645\u06CC\u0644",
                "6-digit email code",
                "6-\u0437\u043D\u0430\u0447\u043D\u044B\u0439 \u043A\u043E\u0434"));
        input.setInputType(InputType.TYPE_CLASS_NUMBER);

        new AlertDialog.Builder(activity)
                .setTitle(loc(activity,
                        "\u062A\u0627\u06CC\u06CC\u062F \u0627\u06CC\u0645\u06CC\u0644",
                        "Email Verification",
                        "\u041F\u043E\u0434\u0442\u0432\u0435\u0440\u0436\u0434\u0435\u043D\u0438\u0435 email"))
                .setMessage(loc(activity,
                        "\u06A9\u062F \u062A\u0627\u06CC\u06CC\u062F \u0627\u0631\u0633\u0627\u0644\u200C\u0634\u062F\u0647 \u0628\u0647 \u0627\u06CC\u0645\u06CC\u0644 \u0641\u0627\u06CC\u0631\u0641\u0627\u06A9\u0633 \u0631\u0627 \u0648\u0627\u0631\u062F \u06A9\u0646\u06CC\u062F:",
                        "Enter the verification code sent to your Firefox email:",
                        "\u0412\u0432\u0435\u0434\u0438\u0442\u0435 \u043A\u043E\u0434 \u043F\u043E\u0434\u0442\u0432\u0435\u0440\u0436\u0434\u0435\u043D\u0438\u044F \u0438\u0437 \u043F\u0438\u0441\u044C\u043C\u0430:"))
                .setView(input)
                .setCancelable(false)
                .setPositiveButton(loc(activity, "\u062A\u0627\u06CC\u06CC\u062F", "Verify", "\u041F\u043E\u0434\u0442\u0432\u0435\u0440\u0434\u0438\u0442\u044C"), (dialog, which) -> {
                    final String code = input.getText().toString().trim();
                    new Thread(() -> {
                        try {
                            auth.verifyCode(code);
                            activateAndFinish(activity, store, auth);
                        } catch (Exception e) {
                            handleLoginError(activity, e);
                        }
                    }).start();
                })
                .setNegativeButton(loc(activity, "\u0627\u0646\u0635\u0631\u0627\u0641", "Cancel", "\u041E\u0442\u043C\u0435\u043D\u0430"), (dialog, which) -> reEnableButton(activity))
                .show();
    }

    private static void activateAndFinish(Activity activity, FenixStore store, FenixAuth auth) throws Exception {
        String aid = store.activeId();
        if (aid != null) {
            FenixGuardian.fetchAndSaveQuotaQuietly(store, aid, auth.accessToken(aid));
        }
        notifyUi(activity);
        final String msg = loc(activity,
                "\u0645\u0648\u0641\u0642! \u06F5\u06F0 \u06AF\u06CC\u06AF\u0627\u0628\u0627\u06CC\u062A \u0641\u0639\u0627\u0644 \u0634\u062F.",
                "Success! 50GB Activated.",
                "\u0413\u043E\u0442\u043E\u0432\u043E! 50 \u0413\u0411 \u0430\u043A\u0442\u0438\u0432\u0438\u0440\u043E\u0432\u0430\u043D\u043E.");
        activity.runOnUiThread(() -> {
            Toast.makeText(activity, msg, Toast.LENGTH_LONG).show();
            activity.finish();
        });
    }

    private static void handleLoginError(Activity activity, Exception e) {
        String msg = e.getMessage() != null ? e.getMessage() : e.getClass().getSimpleName();
        if (e instanceof FenixAuth.ChallengeNeeded || msg.contains("CHALLENGE_REQUIRED") || msg.contains("406")) {
            String host = (e instanceof FenixAuth.ChallengeNeeded) ? ((FenixAuth.ChallengeNeeded) e).host : "accounts.firefox.com";
            activity.runOnUiThread(() -> {
                Intent intent = new Intent(activity, OAuthWebViewActivity.class);
                intent.putExtra("check_url", "https://" + host + "/");
                activity.startActivity(intent);
                activity.finish();
            });
        } else {
            final String prefix = loc(activity,
                    "\u0648\u0631\u0648\u062F \u0646\u0627\u0645\u0648\u0641\u0642: ",
                    "Login failed: ",
                    "\u041E\u0448\u0438\u0431\u043A\u0430 \u0432\u0445\u043E\u0434\u0430: ");
            activity.runOnUiThread(() -> {
                reEnableButton(activity);
                Toast.makeText(activity, prefix + msg, Toast.LENGTH_LONG).show();
            });
        }
    }

    private static void reEnableButton(Activity activity) {
        try {
            Button b = findButton(activity.getWindow().getDecorView());
            if (b != null) {
                b.setEnabled(true);
                b.setText(loc(activity, "\u0648\u0631\u0648\u062F", "Sign In", "\u0412\u043E\u0439\u0442\u0438"));
            }
        } catch (Exception ignored) {}
    }

    private static Button findButton(View v) {
        if (v instanceof Button) return (Button) v;
        if (v instanceof ViewGroup) {
            ViewGroup vg = (ViewGroup) v;
            for (int i = 0; i < vg.getChildCount(); i++) {
                Button b = findButton(vg.getChildAt(i));
                if (b != null) return b;
            }
        }
        return null;
    }

    static void handleSessionToken(Activity activity, String sessionToken) {}
    static void handleRedirect(Activity a, Intent i) {}
    static void handleCookiesAndRetry(String cookies, String userAgent) {}
}