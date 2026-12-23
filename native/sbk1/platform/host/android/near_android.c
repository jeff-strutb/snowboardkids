/* near_android.c: near.h's part of Android, as far as it is C: calls to Near.java, which has the
 * system's Bluetooth, and Direct.java, which has its Wi-Fi Direct, and their calls to near.c. The
 * classes are in the app's own package. The datagrams over Wi-Fi are here: one socket, which
 * stays from the first time on.
 *
 * What the host's Wi-Fi says of itself: the port (2 bytes, the low one first), the group's name
 * and its password, each with a 0 behind. */
#include <arpa/inet.h>
#include <jni.h>
#include <netinet/in.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>
#include "host.h"
#include "near.h"
#include "near_android.h"

static JavaVM *s_vm;
static jobject s_near;
static jmethodID s_state, s_open, s_close;
static jobject s_direct;
static jmethodID s_host, s_join, s_end;
static int s_sock = -1, s_port;         /* its own port */
static atomic_int s_host_port;          /* a guest's: the host's port */
static atomic_ullong s_to;              /* and all of his address, 0 until the group is joined */

static jint JNICALL java_linked(JNIEnv *env, jclass c) { (void)env; (void)c; return near_linked(); }
static void JNICALL java_unlinked(JNIEnv *env, jclass c, jint link) { (void)env; (void)c; near_unlinked(link); }

static jboolean JNICALL java_came(JNIEnv *env, jclass c, jint link, jbyteArray bytes, jint size)
{
    jbyte b[4096];
    (void)c;
    if (size < 0 || size > (jint)sizeof b)
        return JNI_FALSE;
    (*env)->GetByteArrayRegion(env, bytes, 0, size, b);
    return near_came(link, b, size) ? JNI_TRUE : JNI_FALSE;
}

static jint JNICALL java_next(JNIEnv *env, jclass c, jint link, jbyteArray bytes)
{
    jbyte b[NEAR_FRAME];
    int n = near_next(link, b, 1000);
    (void)c;
    if (n > 0)
        (*env)->SetByteArrayRegion(env, bytes, 0, n, b);
    return n;
}

/* ---- the datagrams ------------------------------------------------------------------------ */
static void *wifi_main(void *v)
{
    uint8_t b[4 + NEAR_PACKET];
    (void)v;
    host_thread_interactive();
    for (;;) {
        struct sockaddr_in a;
        socklen_t size = sizeof a;
        int n = (int)recvfrom(s_sock, b, sizeof b, 0, (struct sockaddr *)&a, &size);
        if (n > 0)
            near_wifi_came((uint64_t)ntohl(a.sin_addr.s_addr) << 16 | ntohs(a.sin_port), b, n);
        else if (n < 0)
            host_sleep_ms(20);
    }
    return NULL;
}

static void wifi_socket(void)
{
    struct sockaddr_in a;
    socklen_t size = sizeof a;
    int s, tos = 0xB8;                  /* (as a call's voice) */
    static pthread_mutex_t once = PTHREAD_MUTEX_INITIALIZER;
    pthread_mutex_lock(&once);
    if (s_sock < 0 && (s = socket(AF_INET, SOCK_DGRAM | SOCK_CLOEXEC, 0)) >= 0) {
        memset(&a, 0, sizeof a);
        a.sin_family = AF_INET;
        setsockopt(s, IPPROTO_IP, IP_TOS, &tos, sizeof tos);
        if (bind(s, (struct sockaddr *)&a, sizeof a) == 0 && getsockname(s, (struct sockaddr *)&a, &size) == 0) {
            s_port = ntohs(a.sin_port);
            s_sock = s;
            host_thread_start(wifi_main, NULL);
        } else {
            close(s);
        }
    }
    pthread_mutex_unlock(&once);
}

void near_sys_wifi_send(uint64_t to, const void *bytes, int size)
{
    struct sockaddr_in a;
    if (!to)
        to = atomic_load(&s_to);
    if (!to || s_sock < 0)
        return;
    memset(&a, 0, sizeof a);
    a.sin_family = AF_INET;
    a.sin_addr.s_addr = htonl((uint32_t)(to >> 16));
    a.sin_port = htons((uint16_t)to);
    (void)!sendto(s_sock, bytes, (size_t)size, MSG_DONTWAIT, (struct sockaddr *)&a, sizeof a);
}

/* the host's group is there */
static void JNICALL java_ready(JNIEnv *env, jclass c, jstring name, jstring password)
{
    uint8_t b[NEAR_INVITE];
    const char *n = name ? (*env)->GetStringUTFChars(env, name, NULL) : NULL;
    const char *p = password ? (*env)->GetStringUTFChars(env, password, NULL) : NULL;
    (void)c;
    wifi_socket();
    if (n && p && s_sock >= 0 && strlen(n) + strlen(p) + 4 <= sizeof b) {
        int at = 2;
        b[0] = (uint8_t)s_port;
        b[1] = (uint8_t)(s_port >> 8);
        memcpy(b + at, n, strlen(n) + 1);
        at += (int)strlen(n) + 1;
        memcpy(b + at, p, strlen(p) + 1);
        at += (int)strlen(p) + 1;
        fprintf(stderr, "near: Wi-Fi Direct is ready\n");
        near_wifi_ready(b, at);
    }
    if (n)
        (*env)->ReleaseStringUTFChars(env, name, n);
    if (p)
        (*env)->ReleaseStringUTFChars(env, password, p);
}

/* a guest is in the host's group */
static void JNICALL java_joined(JNIEnv *env, jclass c, jbyteArray host)
{
    uint8_t b[4];
    int port = atomic_load(&s_host_port);
    (void)c;
    if (!port || (*env)->GetArrayLength(env, host) != 4)
        return;
    (*env)->GetByteArrayRegion(env, host, 0, 4, (jbyte *)b);
    wifi_socket();
    fprintf(stderr, "near: in the host's Wi-Fi Direct\n");
    atomic_store(&s_to, (uint64_t)((uint32_t)b[0] << 24 | b[1] << 16 | b[2] << 8 | b[3]) << 16 | (unsigned)port);
}

/* ---- Java ------------------------------------------------------------------------------------ */
static int failed(JNIEnv *env)
{
    if (!(*env)->ExceptionCheck(env))
        return 0;
    (*env)->ExceptionDescribe(env);
    (*env)->ExceptionClear(env);
    return 1;
}

/* (an activity made by the system has the system's classes about it: the app's own are asked of
 * the app's loader) */
static jclass own_class(JNIEnv *env, jobject activity, const char *name)
{
    jclass a = (*env)->GetObjectClass(env, activity), l;
    jobject loader = (*env)->CallObjectMethod(env, activity, (*env)->GetMethodID(env, a, "getClassLoader", "()Ljava/lang/ClassLoader;"));
    jstring s = (jstring)(*env)->CallObjectMethod(env, activity, (*env)->GetMethodID(env, a, "getPackageName", "()Ljava/lang/String;"));
    jclass c;
    s = (jstring)(*env)->CallObjectMethod(env, s, (*env)->GetMethodID(env, (*env)->GetObjectClass(env, s), "concat",
                                                                      "(Ljava/lang/String;)Ljava/lang/String;"), (*env)->NewStringUTF(env, name));
    l = (*env)->GetObjectClass(env, loader);
    c = (jclass)(*env)->CallObjectMethod(env, loader, (*env)->GetMethodID(env, l, "loadClass", "(Ljava/lang/String;)Ljava/lang/Class;"), s);
    return failed(env) ? NULL : c;
}

void near_android_start(JNIEnv *env, jobject activity)
{
    static const JNINativeMethod natives[] = {
        { "linked", "()I", (void *)java_linked },
        { "unlinked", "(I)V", (void *)java_unlinked },
        { "came", "(I[BI)Z", (void *)java_came },
        { "next", "(I[B)I", (void *)java_next },
    };
    static const JNINativeMethod wifi[] = {
        { "ready", "(Ljava/lang/String;Ljava/lang/String;)V", (void *)java_ready },
        { "joined", "([B)V", (void *)java_joined },
    };
    jclass c;
    jobject o;
    jmethodID m;
    if (s_near || (*env)->PushLocalFrame(env, 32) != 0)
        return;
    if ((*env)->GetJavaVM(env, &s_vm) != 0)
        goto end;
    c = own_class(env, activity, ".Direct");
    if (c && (*env)->RegisterNatives(env, c, wifi, sizeof wifi / sizeof wifi[0]) == 0) {
        m = (*env)->GetMethodID(env, c, "<init>", "(Landroid/app/Activity;)V");
        s_host = (*env)->GetMethodID(env, c, "host", "()V");
        s_join = (*env)->GetMethodID(env, c, "join", "(Ljava/lang/String;Ljava/lang/String;)V");
        s_end = (*env)->GetMethodID(env, c, "end", "()V");
        o = failed(env) ? NULL : (*env)->NewObject(env, c, m, activity);
        if (!failed(env) && o && (*env)->CallBooleanMethod(env, o, (*env)->GetMethodID(env, c, "there", "()Z")) && !failed(env))
            s_direct = (*env)->NewGlobalRef(env, o);
    }
    failed(env);
    c = own_class(env, activity, ".Near");
    if (!c || (*env)->RegisterNatives(env, c, natives, sizeof natives / sizeof natives[0]) != 0)
        goto end;
    m = (*env)->GetMethodID(env, c, "<init>", "(Landroid/app/Activity;Z)V");
    s_state = (*env)->GetMethodID(env, c, "state", "()I");
    s_open = (*env)->GetMethodID(env, c, "open", "(Z)V");
    s_close = (*env)->GetMethodID(env, c, "close", "()V");
    if (failed(env))
        goto end;
    o = (*env)->NewObject(env, c, m, activity, (jboolean)(s_direct != NULL));
    if (!failed(env) && o)
        s_near = (*env)->NewGlobalRef(env, o);
end:
    failed(env);
    (*env)->PopLocalFrame(env, NULL);
}

/* one of their methods, from any thread: one that Java does not know is its guest for the call.
 * Two texts, or NULL, or a yes or no */
static int call(jobject o, jmethodID m, int gives, int with, const char *text, const char *text2)
{
    JNIEnv *env = NULL;
    int r = 0, guest = 0;
    if (!o)
        return 0;
    if ((*s_vm)->GetEnv(s_vm, (void **)&env, JNI_VERSION_1_6) != JNI_OK) {
        if ((*s_vm)->AttachCurrentThread(s_vm, &env, NULL) != JNI_OK)
            return 0;
        guest = 1;
    }
    if (gives) {
        r = (*env)->CallIntMethod(env, o, m);
    } else if (text) {
        jstring a = (*env)->NewStringUTF(env, text), b = (*env)->NewStringUTF(env, text2);
        (*env)->CallVoidMethod(env, o, m, a, b);
        (*env)->DeleteLocalRef(env, a);
        (*env)->DeleteLocalRef(env, b);
    } else {
        (*env)->CallVoidMethod(env, o, m, (jboolean)with);
    }
    if (failed(env))
        r = 0;
    if (guest)
        (*s_vm)->DetachCurrentThread(s_vm);
    return r;
}

int  near_sys_state(void) { return call(s_near, s_state, 1, 0, NULL, NULL); }
void near_sys_open(int hosts) { call(s_near, s_open, 0, hosts != 0, NULL, NULL); }
void near_sys_close(void) { call(s_near, s_close, 0, 0, NULL, NULL); }
void near_sys_only(void) { call(s_near, s_close, 0, 0, NULL, NULL); }
void near_sys_write(int link) { (void)link; }       /* (the link's thread waits in near_next) */

int  near_sys_wifi(void) { return s_direct ? NEAR_WIFI_ANDROID : NEAR_WIFI_NONE; }
void near_sys_wifi_host(void) { call(s_direct, s_host, 0, 0, NULL, NULL); }

void near_sys_wifi_end(void)
{
    atomic_store(&s_to, 0);
    atomic_store(&s_host_port, 0);
    call(s_direct, s_end, 0, 0, NULL, NULL);
}

void near_sys_wifi_join(const void *invite, int size)
{
    const char *b = invite, *password;
    if (size < 5 || b[size - 1])
        return;
    password = memchr(b + 2, 0, (size_t)size - 2);
    if (!password || ++password >= b + size)
        return;
    atomic_store(&s_host_port, (uint8_t)b[0] | (uint8_t)b[1] << 8);
    call(s_direct, s_join, 0, 0, b + 2, password);
}
