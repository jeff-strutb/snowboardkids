/* near_android.h: Bluetooth play's start, once, on the activity's thread (near_android.c). */
#ifndef NEAR_ANDROID_H
#define NEAR_ANDROID_H
#include <jni.h>
void near_android_start(JNIEnv *env, jobject activity);
#endif
