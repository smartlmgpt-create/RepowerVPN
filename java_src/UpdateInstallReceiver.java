package io.polyvpn;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInstaller;
import android.os.Parcelable;
import android.util.Log;

public final class UpdateInstallReceiver extends BroadcastReceiver {

    static final String ACTION_STATUS = "io.repower.vpn.UPDATE_INSTALL_STATUS.";

    @Override
    public void onReceive(Context context, Intent intent) {
        int status = intent.getIntExtra(
                PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE);
        if (status == PackageInstaller.STATUS_PENDING_USER_ACTION) {
            Parcelable confirmation = intent.getParcelableExtra(Intent.EXTRA_INTENT);
            if (confirmation instanceof Intent) {
                Intent confirm = (Intent) confirmation;
                confirm.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                try {
                    context.startActivity(confirm);
                    DeltaUpdateManager.reportInstallStatus(context, "confirm_install");
                } catch (RuntimeException e) {
                    Log.w("RepowerUpdater", "Could not open Android install confirmation", e);
                    DeltaUpdateManager.finishInstallStatus(context, "install_failed");
                }
            } else {
                DeltaUpdateManager.finishInstallStatus(context, "install_failed");
            }
            return;
        }
        if (status == PackageInstaller.STATUS_SUCCESS) {
            DeltaUpdateManager.finishInstallStatus(context, "install_started");
            return;
        }
        if (status == PackageInstaller.STATUS_FAILURE_ABORTED) {
            DeltaUpdateManager.finishInstallStatus(context, "install_cancelled");
            return;
        }
        Log.w("RepowerUpdater", "Android package installer rejected the update");
        DeltaUpdateManager.finishInstallStatus(context, "install_failed");
    }
}
