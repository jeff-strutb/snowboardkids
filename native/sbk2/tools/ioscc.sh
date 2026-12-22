#!/bin/sh
# ioscc.sh: Xcode's clang aimed at iPhones and iPads, or at their simulator on this Mac.
# link.sh uses it for HOST=ios.
#   env: IOS_SDK  iphoneos (default) | iphonesimulator
# iOS 16 is the oldest system the game runs on: from there on a program can ask for the way
# its window lies, and every device that has it draws what the renderer asks for.
SDK=${IOS_SDK:-iphoneos}
case "$SDK" in
  iphoneos) T=arm64-apple-ios16.0;;
  iphonesimulator) T=arm64-apple-ios16.0-simulator;;
  *) echo "ioscc.sh: IOS_SDK is iphoneos or iphonesimulator" >&2; exit 2;;
esac
SR=$(xcrun --sdk "$SDK" --show-sdk-path 2>/dev/null)
[ -d "$SR" ] || { echo "ioscc.sh: no $SDK SDK (it comes with Xcode)" >&2; exit 1; }
exec xcrun --sdk "$SDK" clang -target $T -isysroot "$SR" "$@"
