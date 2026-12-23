package com.strutb.snowboardkids2;

import android.app.Activity;
import android.content.Context;
import android.content.pm.PackageManager;
import android.net.wifi.p2p.WifiP2pConfig;
import android.net.wifi.p2p.WifiP2pGroup;
import android.net.wifi.p2p.WifiP2pManager;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;

import java.net.InetAddress;
import java.security.SecureRandom;

/**
 * near.h's Wi-Fi of Android: Wi-Fi Direct, from Android 10 on.
 *
 * The host makes a group with a name and a password of its own for this game and tells both over
 * Bluetooth; a guest who has them is let in without a question to either player. In the group
 * the host has an address, and the datagrams are near_android.c's. All of this is on the
 * activity's thread; whatever fails is tried again a few times and then left to Bluetooth.
 */
@SuppressWarnings("MissingPermission")
final class Direct {
    private static final String TAG = "near";
    private static final String NAME = "DIRECT-sb-";
    private static final int LOOK_MS = 700, AGAIN_MS = 3000, LAST_MS = 400, TRIES = 5;
    private static final int LOOKS = 40;                /* and so often is a group waited for */

    /* near_android.c */
    static native void ready(String name, String password);
    static native void joined(byte[] host);

    private final Activity activity;
    private final WifiP2pManager manager;
    private final Handler on = new Handler(Looper.getMainLooper());
    private WifiP2pManager.Channel channel;
    private boolean hosts, wanted, made;
    private String name, password;
    private int tries;

    Direct(Activity activity) {
        this.activity = activity;
        boolean there = Build.VERSION.SDK_INT >= 29
                && activity.getPackageManager().hasSystemFeature(PackageManager.FEATURE_WIFI_DIRECT);
        manager = there ? (WifiP2pManager) activity.getSystemService(Context.WIFI_P2P_SERVICE) : null;
    }

    /* ---- called by near_android.c, from any thread ---- */
    boolean there() {
        return manager != null;
    }

    void host() {
        on.post(() -> {
            String letters = "abcdefghjkmnpqrstuvwxyz23456789";
            SecureRandom r = new SecureRandom();
            StringBuilder s = new StringBuilder();
            for (int i = 0; i < 24; i++)
                s.append(letters.charAt(r.nextInt(letters.length())));
            begin(true, NAME + s.substring(0, 8), s.substring(8));
        });
    }

    void join(String name, String password) {
        on.post(() -> begin(false, name, password));
    }

    void end() {
        on.post(() -> {
            wanted = false;
            on.removeCallbacksAndMessages(this);
            on.postAtTime(this::leave, this, android.os.SystemClock.uptimeMillis() + LAST_MS);
        });
    }

    /* ---- the activity's thread ---- */
    private void later(Runnable what, int ms) {
        on.postAtTime(() -> {
            if (wanted)
                attempt(what);
        }, this, android.os.SystemClock.uptimeMillis() + ms);
    }

    private void attempt(Runnable what) {
        try {
            what.run();
        } catch (RuntimeException e) {                  /* (not allowed, or not by this telephone) */
            Log.w(TAG, "no Wi-Fi Direct", e);
        }
    }

    private void begin(boolean hosts, String name, String password) {
        on.removeCallbacksAndMessages(this);
        this.hosts = hosts;
        this.name = name;
        this.password = password;
        wanted = true;
        tries = 0;
        if (channel == null)
            channel = manager.initialize(activity, Looper.getMainLooper(), () -> channel = null);
        attempt(this::clear);
    }

    /* a group of ours from before goes first; somebody else's (a television's) is left alone */
    private void clear() {
        if (channel == null)
            return;
        manager.requestGroupInfo(channel, g -> attempt(() -> {
            if (!wanted)
                return;
            if (g == null)
                make();
            else if (g.getNetworkName() != null && g.getNetworkName().startsWith(NAME))
                manager.removeGroup(channel, then(() -> later(this::make, LOOK_MS)));
            else
                Log.i(TAG, "Wi-Fi Direct is in use");
        }));
    }

    private void make() {
        WifiP2pConfig.Builder b = new WifiP2pConfig.Builder().setNetworkName(name).setPassphrase(password)
                .enablePersistentMode(false);
        if (hosts)                                      /* (Bluetooth has the other band) */
            b.setGroupOperatingBand(tries % 2 == 0 ? WifiP2pConfig.GROUP_OWNER_BAND_5GHZ : WifiP2pConfig.GROUP_OWNER_BAND_AUTO);
        WifiP2pManager.ActionListener done = new WifiP2pManager.ActionListener() {
            @Override
            public void onSuccess() {
                made = true;
                later(() -> look(LOOKS), LOOK_MS);
            }

            @Override
            public void onFailure(int why) {
                Log.i(TAG, "Wi-Fi Direct: " + why);
                again();
            }
        };
        if (hosts)
            manager.createGroup(channel, b.build(), done);
        else
            manager.connect(channel, b.build(), done);
    }

    private void again() {
        if (wanted && ++tries < TRIES)
            later(this::clear, AGAIN_MS);
    }

    private void look(int left) {
        manager.requestConnectionInfo(channel, info -> attempt(() -> {
            InetAddress a = info == null ? null : info.groupOwnerAddress;
            if (!wanted)
                return;
            if (info == null || !info.groupFormed || a == null || info.isGroupOwner != hosts) {
                if (left > 0) {
                    later(() -> look(left - 1), LOOK_MS);
                } else {
                    manager.cancelConnect(channel, null);
                    again();
                }
            } else if (hosts) {
                manager.requestGroupInfo(channel, (WifiP2pGroup g) -> {
                    if (wanted && g != null)
                        ready(g.getNetworkName(), g.getPassphrase());
                });
            } else {
                joined(a.getAddress());
            }
        }));
    }

    private void leave() {
        if (!made || channel == null)
            return;
        made = false;
        attempt(() -> {
            if (!hosts)
                manager.cancelConnect(channel, null);
            manager.requestGroupInfo(channel, g -> {
                if (g != null && g.getNetworkName() != null && g.getNetworkName().startsWith(NAME))
                    manager.removeGroup(channel, null);
            });
        });
    }

    private WifiP2pManager.ActionListener then(Runnable what) {
        return new WifiP2pManager.ActionListener() {
            @Override
            public void onSuccess() {
                what.run();
            }

            @Override
            public void onFailure(int why) {
                what.run();
            }
        };
    }
}
