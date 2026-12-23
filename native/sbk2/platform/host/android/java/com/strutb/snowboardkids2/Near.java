package com.strutb.snowboardkids2;

import android.Manifest;
import android.app.Activity;
import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothGatt;
import android.bluetooth.BluetoothGattCallback;
import android.bluetooth.BluetoothGattCharacteristic;
import android.bluetooth.BluetoothGattServer;
import android.bluetooth.BluetoothGattServerCallback;
import android.bluetooth.BluetoothGattService;
import android.bluetooth.BluetoothManager;
import android.bluetooth.BluetoothProfile;
import android.bluetooth.BluetoothServerSocket;
import android.bluetooth.BluetoothSocket;
import android.bluetooth.le.AdvertiseCallback;
import android.bluetooth.le.AdvertiseData;
import android.bluetooth.le.AdvertiseSettings;
import android.bluetooth.le.BluetoothLeAdvertiser;
import android.bluetooth.le.BluetoothLeScanner;
import android.bluetooth.le.ScanCallback;
import android.bluetooth.le.ScanFilter;
import android.bluetooth.le.ScanResult;
import android.bluetooth.le.ScanSettings;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Build;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.ParcelUuid;
import android.os.Process;
import android.util.Log;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.UUID;

/**
 * near.h's part of Android: Bluetooth Low Energy, from Android 10 on.
 *
 * The host listens for L2CAP channels, puts their number in a characteristic and shows the
 * service. Who looks for games connects to every host he sees, reads the number and opens the
 * channel. A channel has two threads, one for each direction; the packets are near.c's.
 *
 * All else is on one thread (on). It looks once a second at what is wanted and does what is
 * missing: the player may say yes late, or switch Bluetooth on or off. The service stays as it
 * was made once, for a telephone remembers another's; only whether it is shown changes.
 */
@SuppressWarnings({ "deprecation", "MissingPermission" })
final class Near {
    private static final String TAG = "near";
    private static final UUID SERVICE = UUID.fromString("5B0A1C50-7E0D-4E5B-9C1F-53424B320001");
    private static final UUID NUMBER = UUID.fromString("5B0A1C50-7E0D-4E5B-9C1F-53424B320002");
    private static final int NONE = 0, ON = 1, OFF = 2, DENIED = 3;     /* near.h's */
    private static final int NOTHING = 0, SEEN = 1, LOOKS = 2;
    private static final int LOOK_MS = 1000, CONNECTS_MS = 8000, AGAIN_MS = 1500, LAST_MS = 300;
    private static final int MOST_HOSTS = 4;                            /* connected to at a time */
    private static final int FRAME = 1203;

    /* near_android.c */
    static native int linked();
    static native void unlinked(int link);
    static native boolean came(int link, byte[] bytes, int size);
    static native int next(int link, byte[] bytes);     /* waits a while */

    private final Activity activity;
    private final BluetoothManager manager;
    private final BluetoothAdapter adapter;
    private Handler on;
    private final boolean wifi;                         /* this telephone has Wi-Fi Direct */
    private volatile int state;
    private int wants;
    private boolean asked, askedOn;                     /* the player, since open */
    private BluetoothServerSocket server;
    private BluetoothGattServer service;
    private AdvertiseCallback shown;
    private ScanCallback looks;
    private final HashMap<String, Host> hosts = new HashMap<>();

    Near(Activity activity, boolean wifi) {
        this.activity = activity;
        this.wifi = wifi;
        manager = (BluetoothManager) activity.getSystemService(Context.BLUETOOTH_SERVICE);
        adapter = manager == null ? null : manager.getAdapter();
        boolean there = Build.VERSION.SDK_INT >= 29 && adapter != null
                && activity.getPackageManager().hasSystemFeature(PackageManager.FEATURE_BLUETOOTH_LE);
        state = there ? ON : NONE;
    }

    /* ---- called by near_android.c, from any thread ---- */
    int state() {
        return state;
    }

    synchronized void open(boolean seen) {
        if (state == NONE)
            return;
        if (on == null) {
            HandlerThread t = new HandlerThread("near", Process.THREAD_PRIORITY_DISPLAY);
            t.start();
            on = new Handler(t.getLooper());
        }
        on.post(() -> {
            wants = seen ? SEEN : LOOKS;
            asked = askedOn = false;
            look();
        });
    }

    /* the links there are end by near.c's word */
    synchronized void close() {
        if (on != null)
            on.post(() -> {
                wants = NOTHING;
                look();
            });
    }

    /* ---- what is wanted, as far as it can be had now ---- */
    private void look() {
        on.removeCallbacksAndMessages(this);
        try {
            if (wants != NOTHING && allowed() && switchedOn()) {
                state = ON;
                if (wants == SEEN)
                    show();
                else
                    search();
            }
            if (wants != SEEN)
                hide();
            if (wants != LOOKS)
                searchEnd();
        } catch (SecurityException e) {                 /* (a yes that was taken back) */
            Log.w(TAG, "not allowed", e);
            state = DENIED;
        }
        if (wants != NOTHING)
            on.postAtTime(this::look, this, android.os.SystemClock.uptimeMillis() + LOOK_MS);
    }

    private boolean allowed() {
        List<String> missing = new ArrayList<>();
        String[] needed = Build.VERSION.SDK_INT >= 31
                ? new String[] { Manifest.permission.BLUETOOTH_CONNECT,
                        wants == SEEN ? Manifest.permission.BLUETOOTH_ADVERTISE : Manifest.permission.BLUETOOTH_SCAN }
                : wants == LOOKS ? new String[] { Manifest.permission.ACCESS_FINE_LOCATION } : new String[0];
        for (String p : needed)
            if (activity.checkSelfPermission(p) != PackageManager.PERMISSION_GRANTED)
                missing.add(p);
        boolean may = missing.isEmpty();
        /* what Wi-Fi Direct needs: without it all goes over Bluetooth. (From 13 on it is one question
         * with Bluetooth's) */
        if (wifi && activity.checkSelfPermission(wifiNeeds()) != PackageManager.PERMISSION_GRANTED && !missing.contains(wifiNeeds()))
            missing.add(wifiNeeds());
        if (missing.contains(Manifest.permission.ACCESS_FINE_LOCATION))
            missing.add(Manifest.permission.ACCESS_COARSE_LOCATION);    /* (one is not asked for without the other) */
        if (!missing.isEmpty() && !asked) {
            asked = true;
            activity.runOnUiThread(() -> activity.requestPermissions(missing.toArray(new String[0]), 1));
        }
        if (!may)
            state = DENIED;
        return may;
    }

    private static String wifiNeeds() {
        return Build.VERSION.SDK_INT >= 33 ? Manifest.permission.NEARBY_WIFI_DEVICES : Manifest.permission.ACCESS_FINE_LOCATION;
    }

    private boolean switchedOn() {
        if (adapter.isEnabled())
            return true;
        state = OFF;
        hosts.clear();
        shown = null;                                   /* (all of it has gone with the radio) */
        looks = null;
        service = null;
        shut();
        if (!askedOn) {
            askedOn = true;
            activity.runOnUiThread(() -> {
                try {
                    activity.startActivity(new Intent(BluetoothAdapter.ACTION_REQUEST_ENABLE));
                } catch (RuntimeException e) {
                    Log.w(TAG, "cannot be switched on from here", e);
                }
            });
        }
        return false;
    }

    /* ---- the host ---- */
    private void shut() {
        BluetoothServerSocket s = server;
        server = null;
        if (s != null)
            try {
                s.close();
            } catch (IOException e) {
                Log.w(TAG, "close", e);
            }
    }

    private void show() {
        if (server == null)
            try {
                BluetoothServerSocket s = adapter.listenUsingInsecureL2capChannel();
                server = s;
                new Thread(() -> accept(s), "near accept").start();
                if (service != null)
                    service.close();
                service = null;
            } catch (IOException e) {
                Log.w(TAG, "no channel", e);
                return;
            }
        if (service == null) {
            serve(server.getPsm());
            return;                                     /* (onServiceAdded goes on) */
        }
        BluetoothLeAdvertiser a = adapter.getBluetoothLeAdvertiser();
        if (shown != null || a == null || service.getService(SERVICE) == null)
            return;
        shown = new AdvertiseCallback() {
            @Override
            public void onStartFailure(int why) {
                Log.w(TAG, "not shown: " + why);
                on.post(() -> {
                    if (shown == this)
                        shown = null;                   /* (look tries again) */
                });
            }
        };
        a.startAdvertising(new AdvertiseSettings.Builder().setAdvertiseMode(AdvertiseSettings.ADVERTISE_MODE_LOW_LATENCY)
                .setTxPowerLevel(AdvertiseSettings.ADVERTISE_TX_POWER_HIGH).setConnectable(true).setTimeout(0).build(),
                new AdvertiseData.Builder().addServiceUuid(new ParcelUuid(SERVICE)).build(), shown);
    }

    private void serve(int psm) {
        byte[] number = { (byte) psm, (byte) (psm >> 8) };
        service = manager.openGattServer(activity, new BluetoothGattServerCallback() {
            @Override
            public void onServiceAdded(int status, BluetoothGattService s) {
                on.post(Near.this::look);
            }

            @Override
            public void onCharacteristicReadRequest(BluetoothDevice device, int request, int offset, BluetoothGattCharacteristic c) {
                on.post(() -> {
                    if (service != null)
                        service.sendResponse(device, request, BluetoothGatt.GATT_SUCCESS, offset,
                                offset < number.length ? java.util.Arrays.copyOfRange(number, offset, number.length) : new byte[0]);
                });
            }
        });
        if (service == null)
            return;
        BluetoothGattService s = new BluetoothGattService(SERVICE, BluetoothGattService.SERVICE_TYPE_PRIMARY);
        s.addCharacteristic(new BluetoothGattCharacteristic(NUMBER, BluetoothGattCharacteristic.PROPERTY_READ,
                BluetoothGattCharacteristic.PERMISSION_READ));
        service.addService(s);
    }

    private void hide() {
        BluetoothLeAdvertiser a = adapter.getBluetoothLeAdvertiser();
        if (shown != null && a != null)
            a.stopAdvertising(shown);
        shown = null;
    }

    private void accept(BluetoothServerSocket s) {
        try {
            for (;;)
                run(s.accept(), null);
        } catch (IOException e) {
            on.post(() -> {
                if (server == s)
                    shut();
            });
        }
    }

    /* ---- who looks for games ---- */
    private void search() {
        BluetoothLeScanner s = adapter.getBluetoothLeScanner();
        if (looks != null || s == null)
            return;
        looks = new ScanCallback() {
            @Override
            public void onScanResult(int type, ScanResult r) {
                on.post(() -> found(r.getDevice()));
            }

            @Override
            public void onScanFailed(int why) {
                Log.w(TAG, "no search: " + why);
                on.postDelayed(() -> {
                    if (looks == this)
                        looks = null;
                }, 5000);
            }
        };
        s.startScan(Collections.singletonList(new ScanFilter.Builder().setServiceUuid(new ParcelUuid(SERVICE)).build()),
                new ScanSettings.Builder().setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY).build(), looks);
    }

    private void searchEnd() {
        BluetoothLeScanner s = adapter.getBluetoothLeScanner();
        if (looks != null && s != null)
            s.stopScan(looks);
        looks = null;
    }

    private void found(BluetoothDevice d) {
        if (wants != LOOKS || hosts.containsKey(d.getAddress()) || hosts.size() >= MOST_HOSTS)
            return;
        Host h = new Host(d);
        hosts.put(d.getAddress(), h);
        try {
            h.gatt = d.connectGatt(activity, false, h, BluetoothDevice.TRANSPORT_LE,
                    BluetoothDevice.PHY_LE_1M_MASK | BluetoothDevice.PHY_LE_2M_MASK, on);
        } catch (SecurityException e) {
            Log.w(TAG, "not allowed", e);
        }
        if (h.gatt == null)
            h.end();
        else
            on.postDelayed(() -> {
                if (!h.linked)
                    h.end();
            }, CONNECTS_MS);
    }

    /* a host that is connected to. The connection is kept as long as the channel: it holds the
     * short interval that was asked for */
    private final class Host extends BluetoothGattCallback {
        private final BluetoothDevice device;
        private BluetoothGatt gatt;
        private BluetoothSocket socket;
        private boolean linked, ended;

        Host(BluetoothDevice device) {
            this.device = device;
        }

        @Override
        public void onConnectionStateChange(BluetoothGatt g, int status, int now) {
            if (now == BluetoothProfile.STATE_CONNECTED) {
                g.requestConnectionPriority(BluetoothGatt.CONNECTION_PRIORITY_HIGH);
                g.setPreferredPhy(BluetoothDevice.PHY_LE_2M_MASK, BluetoothDevice.PHY_LE_2M_MASK, BluetoothDevice.PHY_OPTION_NO_PREFERRED);
                g.discoverServices();
            } else if (now == BluetoothProfile.STATE_DISCONNECTED) {
                end();
            }
        }

        @Override
        public void onServicesDiscovered(BluetoothGatt g, int status) {
            BluetoothGattService s = g.getService(SERVICE);
            BluetoothGattCharacteristic c = s == null ? null : s.getCharacteristic(NUMBER);
            if (c == null || !g.readCharacteristic(c))
                end();
        }

        @Override
        public void onCharacteristicRead(BluetoothGatt g, BluetoothGattCharacteristic c, int status) {
            byte[] b = c.getValue();
            if (status != BluetoothGatt.GATT_SUCCESS || b == null || b.length < 2 || ended) {
                end();
                return;
            }
            int psm = (b[0] & 0xFF) | (b[1] & 0xFF) << 8;
            new Thread(() -> channel(psm), "near connect").start();
        }

        private void channel(int psm) {
            BluetoothSocket s = null;
            try {
                s = device.createInsecureL2capChannel(psm);
                BluetoothSocket mine = s;
                on.post(() -> {
                    socket = mine;
                    if (ended)
                        shutSocket(mine);
                });
                s.connect();
                on.post(() -> linked = true);
                run(s, this);
            } catch (IOException | RuntimeException e) {
                Log.w(TAG, "no channel", e);
                if (s != null)
                    shutSocket(s);
                on.post(this::end);
            }
        }

        /* on */
        void end() {
            if (ended)
                return;
            ended = true;
            if (socket != null)
                shutSocket(socket);
            if (gatt != null) {
                gatt.disconnect();
                gatt.close();
            }
            on.postDelayed(() -> hosts.remove(device.getAddress(), this), AGAIN_MS);
        }
    }

    /* ---- a channel ---- */
    private static void shutSocket(BluetoothSocket s) {
        try {
            s.close();
        } catch (IOException e) {
            Log.w(TAG, "close", e);
        }
    }

    private void run(BluetoothSocket s, Host host) {
        int link = linked();
        if (link == 0) {
            shutSocket(s);
            if (host != null)
                on.post(host::end);
            return;
        }
        new Thread(() -> writes(s, link), "near writes").start();
        new Thread(() -> {
            reads(s, link);
            unlinked(link);
            shutSocket(s);
            if (host != null)
                on.post(host::end);
        }, "near reads").start();
    }

    private static void reads(BluetoothSocket s, int link) {
        byte[] b = new byte[4096];
        Process.setThreadPriority(Process.THREAD_PRIORITY_URGENT_DISPLAY);
        try {
            InputStream in = s.getInputStream();
            for (int n = in.read(b); n > 0; n = in.read(b))
                if (!came(link, b, n))
                    return;
        } catch (IOException e) {
            Log.i(TAG, "link " + link + ": " + e.getMessage());
        }
    }

    private static void writes(BluetoothSocket s, int link) {
        byte[] b = new byte[FRAME];
        Process.setThreadPriority(Process.THREAD_PRIORITY_URGENT_DISPLAY);
        try {
            OutputStream out = s.getOutputStream();
            for (int n = next(link, b); n >= 0; n = next(link, b))
                if (n > 0)
                    out.write(b, 0, n);
            Thread.sleep(LAST_MS);                      /* (what was written last is still on its way) */
        } catch (IOException | InterruptedException e) {
            Log.i(TAG, "link " + link + ": " + e.getMessage());
        }
        shutSocket(s);
    }
}
