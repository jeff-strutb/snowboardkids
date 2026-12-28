/* host_windows.c: the Windows host: a window, the keyboard, the game controllers and sound
 * out. host/win32 under it supplies time, threads and files.
 *
 * The game has a thread of its own and the main thread keeps the window: host_poll_event
 * drains its message queue. Frames are drawn by the Direct3D or the Vulkan renderer into
 * the window (host_window_handle), or arrive as ARGB pixels through host_present, shown
 * scaled with StretchDIBits.
 *
 *   keys      the message's virtual key; the number pad's are told from the arrows and
 *             the keys above them whether or not NumLock is on
 *   sound     WASAPI, shared mode, 32-bit float, on its own thread
 *   pads      every game controller SDL 3 knows (host/sdl/sdl_pads.c, SDL for the
 *             controllers alone, read on a thread of its own)
 *   F11, Alt+Enter   full screen: the window without its frame over its monitor
 *
 * The window's icon is the exe's, or icon.ico beside it when it is there. */
#define WIN32_LEAN_AND_MEAN
#define COBJMACROS
#define CINTERFACE
#include <windows.h>
#include <initguid.h>
#include <mmdeviceapi.h>
#include <audioclient.h>
#include <shlobj.h>
#include <cpuid.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "host.h"
#include "sdl_pads.h"

#define APP_NAME "Snowboard Kids"
#define APP_CLASS "SnowboardKids"

#define WIN_STYLE (WS_OVERLAPPEDWINDOW | WS_CLIPCHILDREN | WS_CLIPSIBLINGS)

static HWND s_win;

/* ---- process -------------------------------------------------------------------- */
static const char *exe_dir(void)
{
    static char here[MAX_PATH];
    char *s;
    if (!here[0]) {
        GetModuleFileNameA(NULL, here, sizeof here);
        if ((s = strrchr(here, '\\')) != NULL)
            *s = 0;
    }
    return here;
}

#ifdef SBK_FIRST_LAUNCH                  /* (a release's saves are with the game, setup/saves.c; here is where they were before) */
#define host_save_dir host_old_save_dir
#endif
const char *host_save_dir(void)
{
    static char dir[MAX_PATH + 32];
    char app[MAX_PATH];
    const char *e = getenv("SBK_SAVEDIR");
    if (dir[0])
        return dir;
    if (e && e[0])
        snprintf(dir, sizeof dir, "%s", e);
    else if (SHGetFolderPathA(NULL, CSIDL_APPDATA, NULL, 0, app) == S_OK)
        snprintf(dir, sizeof dir, "%s\\%s", app, APP_NAME);
    else
        snprintf(dir, sizeof dir, "%s\\save", exe_dir());
    host_mkdir(dir);
    return dir;
}
#undef host_save_dir

const char *host_resource_dir(void)
{
    const char *e = getenv("SBK_RESDIR");
    return e ? e : exe_dir();
}

/* A windowed exe has no console, so what the game and the platform report goes to log.txt
 * in the save folder (new each run), with what this machine is. SBK_LOGFILE names another
 * file; 0 keeps stderr. */
static void log_open(void)
{
    char path[MAX_PATH + 16], cpu[49];
    const char *e = getenv("SBK_LOGFILE");
    unsigned r[4];
    int i;
    OSVERSIONINFOW v;
    LONG (WINAPI *rtl)(OSVERSIONINFOW *);
    LONG (WINAPI *ntres)(ULONG *, ULONG *, ULONG *);
    ULONG lo = 0, hi = 0, cur = 0;
    if (e && e[0] == '0')
        return;
    if (e)
        snprintf(path, sizeof path, "%s", e);
    else
        snprintf(path, sizeof path, "%s\\log.txt", host_save_dir());
    if (!freopen(path, "w", stderr))
        return;
    setvbuf(stderr, NULL, _IONBF, 0);
    memset(cpu, 0, sizeof cpu);
    for (i = 0; i < 3; i++) {
        __cpuid(0x80000002 + i, r[0], r[1], r[2], r[3]);
        memcpy(cpu + 16 * i, r, 16);
    }
    memset(&v, 0, sizeof v);
    v.dwOSVersionInfoSize = sizeof v;
    rtl = (LONG (WINAPI *)(OSVERSIONINFOW *))(void *)GetProcAddress(GetModuleHandleA("ntdll.dll"), "RtlGetVersion");
    if (rtl)
        rtl(&v);
    ntres = (LONG (WINAPI *)(ULONG *, ULONG *, ULONG *))(void *)GetProcAddress(GetModuleHandleA("ntdll.dll"), "NtQueryTimerResolution");
    if (ntres)
        ntres(&lo, &hi, &cur);
    fprintf(stderr, "host: %s on Windows %lu.%lu.%lu, %lu logical processors, timer %.1f ms (finest %.1f)\n", cpu,
            v.dwMajorVersion, v.dwMinorVersion, v.dwBuildNumber, (unsigned long)GetActiveProcessorCount(ALL_PROCESSOR_GROUPS),
            cur / 1e4, hi / 1e4);
}

/* A crash: what it was and where, in the log, before Windows deals with it. A place is an
 * offset into the module it is in; the game's own, added to the image base the exe was linked
 * for, is what addr2line takes. */
#define EXE_BASE 0x140000000ull
static void crash_place(DWORD64 pc)
{
    char path[MAX_PATH] = "?";
    const char *name;
    HMODULE m = NULL;
    if (GetModuleHandleExA(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,
                           (LPCSTR)(ULONG_PTR)pc, &m) && m)
        GetModuleFileNameA(m, path, sizeof path);
    name = strrchr(path, '\\') ? strrchr(path, '\\') + 1 : path;
    fprintf(stderr, "  %s+0x%llx\n", name, (unsigned long long)(pc - (DWORD64)(ULONG_PTR)m));
}

static LONG WINAPI crash_log(EXCEPTION_POINTERS *x)
{
    static volatile LONG once;
    const EXCEPTION_RECORD *r = x->ExceptionRecord;
    CONTEXT c = *x->ContextRecord;
    int i;
    if (InterlockedExchange(&once, 1))
        return EXCEPTION_CONTINUE_SEARCH;
    fprintf(stderr, "host: crash 0x%08lx, thread %lu; places from each module's start (the exe's image base: 0x%llx)\n",
            (unsigned long)r->ExceptionCode, (unsigned long)GetCurrentThreadId(),
            (unsigned long long)EXE_BASE);
    if (r->ExceptionCode == EXCEPTION_ACCESS_VIOLATION && r->NumberParameters >= 2)
        fprintf(stderr, "  %s 0x%llx\n", r->ExceptionInformation[0] == 0 ? "reading" : r->ExceptionInformation[0] == 1 ?
                "writing" : "running", (unsigned long long)r->ExceptionInformation[1]);
    for (i = 0; i < 40 && c.Rip; i++) {
        DWORD64 base, frame;
        PVOID data;
        PRUNTIME_FUNCTION fn;
        crash_place(c.Rip);
        fn = RtlLookupFunctionEntry(c.Rip, &base, NULL);
        if (fn) {
            RtlVirtualUnwind(UNW_FLAG_NHANDLER, base, c.Rip, fn, &c, &data, &frame, NULL);
        } else {                      /* a routine that keeps nothing: its caller is on the stack */
            if (IsBadReadPtr((const void *)c.Rsp, 8))
                break;
            c.Rip = *(const DWORD64 *)c.Rsp;
            c.Rsp += 8;
        }
    }
    fflush(stderr);
    return EXCEPTION_CONTINUE_SEARCH;
}

void host_init(int argc, char **argv)
{
    (void)argc;
    (void)argv;
    log_open();
    SetUnhandledExceptionFilter(crash_log);
    CoInitializeEx(NULL, COINIT_MULTITHREADED);
    sdl_pads_init(1);
}

/* ---- the event queue the window fills and host_poll_event drains ------------------- */
#define QMAX 256
static host_event s_q[QMAX];
static int s_qh, s_qt;
static uint8_t s_held[256];          /* by virtual key: held */

static void qpush(int type, int vk, int down)
{
    int n = (s_qt + 1) % QMAX;
    if (n != s_qh) {
        s_q[s_qt].type = type;
        s_q[s_qt].vk = vk;
        s_q[s_qt].down = down;
        s_qt = n;
    }
}

static void key_event(WPARAM wp, LPARAM lp, int down)
{
    int vk = (int)(wp & 0xFF);
    if (!(lp & (1 << 24))) {
        /* the number pad with NumLock off, or Shift held, sends the arrows' and their
           neighbours' keys, but not as extended ones: its own, by the scan code */
        static const uint8_t k_numpad[] = { VK_NUMPAD7, VK_NUMPAD8, VK_NUMPAD9, 0, VK_NUMPAD4, VK_NUMPAD5, VK_NUMPAD6, 0,
                                            VK_NUMPAD1, VK_NUMPAD2, VK_NUMPAD3, VK_NUMPAD0, VK_DECIMAL };
        int scan = (int)(lp >> 16 & 0xFF);
        if (scan >= 0x47 && scan <= 0x53 && k_numpad[scan - 0x47])
            vk = k_numpad[scan - 0x47];
    }
    if (s_held[vk] == down || (down && lp & (1 << 30)))
        return;                       /* auto-repeat, here or of a key that went down in another window */
    s_held[vk] = (uint8_t)down;
    qpush(HOST_EV_KEY, vk, down);
}

/* ---- the window ----------------------------------------------------------------- */
/* Alt+Enter: the window without its frame over the whole of its monitor, and
 * back to where it was.  The
 * renderers follow the window's size, so the game is not told. */
static int s_full;
static LONG_PTR s_full_style;
static WINDOWPLACEMENT s_full_place;

static void fullscreen_toggle(void)
{
    if (!s_full) {
        MONITORINFO mi;
        mi.cbSize = sizeof mi;
        s_full_place.length = sizeof s_full_place;
        if (!GetWindowPlacement(s_win, &s_full_place) ||
            !GetMonitorInfoA(MonitorFromWindow(s_win, MONITOR_DEFAULTTONEAREST), &mi))
            return;
        s_full_style = GetWindowLongPtrA(s_win, GWL_STYLE);
        SetWindowLongPtrA(s_win, GWL_STYLE, (s_full_style & ~(LONG_PTR)WS_OVERLAPPEDWINDOW) | WS_POPUP);
        SetWindowPos(s_win, HWND_TOP, mi.rcMonitor.left, mi.rcMonitor.top, mi.rcMonitor.right - mi.rcMonitor.left,
                     mi.rcMonitor.bottom - mi.rcMonitor.top, SWP_NOOWNERZORDER | SWP_FRAMECHANGED);
        s_full = 1;
    } else {
        SetWindowLongPtrA(s_win, GWL_STYLE, s_full_style);
        SetWindowPlacement(s_win, &s_full_place);
        SetWindowPos(s_win, NULL, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER | SWP_NOOWNERZORDER | SWP_FRAMECHANGED);
        s_full = 0;
    }
}

void host_window_full(int on)
{
    if (s_win && s_full != (on != 0))
        fullscreen_toggle();
}

static int s_pointer;                /* the pointer is seen */

void host_window_pointer(int on)
{
    POINT p;
    s_pointer = on;
    if (s_win && GetCursorPos(&p))
        SetCursorPos(p.x, p.y);      /* (has WM_SETCURSOR sent, though it did not move) */
}

static LRESULT CALLBACK wnd_proc(HWND h, UINT m, WPARAM wp, LPARAM lp)
{
    switch (m) {
    case WM_KEYDOWN:
    case WM_SYSKEYDOWN:
        if (wp == VK_F11 || (m == WM_SYSKEYDOWN && wp == VK_RETURN)) {   /* full screen: not the game's key */
            if (!(lp & (1 << 30)))                                       /* (not held down: auto-repeat) */
                fullscreen_toggle();
            return 0;
        }
        if (m == WM_SYSKEYDOWN && wp == VK_F4)
            break;                    /* Alt+F4: the window's close */
        key_event(wp, lp, 1);
        return 0;                     /* (Alt alone must not open the window menu) */
    case WM_KEYUP:
    case WM_SYSKEYUP:
        key_event(wp, lp, 0);
        return 0;
    case WM_SYSCOMMAND:
        if ((wp & 0xFFF0) == SC_KEYMENU || (wp & 0xFFF0) == SC_SCREENSAVE || (wp & 0xFFF0) == SC_MONITORPOWER)
            return 0;                 /* (a player with a game controller touches no key) */
        break;
    case WM_SETFOCUS:
        qpush(HOST_EV_FOCUS, 0, 1);
        return 0;
    case WM_KILLFOCUS:
        memset(s_held, 0, sizeof s_held);        /* keys held when the focus leaves go up elsewhere */
        qpush(HOST_EV_FOCUS, 0, 0);
        return 0;
    case WM_GETMINMAXINFO:            /* any shape: the picture fills it */
        ((MINMAXINFO *)lp)->ptMinTrackSize.x = 64;
        ((MINMAXINFO *)lp)->ptMinTrackSize.y = 64;
        return 0;
    case WM_DPICHANGED: {             /* on a monitor of another scale: the size Windows gives it there */
        const RECT *r = (const RECT *)lp;
        if (!s_full)
            SetWindowPos(h, NULL, r->left, r->top, r->right - r->left, r->bottom - r->top, SWP_NOZORDER | SWP_NOACTIVATE);
        return 0;
    }
    case WM_CLOSE:
        qpush(HOST_EV_CLOSE, 0, 0);
        return 0;                     /* host_shutdown closes it, when the run has ended */
    case WM_SETCURSOR:
        if (LOWORD(lp) == HTCLIENT) { /* the game has no use for it but in its pause menu */
            SetCursor(s_pointer ? LoadCursor(NULL, IDC_ARROW) : NULL);
            return TRUE;
        }
        break;
    case WM_LBUTTONDOWN:
        if (s_pointer) {
            int at = s_qt;
            qpush(HOST_EV_CLICK, 0, 1);
            if (s_qt != at) {
                s_q[at].x = (float)(short)LOWORD(lp);
                s_q[at].y = (float)(short)HIWORD(lp);
            }
        }
        return 0;
    }
    return DefWindowProcA(h, m, wp, lp);
}

static int env_is_1(const char *name)
{
    const char *e = getenv(name);
    return e && e[0] == '1';
}

/* A point is a pixel at 96 to the inch and as much more as the monitor's scale says (which
 * Windows 10 tells) */
static int win_dpi(void)
{
    static UINT (WINAPI *of)(HWND);
    static int tried;
    int d;
    if (!tried) {
        tried = 1;
        of = (UINT (WINAPI *)(HWND))(void *)GetProcAddress(GetModuleHandleA("user32.dll"), "GetDpiForWindow");
    }
    d = of ? (int)of(s_win) : 0;
    return d > 0 ? d : 96;
}

/* how much larger the window is than what is drawn in, as it is or was last with its frame */
static void win_frame(int *w, int *h)
{
    static int fw, fh;
    RECT o, c;
    if (!s_full && !IsZoomed(s_win) && !IsIconic(s_win) && GetWindowRect(s_win, &o) && GetClientRect(s_win, &c)) {
        fw = o.right - o.left - c.right;
        fh = o.bottom - o.top - c.bottom;
    }
    *w = fw;
    *h = fh;
}

static int s_was_w, s_was_h, s_was_full;

void host_window_was(int width, int height, int full)
{
    s_was_w = width;
    s_was_h = height;
    s_was_full = full;
}

/* the size of a window that is full screen, maximised or minimised is the one it goes back to */
int host_window_state(int *width, int *height, int *full)
{
    WINDOWPLACEMENT p;
    RECT r;
    int w, h, dpi, fw, fh;
    if (!s_win)
        return 0;
    dpi = win_dpi();
    win_frame(&fw, &fh);
    if (s_full || IsZoomed(s_win) || IsIconic(s_win)) {
        p.length = sizeof p;
        if (s_full)
            p = s_full_place;
        else if (!GetWindowPlacement(s_win, &p))
            return 0;
        w = p.rcNormalPosition.right - p.rcNormalPosition.left - fw;
        h = p.rcNormalPosition.bottom - p.rcNormalPosition.top - fh;
    } else {
        if (!GetClientRect(s_win, &r))
            return 0;
        w = r.right;
        h = r.bottom;
    }
    *width = MulDiv(w, 96, dpi);
    *height = MulDiv(h, 96, dpi);
    *full = s_full;
    return 1;
}

/* The window, not yet shown, given its size on the monitor Windows put it on, and moved to where
 * all of it is in sight: the size it was left with, cut to what there is room for, or twice the
 * size asked for in the same shape, or as large as there is room for. */
static void window_size(int width, int height)
{
    MONITORINFO mi;
    RECT at;
    int dpi = win_dpi(), fw, fh, rw, rh, w, h;
    win_frame(&fw, &fh);
    mi.cbSize = sizeof mi;
    if (!GetMonitorInfoA(MonitorFromWindow(s_win, MONITOR_DEFAULTTOPRIMARY), &mi) || !GetWindowRect(s_win, &at))
        return;
    rw = mi.rcWork.right - mi.rcWork.left - fw;
    rh = mi.rcWork.bottom - mi.rcWork.top - fh;
    if (s_was_w > 0 && s_was_h > 0) {
        w = s_was_w < rw ? MulDiv(s_was_w, dpi, 96) : rw;       /* (a scale is never below 1) */
        h = s_was_h < rh ? MulDiv(s_was_h, dpi, 96) : rh;
        if (w > rw)
            w = rw;
        if (h > rh)
            h = rh;
    } else {
        w = MulDiv(width * 2, dpi, 96);
        h = MulDiv(height * 2, dpi, 96);
        if (h > rh) {
            h = rh;
            w = MulDiv(h, width, height);
        }
        if (w > rw) {
            w = rw;
            h = MulDiv(w, height, width);
        }
    }
    w += fw;
    h += fh;
    if (at.left + w > mi.rcWork.right)
        at.left = mi.rcWork.right - w;
    if (at.top + h > mi.rcWork.bottom)
        at.top = mi.rcWork.bottom - h;
    if (at.left < mi.rcWork.left)
        at.left = mi.rcWork.left;
    if (at.top < mi.rcWork.top)
        at.top = mi.rcWork.top;
    SetWindowPos(s_win, NULL, at.left, at.top, w, h, SWP_NOZORDER | SWP_NOACTIVATE);
}

/* the icon of that file, else the exe's own (game.rc) */
static HANDLE window_icon(const char *file, int cx, int cy)
{
    int w = GetSystemMetrics(cx), h = GetSystemMetrics(cy);
    HANDLE icon = LoadImageA(NULL, file, IMAGE_ICON, w, h, LR_LOADFROMFILE);
    return icon ? icon : LoadImageA(GetModuleHandleA(NULL), MAKEINTRESOURCEA(1), IMAGE_ICON, w, h, 0);
}

int host_window_open(int width, int height, const char *title)
{
    WNDCLASSA wc;
    const char *whole = getenv("SBK_FULLSCREEN");
    char ico[MAX_PATH + 16];
    HANDLE icon;
    if (s_win)
        return 1;
    SetProcessDPIAware();             /* (before Windows 10 1607, which goes by the manifest) */
    memset(&wc, 0, sizeof wc);
    wc.lpfnWndProc = wnd_proc;
    wc.hInstance = GetModuleHandleA(NULL);
    wc.hCursor = LoadCursor(NULL, IDC_ARROW);
    wc.hbrBackground = (HBRUSH)GetStockObject(BLACK_BRUSH);    /* until the first picture */
    wc.lpszClassName = APP_CLASS;
    RegisterClassA(&wc);
    s_win = CreateWindowA(APP_CLASS, title ? title : APP_NAME, WIN_STYLE, CW_USEDEFAULT, CW_USEDEFAULT,
                          width, height, NULL, NULL, wc.hInstance, NULL);
    if (!s_win)
        return 0;
    window_size(width, height);
    snprintf(ico, sizeof ico, "%s\\icon.ico", host_resource_dir());
    icon = window_icon(ico, SM_CXICON, SM_CYICON);
    if (icon)
        SendMessageA(s_win, WM_SETICON, ICON_BIG, (LPARAM)icon);
    icon = window_icon(ico, SM_CXSMICON, SM_CYSMICON);
    if (icon)
        SendMessageA(s_win, WM_SETICON, ICON_SMALL, (LPARAM)icon);
    ShowWindow(s_win, env_is_1("SBK_NOACTIVATE") ? SW_SHOWNOACTIVATE : SW_SHOW);
    if (whole && *whole ? whole[0] == '1' : s_was_full)
        fullscreen_toggle();
    if (!env_is_1("SBK_NOACTIVATE"))
        SetForegroundWindow(s_win);
    return 1;
}

void host_window_close(void)
{
    if (s_win) {
        DestroyWindow(s_win);
        s_win = NULL;
    }
}

void *host_window_handle(void) { return s_win; }

void host_window_pixels(int *w, int *h)
{
    RECT r;
    *w = *h = 0;
    if (s_win && GetClientRect(s_win, &r)) {
        *w = r.right;
        *h = r.bottom;
    }
}

int host_touch(float *scale, float safe[4]) { (void)scale; (void)safe; return 0; }

int host_window_seen(void) { return s_win && IsWindowVisible(s_win) && !IsIconic(s_win); }

/* a frame of ARGB pixels onto the window, as large as its shape lets it be */
void host_present(const uint32_t *argb, int w, int h)
{
    BITMAPINFO bi;
    RECT r;
    HDC dc;
    int dw, dh;
    if (!s_win || !argb || w <= 0 || h <= 0)
        return;
    memset(&bi, 0, sizeof bi);
    bi.bmiHeader.biSize = sizeof bi.bmiHeader;
    bi.bmiHeader.biWidth = w;
    bi.bmiHeader.biHeight = -h;        /* top row first */
    bi.bmiHeader.biPlanes = 1;
    bi.bmiHeader.biBitCount = 32;
    bi.bmiHeader.biCompression = BI_RGB;
    GetClientRect(s_win, &r);
    dw = r.right;
    dh = r.right * h / w;
    if (dh > r.bottom) {
        dh = r.bottom;
        dw = r.bottom * w / h;
    }
    dc = GetDC(s_win);
    SetStretchBltMode(dc, COLORONCOLOR);
    StretchDIBits(dc, (r.right - dw) / 2, (r.bottom - dh) / 2, dw, dh, 0, 0, w, h, argb, &bi, DIB_RGB_COLORS, SRCCOPY);
    ReleaseDC(s_win, dc);
}

int host_poll_event(host_event *ev, uint32_t wait_ms)
{
    MSG m;
    while (s_qh == s_qt) {
        if (PeekMessageA(&m, NULL, 0, 0, PM_REMOVE)) {
            DispatchMessageA(&m);
            continue;
        }
        if (wait_ms == 0 ||
            MsgWaitForMultipleObjects(0, NULL, FALSE, wait_ms == 0xFFFFFFFFu ? INFINITE : wait_ms, QS_ALLINPUT) == WAIT_TIMEOUT)
            return 0;
        wait_ms = 0;
    }
    *ev = s_q[s_qh];
    s_qh = (s_qh + 1) % QMAX;
    return 1;
}

void host_message_box(const char *text, const char *caption)
{
    MessageBoxA(s_win, text ? text : "", caption ? caption : APP_NAME, MB_OK | MB_ICONERROR);
}

/* ---- sound out: WASAPI ------------------------------------------------------------ */
/* KSDATAFORMAT_SUBTYPE_IEEE_FLOAT (ksmedia.h), spelled here */
static const GUID k_subtype_float = { 0x00000003, 0x0000, 0x0010, { 0x80, 0x00, 0x00, 0xAA, 0x00, 0x38, 0x9B, 0x71 } };
static IAudioClient        *s_ac;
static IAudioRenderClient  *s_rc;
static HANDLE               s_aev, s_athread;
static volatile LONG        s_astop;
static host_audio_fn        s_afn;
static void                *s_auser;
static UINT32               s_abuf;
static int                  s_ach;

static DWORD WINAPI audio_main(LPVOID p)
{
    float tmp[2 * 4096];
    (void)p;
    CoInitializeEx(NULL, COINIT_MULTITHREADED);
    while (!s_astop) {
        UINT32 pad = 0, n, k;
        BYTE *buf;
        WaitForSingleObject(s_aev, 100);
        if (FAILED(IAudioClient_GetCurrentPadding(s_ac, &pad)))
            continue;
        n = s_abuf - pad;
        while (n > 0) {
            UINT32 m = n > 4096 ? 4096 : n;
            if (FAILED(IAudioRenderClient_GetBuffer(s_rc, m, &buf)))
                break;
            s_afn(tmp, (int)m, s_auser);
            /* the mixer is stereo; the device may have more channels */
            for (k = 0; k < m; k++) {
                float *o = (float *)buf + (size_t)k * (size_t)s_ach;
                int c;
                o[0] = tmp[2 * k];
                if (s_ach > 1)
                    o[1] = tmp[2 * k + 1];
                for (c = 2; c < s_ach; c++)
                    o[c] = 0;
            }
            IAudioRenderClient_ReleaseBuffer(s_rc, m, 0);
            n -= m;
        }
    }
    return 0;
}

int host_audio_open(int rate, host_audio_fn fn, void *user)
{
    IMMDeviceEnumerator *en = NULL;
    IMMDevice *dev = NULL;
    WAVEFORMATEXTENSIBLE wf;
    WAVEFORMATEX *mix = NULL;
    if (s_ac)
        return 1;
    if (FAILED(CoCreateInstance(&CLSID_MMDeviceEnumerator, NULL, CLSCTX_ALL, &IID_IMMDeviceEnumerator, (void **)&en)))
        return 0;
    if (FAILED(IMMDeviceEnumerator_GetDefaultAudioEndpoint(en, eRender, eConsole, &dev))) {
        IMMDeviceEnumerator_Release(en);
        return 0;
    }
    IMMDeviceEnumerator_Release(en);
    if (FAILED(IMMDevice_Activate(dev, &IID_IAudioClient, CLSCTX_ALL, NULL, (void **)&s_ac))) {
        IMMDevice_Release(dev);
        return 0;
    }
    IMMDevice_Release(dev);
    IAudioClient_GetMixFormat(s_ac, &mix);
    /* float at the mixer's rate; the shared-mode engine converts */
    memset(&wf, 0, sizeof wf);
    wf.Format.wFormatTag = WAVE_FORMAT_EXTENSIBLE;
    wf.Format.nChannels = (WORD)(mix && mix->nChannels ? mix->nChannels : 2);
    wf.Format.nSamplesPerSec = (DWORD)rate;
    wf.Format.wBitsPerSample = 32;
    wf.Format.nBlockAlign = (WORD)(wf.Format.nChannels * 4);
    wf.Format.nAvgBytesPerSec = wf.Format.nSamplesPerSec * wf.Format.nBlockAlign;
    wf.Format.cbSize = 22;
    wf.Samples.wValidBitsPerSample = 32;
    wf.dwChannelMask = wf.Format.nChannels == 2 ? (SPEAKER_FRONT_LEFT | SPEAKER_FRONT_RIGHT)
                       : mix && mix->wFormatTag == WAVE_FORMAT_EXTENSIBLE ? ((WAVEFORMATEXTENSIBLE *)mix)->dwChannelMask : 0;
    wf.SubFormat = k_subtype_float;
    if (mix)
        CoTaskMemFree(mix);
    s_ach = wf.Format.nChannels;
    if (FAILED(IAudioClient_Initialize(s_ac, AUDCLNT_SHAREMODE_SHARED,
                                       AUDCLNT_STREAMFLAGS_EVENTCALLBACK | AUDCLNT_STREAMFLAGS_AUTOCONVERTPCM |
                                       AUDCLNT_STREAMFLAGS_SRC_DEFAULT_QUALITY,
                                       500000, 0, (WAVEFORMATEX *)&wf, NULL)) ||
        FAILED(IAudioClient_GetBufferSize(s_ac, &s_abuf)) ||
        FAILED(IAudioClient_GetService(s_ac, &IID_IAudioRenderClient, (void **)&s_rc))) {
        IAudioClient_Release(s_ac);
        s_ac = NULL;
        return 0;
    }
    s_aev = CreateEventA(NULL, FALSE, FALSE, NULL);
    IAudioClient_SetEventHandle(s_ac, s_aev);
    s_afn = fn;
    s_auser = user;
    s_astop = 0;
    IAudioClient_Start(s_ac);
    s_athread = CreateThread(NULL, 0, audio_main, NULL, 0, NULL);
    return 1;
}

void host_audio_close(void)
{
    if (!s_ac)
        return;
    InterlockedExchange(&s_astop, 1);
    SetEvent(s_aev);
    WaitForSingleObject(s_athread, INFINITE);
    CloseHandle(s_athread);
    IAudioClient_Stop(s_ac);
    IAudioRenderClient_Release(s_rc);
    IAudioClient_Release(s_ac);
    CloseHandle(s_aev);
    s_ac = NULL;
    s_rc = NULL;
}

/* ---- game controllers: SDL's gamepads (host/sdl/sdl_pads.c) ------------------------ */
int host_pad_there(int i) { return sdl_pads_there(i); }
int host_pad_read(int i, host_pad *o) { return sdl_pads_read(i, o); }
int host_pad_rumble(int i, int on) { return sdl_pads_rumble(i, on); }
int host_pad_name(int i, char *buf, int n) { return sdl_pads_name(i, buf, n); }

/* ---- the end ------------------------------------------------------------------------ */
void host_shutdown(void)
{
    host_audio_close();
    sdl_pads_quit();
    host_window_close();
}
