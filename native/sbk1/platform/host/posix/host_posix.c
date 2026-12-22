/* host_posix.c: time, threads and files for POSIX systems (macOS, Linux, iOS, Android). */
#define _GNU_SOURCE
#include <errno.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/stat.h>
#ifdef __ANDROID__
#include <sys/resource.h>
#endif
#include <time.h>

#include "host.h"

/* ---- time --------------------------------------------------------------- */
uint64_t host_ticks_ns(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (uint64_t)ts.tv_sec * 1000000000u + (uint64_t)ts.tv_nsec;
}

void host_sleep_ms(uint32_t ms)
{
    struct timespec ts;
    ts.tv_sec = ms / 1000;
    ts.tv_nsec = (long)(ms % 1000) * 1000000L;
    while (nanosleep(&ts, &ts) != 0 && errno == EINTR)
        ;
}

/* ---- threads -------------------------------------------------------------- */
/* a wait's time does not follow a clock that is set meanwhile (macOS has no choice there) */
#ifdef __APPLE__
#define WAIT_CLOCK CLOCK_REALTIME
#else
#define WAIT_CLOCK CLOCK_MONOTONIC
#endif
struct host_mutex { pthread_mutex_t m; };
struct host_cond  { pthread_cond_t c; };
struct host_thread { pthread_t t; };

host_mutex *host_mutex_new(void)
{
    host_mutex *m = (host_mutex *)calloc(1, sizeof *m);
    pthread_mutexattr_t a;
    pthread_mutexattr_init(&a);
    pthread_mutexattr_settype(&a, PTHREAD_MUTEX_RECURSIVE);
    pthread_mutex_init(&m->m, &a);
    pthread_mutexattr_destroy(&a);
    return m;
}
void host_mutex_lock(host_mutex *m)   { pthread_mutex_lock(&m->m); }
void host_mutex_unlock(host_mutex *m) { pthread_mutex_unlock(&m->m); }
host_cond *host_cond_new(void)
{
    host_cond *c = (host_cond *)calloc(1, sizeof *c);
#ifdef __APPLE__
    pthread_cond_init(&c->c, NULL);
#else
    pthread_condattr_t a;
    pthread_condattr_init(&a);
    pthread_condattr_setclock(&a, WAIT_CLOCK);
    pthread_cond_init(&c->c, &a);
    pthread_condattr_destroy(&a);
#endif
    return c;
}

int host_cond_wait(host_cond *c, host_mutex *m, uint32_t timeout_ms)
{
    struct timespec ts;
    if (timeout_ms == 0xFFFFFFFFu) {
        pthread_cond_wait(&c->c, &m->m);
        return 0;
    }
    clock_gettime(WAIT_CLOCK, &ts);
    ts.tv_sec += timeout_ms / 1000;
    ts.tv_nsec += (long)(timeout_ms % 1000) * 1000000L;
    if (ts.tv_nsec >= 1000000000L) {
        ts.tv_sec++;
        ts.tv_nsec -= 1000000000L;
    }
    return pthread_cond_timedwait(&c->c, &m->m, &ts) == ETIMEDOUT;
}

void host_cond_broadcast(host_cond *c) { pthread_cond_broadcast(&c->c); }

host_thread *host_thread_start(void *(*fn)(void *), void *arg)
{
    host_thread *t = (host_thread *)calloc(1, sizeof *t);
    if (pthread_create(&t->t, NULL, fn, arg) != 0) {
        free(t);
        return NULL;
    }
    pthread_detach(t->t);
    return t;
}

void host_thread_interactive(void)
{
#ifdef __APPLE__
    pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0);
#elif defined(__ANDROID__)
    setpriority(PRIO_PROCESS, 0, -8);   /* (this thread alone; what Android gives a display's threads) */
#endif
}

/* ---- files ------------------------------------------------------------------- */
int host_mkdir(const char *path) { return mkdir(path, 0755) == 0 || errno == EEXIST; }
int host_rename(const char *from, const char *to) { return rename(from, to) == 0; }
