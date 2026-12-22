/* host_win32.c: time, threads and files on Windows: what host_posix.c is on macOS and
 * Linux. */
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <stdlib.h>

#include "host.h"

/* ---- time --------------------------------------------------------------- */
uint64_t host_ticks_ns(void)
{
    static LARGE_INTEGER f;
    LARGE_INTEGER c;
    if (!f.QuadPart)
        QueryPerformanceFrequency(&f);
    QueryPerformanceCounter(&c);
    return (uint64_t)(c.QuadPart / f.QuadPart) * 1000000000u +
           (uint64_t)(c.QuadPart % f.QuadPart) * 1000000000u / (uint64_t)f.QuadPart;
}

/* Sleep keeps to the system's timer, 15.6 ms a tick unless some process
 * asks for finer: a game waiting out the next retrace a millisecond at a
 * time would wake up to 14 ms late.  A high-resolution waitable timer
 * (Windows 10 1803 on) keeps to the request; each thread has its own. */
#ifndef CREATE_WAITABLE_TIMER_HIGH_RESOLUTION
#define CREATE_WAITABLE_TIMER_HIGH_RESOLUTION 0x00000002
#endif
void host_sleep_ms(uint32_t ms)
{
    static __thread HANDLE t;
    static __thread int tried;
    LARGE_INTEGER due;
    if (!tried) {
        tried = 1;
        t = CreateWaitableTimerExW(NULL, NULL, CREATE_WAITABLE_TIMER_HIGH_RESOLUTION, TIMER_ALL_ACCESS);
    }
    due.QuadPart = -(LONGLONG)ms * 10000;            /* relative, in 100 ns */
    if (t && ms && SetWaitableTimer(t, &due, 0, NULL, NULL, FALSE)) {
        WaitForSingleObject(t, INFINITE);
        return;
    }
    Sleep(ms);
}

/* ---- threads -------------------------------------------------------------- */
struct host_mutex { CRITICAL_SECTION cs; };          /* recursive by nature */
struct host_cond  { CONDITION_VARIABLE cv; };
struct host_thread { HANDLE h; };

host_mutex *host_mutex_new(void)
{
    host_mutex *m = (host_mutex *)calloc(1, sizeof *m);
    InitializeCriticalSection(&m->cs);
    return m;
}
void host_mutex_lock(host_mutex *m)   { EnterCriticalSection(&m->cs); }
void host_mutex_unlock(host_mutex *m) { LeaveCriticalSection(&m->cs); }
host_cond *host_cond_new(void)
{
    host_cond *c = (host_cond *)calloc(1, sizeof *c);
    InitializeConditionVariable(&c->cv);
    return c;
}

int host_cond_wait(host_cond *c, host_mutex *m, uint32_t timeout_ms)
{
    DWORD t = timeout_ms == 0xFFFFFFFFu ? INFINITE : timeout_ms;
    if (SleepConditionVariableCS(&c->cv, &m->cs, t))
        return 0;
    return GetLastError() == ERROR_TIMEOUT;
}

void host_cond_broadcast(host_cond *c) { WakeAllConditionVariable(&c->cv); }

typedef struct thread_start { void *(*fn)(void *); void *arg; } thread_start;

static DWORD WINAPI thread_main(LPVOID p)
{
    thread_start s = *(thread_start *)p;
    ULONG spare = 65536;
    SetThreadStackGuarantee(&spare);  /* room for a report when the stack is used up */
    free(p);
    s.fn(s.arg);
    return 0;
}

host_thread *host_thread_start(void *(*fn)(void *), void *arg)
{
    host_thread *t = (host_thread *)calloc(1, sizeof *t);
    thread_start *s = (thread_start *)malloc(sizeof *s);
    s->fn = fn;
    s->arg = arg;
    t->h = CreateThread(NULL, 0, thread_main, s, 0, NULL);
    if (!t->h) {
        free(s);
        free(t);
        return NULL;
    }
    CloseHandle(t->h);                /* detached, as on POSIX */
    return t;
}

void host_thread_interactive(void) { SetThreadPriority(GetCurrentThread(), THREAD_PRIORITY_ABOVE_NORMAL); }

/* ---- files ------------------------------------------------------------------- */
int host_mkdir(const char *path)
{
    return CreateDirectoryA(path, NULL) || GetLastError() == ERROR_ALREADY_EXISTS;
}

int host_rename(const char *from, const char *to)
{
    return MoveFileExA(from, to, MOVEFILE_REPLACE_EXISTING | MOVEFILE_WRITE_THROUGH) != 0;
}
