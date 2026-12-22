package com.strutb.snowboardkids2;

import android.content.Context;
import android.graphics.Insets;
import android.graphics.Rect;
import android.os.Build;
import android.util.DisplayMetrics;
import android.view.DisplayCutout;
import android.view.MotionEvent;
import android.view.RoundedCorner;
import android.view.Surface;
import android.view.SurfaceHolder;
import android.view.View;
import android.view.WindowInsets;

import org.libsdl.app.SDLSurface;

import java.util.Collections;

/** What the game is drawn on: SDL's view, with the window handed to host_android.c. */
final class GameSurface extends SDLSurface {
    private final GameActivity activity;

    GameSurface(Context context) {
        super(context);
        activity = (GameActivity) context;
    }

    @Override
    public void surfaceChanged(SurfaceHolder holder, int format, int width, int height) {
        Surface s = holder.getSurface();
        /* (without this a game is held to 60 a second on some displays that can do more) */
        if (Build.VERSION.SDK_INT >= 30)
            s.setFrameRate(activity.fastest(), Surface.FRAME_RATE_COMPATIBILITY_DEFAULT);
        GameActivity.window(s, width, height);
        edges();
        super.surfaceChanged(holder, format, width, height);
    }

    /* the surface is gone once this has returned: by then nothing draws on it any more */
    @Override
    public void surfaceDestroyed(SurfaceHolder holder) {
        GameActivity.window(null, 0, 0);
        super.surfaceDestroyed(holder);
    }

    /* the edges under a camera, a rounded corner or the system's bars. (SDL's own count takes in
     * the strips where the system's gestures begin, which are wide). They are asked of the whole
     * window: a view above this one may keep them to itself */
    @SuppressWarnings("deprecation")
    void edges() {
        int left = 0, top = 0, right = 0, bottom = 0;
        WindowInsets insets = getRootWindowInsets();
        if (insets == null)
            return;
        if (Build.VERSION.SDK_INT >= 30) {
            Insets i = insets.getInsets(WindowInsets.Type.systemBars() | WindowInsets.Type.displayCutout());
            left = i.left;
            top = i.top;
            right = i.right;
            bottom = i.bottom;
        } else if (Build.VERSION.SDK_INT >= 28) {
            DisplayCutout c = insets.getDisplayCutout();
            if (c != null) {
                left = c.getSafeInsetLeft();
                top = c.getSafeInsetTop();
                right = c.getSafeInsetRight();
                bottom = c.getSafeInsetBottom();
            }
        }
        if (Build.VERSION.SDK_INT >= 31)
            for (int at = RoundedCorner.POSITION_TOP_LEFT; at <= RoundedCorner.POSITION_BOTTOM_LEFT; at++) {
                RoundedCorner c = insets.getRoundedCorner(at);
                /* what lies in from both edges by this share of a corner's radius is clear of its curve */
                int in = c == null ? 0 : (int) Math.ceil(c.getRadius() * 0.293);
                if (at == RoundedCorner.POSITION_TOP_LEFT || at == RoundedCorner.POSITION_BOTTOM_LEFT)
                    left = Math.max(left, in);
                else
                    right = Math.max(right, in);
                if (at == RoundedCorner.POSITION_TOP_LEFT || at == RoundedCorner.POSITION_TOP_RIGHT)
                    top = Math.max(top, in);
                else
                    bottom = Math.max(bottom, in);
            }
        GameActivity.edges(left, top, right, bottom, dpi());
    }

    @Override
    public WindowInsets onApplyWindowInsets(View v, WindowInsets insets) {
        edges();
        return super.onApplyWindowInsets(v, insets);
    }

    /* pixels to an inch: what the display says, unless that is far from the size the system goes by
     * (some displays say anything) */
    private float dpi() {
        DisplayMetrics m = getResources().getDisplayMetrics();
        return m.xdpi > m.densityDpi * 0.6f && m.xdpi < m.densityDpi * 1.6f ? m.xdpi : m.densityDpi;
    }

    /* a thumb that begins at the screen's edge plays; it does not go Back. (With the bars hidden the
     * system grants that for the whole edge) */
    @Override
    protected void onLayout(boolean changed, int l, int t, int r, int b) {
        super.onLayout(changed, l, t, r, b);
        if (Build.VERSION.SDK_INT >= 29)
            setSystemGestureExclusionRects(Collections.singletonList(new Rect(0, 0, r - l, b - t)));
    }

    /* touches as they come, not gathered up for the next picture */
    @Override
    public boolean onTouch(View v, MotionEvent e) {
        if (e.getActionMasked() == MotionEvent.ACTION_DOWN)
            requestUnbufferedDispatch(e);
        return super.onTouch(v, e);
    }

    /* SDL's joystick made of how the phone is held: the game has no use for it */
    @Override
    protected void enableSensor(int type, boolean on) {
    }
}
