#!/bin/bash
# Builds GSDK.xcframework from the original vendor GSDK (vendor/GSDK.framework).
#
#   ios-arm64                   -> original arm64 device code, unchanged
#   ios-arm64_x86_64-simulator  -> Stub/GSDKStub.m (no-op stub, logs a warning)
#
# The original GSDK.framework is only read, never modified.
# Usage: scripts/build_xcframework.sh   (run from anywhere)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC_FW="$ROOT/vendor/GSDK.framework"
OUT="$ROOT/GSDK.xcframework"
WORK="$ROOT/build/xcframework"
MIN_IOS="12.0"

rm -rf "$WORK" "$OUT"
mkdir -p "$WORK/device/GSDK.framework" "$WORK/simulator/GSDK.framework" "$WORK/obj"

# 1. Device: original arm64 code, untouched
lipo -thin arm64 "$SRC_FW/GSDK" -output "$WORK/device/GSDK.framework/GSDK"
cp -R "$SRC_FW/Headers" "$SRC_FW/Info.plist" "$WORK/device/GSDK.framework/"

# 2. Simulator: stub for arm64 + x86_64
SDK="$(xcrun --sdk iphonesimulator --show-sdk-path)"
for ARCH in arm64 x86_64; do
  xcrun clang -c -fobjc-arc -fmodules -Os \
    -target "$ARCH-apple-ios$MIN_IOS-simulator" -isysroot "$SDK" \
    -I "$SRC_FW/Headers" \
    "$ROOT/Stub/GSDKStub.m" -o "$WORK/obj/GSDKStub_$ARCH.o"
  xcrun libtool -static -o "$WORK/obj/GSDK_$ARCH.a" "$WORK/obj/GSDKStub_$ARCH.o"
done
lipo -create "$WORK/obj/GSDK_arm64.a" "$WORK/obj/GSDK_x86_64.a" \
  -output "$WORK/simulator/GSDK.framework/GSDK"
cp -R "$SRC_FW/Headers" "$SRC_FW/Info.plist" "$WORK/simulator/GSDK.framework/"

# 3. Package
xcodebuild -create-xcframework \
  -framework "$WORK/device/GSDK.framework" \
  -framework "$WORK/simulator/GSDK.framework" \
  -output "$OUT"

# 4. Verify: device code in the xcframework == original arm64 code
lipo -thin arm64 "$SRC_FW/GSDK" -output "$WORK/original_arm64"
ORIG_SHA="$(shasum -a 256 "$WORK/original_arm64" | cut -d' ' -f1)"
NEW_SHA="$(shasum -a 256 "$OUT/ios-arm64/GSDK.framework/GSDK" | cut -d' ' -f1)"
if [ "$ORIG_SHA" != "$NEW_SHA" ]; then
  echo "ERROR: device slice differs from the original arm64 code" >&2
  exit 1
fi
echo "OK: device slice identical to original arm64 ($NEW_SHA)"

rm -rf "$ROOT/build"
echo "Built $OUT"
