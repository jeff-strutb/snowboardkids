package com.strutb.snowboardkids2;

import android.app.Activity;
import android.content.Context;
import android.content.pm.ApplicationInfo;
import android.content.res.Configuration;
import android.media.AudioAttributes;
import android.media.AudioFocusRequest;
import android.media.AudioManager;
import android.os.Build;
import android.os.Bundle;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.view.Display;
import android.view.KeyEvent;
import android.view.Surface;
import android.view.View;
import android.view.Window;
import android.view.WindowInsets;
import android.view.WindowInsetsController;
import android.view.WindowManager;
import android.window.OnBackInvokedDispatcher;

import org.libsdl.app.SDLActivity;
import org.libsdl.app.SDLSurface;

/**
 * The game's one activity: SDL's, which runs the program on a thread of its own and brings it
 * keys, touches, controllers and sound, with what host_android.c needs beyond that: the whole
 * screen, its fastest rate, the window's coming and going told in time, the edges nothing may be
 * put under, the Back gesture, the motor and the other programs' sound.
 */
public final class GameActivity extends SDLActivity {
    private boolean resumed;
    private AudioManager sound;
    private AudioFocusRequest soundAsked;
    private static Vibrator motor;
    private static final AudioAttributes GAME = new AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_GAME).setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build();

    /* host_android.c */
    static native void begin(String files);             /* once the program is loaded */
    static native void play(String[] arguments);        /* the program: it does not come back */
    static native void setting(String name, String value);
    static native void seen(boolean on);                /* the activity is on the screen */
    static native void focus(boolean on);               /* it is what the player uses */
    static native void window(Surface surface, int width, int height);  /* null: it is taken away on return */
    static native void edges(int left, int top, int right, int bottom, float dpi);
    static native void back();
    static native void quiet(boolean on);               /* another program has the sound */
    static native void near(Activity activity);         /* Bluetooth play may begin (Near.java) */

    /* ---- SDL's start, for a program in one library with SDL inside ---- */
    @Override
    protected String[] getLibraries() {
        return new String[] { "snowboardkids2" };
    }

    @Override
    public void loadLibraries() {
        super.loadLibraries();
        begin(getFilesDir().getAbsolutePath());
    }

    /* A build that can be debugged takes the program's arguments and environment from what starts it:
     * am start -n .../.GameActivity --es args "--frames 600" --es env "SBK_STATS=1 SBK_LOG=1" */
    @Override
    protected void main() {
        String args = "", env = "";
        if ((getApplicationInfo().flags & ApplicationInfo.FLAG_DEBUGGABLE) != 0 && getIntent() != null) {
            args = extra("args");
            env = extra("env");
        }
        for (String s : env.split(" ")) {
            int at = s.indexOf('=');
            if (at > 0)
                setting(s.substring(0, at), s.substring(at + 1));
        }
        play(args.isEmpty() ? new String[0] : args.split(" "));
    }

    private String extra(String name) {
        String s = getIntent().getStringExtra(name);
        return s == null ? "" : s.trim();
    }

    @Override
    protected SDLSurface createSDLSurface(Context context) {
        return new GameSurface(context);
    }

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        if (mBrokenLibraries)
            return;
        near(this);
        setVolumeControlStream(AudioManager.STREAM_MUSIC);
        sound = (AudioManager) getSystemService(Context.AUDIO_SERVICE);
        motor = (Vibrator) getSystemService(Context.VIBRATOR_SERVICE);
        if (Build.VERSION.SDK_INT >= 33)        /* (before that Back is a key, and SDL's) */
            getOnBackInvokedDispatcher().registerOnBackInvokedCallback(
                    OnBackInvokedDispatcher.PRIORITY_DEFAULT, GameActivity::back);
        fastest();
    }

    /* ---- the screen ---- */
    /* SDL's word for "full screen" or "not": this game is never anything else. The manifest says
     * how it is held */
    @Override
    protected boolean sendCommand(int command, Object data) {
        if (command != COMMAND_CHANGE_WINDOW_STYLE)
            return super.sendCommand(command, data);
        runOnUiThread(this::wholeScreen);
        return true;
    }

    @Override
    public void setOrientationBis(int w, int h, boolean resizable, String hint) {
    }

    @SuppressWarnings("deprecation")
    private void wholeScreen() {
        Window w = getWindow();
        WindowManager.LayoutParams a = w.getAttributes();
        if (Build.VERSION.SDK_INT >= 28) {
            int mode = Build.VERSION.SDK_INT >= 30 ? WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS
                    : WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
            if (a.layoutInDisplayCutoutMode != mode) {
                a.layoutInDisplayCutoutMode = mode;
                w.setAttributes(a);
            }
        }
        if (Build.VERSION.SDK_INT >= 30) {
            w.setDecorFitsSystemWindows(false);
            WindowInsetsController c = w.getDecorView().getWindowInsetsController();
            if (c != null) {
                c.setSystemBarsBehavior(WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
                c.hide(WindowInsets.Type.systemBars());
            }
        } else {
            w.getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_FULLSCREEN | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
                    | View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
                    | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION | View.SYSTEM_UI_FLAG_LAYOUT_STABLE);
        }
    }

    /* The display's highest rate at the size it has now is asked for; its rate is the pictures' */
    float fastest() {
        Display d = getWindowManager().getDefaultDisplay();
        Display.Mode now = d.getMode(), best = now;
        for (Display.Mode m : d.getSupportedModes())
            if (m.getPhysicalWidth() == now.getPhysicalWidth() && m.getPhysicalHeight() == now.getPhysicalHeight()
                    && m.getRefreshRate() > best.getRefreshRate())
                best = m;
        WindowManager.LayoutParams a = getWindow().getAttributes();
        if (a.preferredDisplayModeId != best.getModeId()) {
            a.preferredDisplayModeId = best.getModeId();
            getWindow().setAttributes(a);
        }
        return best.getRefreshRate();
    }

    @Override
    public void onConfigurationChanged(Configuration c) {
        super.onConfigurationChanged(c);
        if (!mBrokenLibraries)
            fastest();                          /* (a phone that was unfolded has another display) */
    }

    /* Back comes as a key too where the callback above has it already */
    @Override
    public boolean dispatchKeyEvent(KeyEvent e) {
        if (Build.VERSION.SDK_INT >= 33 && e.getKeyCode() == KeyEvent.KEYCODE_BACK)
            return false;
        return super.dispatchKeyEvent(e);
    }

    /* ---- into the background and back ---- */
    @Override
    protected void onStart() {
        if (!mBrokenLibraries)
            seen(true);
        super.onStart();
    }

    @Override
    protected void onResume() {
        super.onResume();
        resumed = true;
        used(hasWindowFocus());
    }

    @Override
    public void onWindowFocusChanged(boolean has) {
        super.onWindowFocusChanged(has);
        if (has)
            wholeScreen();
        if (!mBrokenLibraries)
            ((GameSurface) mSurface).edges();
        used(has && resumed);
    }

    @Override
    protected void onPause() {
        resumed = false;
        used(false);
        super.onPause();
    }

    @Override
    protected void onStop() {
        if (!mBrokenLibraries)
            seen(false);
        super.onStop();
    }

    private void used(boolean on) {
        if (mBrokenLibraries)
            return;
        focus(on);
        if (sound == null)
            return;
        if (!on) {
            if (soundAsked != null)
                sound.abandonAudioFocusRequest(soundAsked);
            soundAsked = null;
        } else if (soundAsked == null) {
            quiet(false);
            /* music the player has on, and a call he is in, are left alone: the game is heard with them */
            if (sound.isMusicActive() || sound.getMode() != AudioManager.MODE_NORMAL)
                return;
            soundAsked = new AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN).setAudioAttributes(GAME)
                    .setOnAudioFocusChangeListener(GameActivity::soundChanged).build();
            sound.requestAudioFocus(soundAsked);
        }
    }

    /* (what may go on more quietly the system turns down itself) */
    private static void soundChanged(int how) {
        if (how == AudioManager.AUDIOFOCUS_GAIN)
            quiet(false);
        else if (how == AudioManager.AUDIOFOCUS_LOSS || how == AudioManager.AUDIOFOCUS_LOSS_TRANSIENT)
            quiet(true);
    }

    /* ---- called by host_android.c, from any thread ---- */
    /* the phone's motor, until it is told otherwise; whether there is one */
    static boolean rumble(boolean on) {
        final Vibrator v = motor;
        Activity a = mSingleton;
        if (v == null || a == null || !v.hasVibrator())
            return false;
        a.runOnUiThread(() -> {
            if (on)
                v.vibrate(VibrationEffect.createWaveform(new long[] { 0, 1000 }, 0), GAME);
            else
                v.cancel();
        });
        return true;
    }

    /* the program has come to its end */
    static void over() {
        Activity a = mSingleton;
        if (a != null)
            a.finishAndRemoveTask();
    }
}
