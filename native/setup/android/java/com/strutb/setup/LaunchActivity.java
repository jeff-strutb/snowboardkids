/* LaunchActivity.java: what the icon of a release starts: the game, or, where its data has not been made on this device
 * or is another version's, the setup. It shows nothing itself. Both games have it: the
 * manifest names the game's library and activity ("setup.library", "setup.game"). */
package com.strutb.setup;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Bundle;

public final class LaunchActivity extends Activity {
    static final int ASK = 0, READY = 3;        /* setup.h */

    private static native int look(String home);    /* setup_android.c */

    private static String named(Context c, String what) {
        try {
            return c.getPackageManager().getApplicationInfo(c.getPackageName(), PackageManager.GET_META_DATA).metaData.getString(what);
        } catch (PackageManager.NameNotFoundException e) {
            throw new IllegalStateException(e);         /* (this app is there) */
        }
    }

    static void load(Context c) {
        System.loadLibrary(named(c, "setup.library"));
    }

    static Intent game(Context c) {
        return new Intent().setClassName(c, named(c, "setup.game"));
    }

    static int look(Context c) {
        return look(c.getNoBackupFilesDir().getAbsolutePath());
    }

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        load(this);
        Intent next = look(this) == READY ? game(this) : new Intent(this, SetupActivity.class);
        if (getIntent().getExtras() != null)
            next.putExtras(getIntent().getExtras());    /* (a test's, which only a build for tests looks at) */
        startActivity(next);
        finish();
    }
}
