#!/bin/sh
# ioscc.sh: clang aimed at the iPhone and iPad (arm64, iOS 15 and later). link.sh uses it for
# HOST=ios. IOS_SIM=1: at the Simulator of a Mac with Apple's own processor.
if [ -n "$IOS_SIM" ]; then
    exec xcrun -sdk iphonesimulator clang -target arm64-apple-ios15.0-simulator "$@"
fi
exec xcrun -sdk iphoneos clang -target arm64-apple-ios15.0 "$@"
