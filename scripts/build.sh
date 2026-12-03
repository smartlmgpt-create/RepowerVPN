#!/usr/bin/env bash
# Build + sign Repower VPN 1.1.0 from the apktool project in ./app
# Set BT (build-tools path), KS, KS_PASS, and KS_ALIAS before running.
set -e
cd "$(dirname "$0")/.."

BT="${BT:-/opt/android/build-tools/34.0.0}"          # zipalign, apksigner, aapt
APKTOOL="${APKTOOL:-apktool.jar}"                    # java -jar
KS="${KS:-repower.keystore}"
KS_PASS="${KS_PASS:?Set KS_PASS to the signing keystore password}"
KS_ALIAS="${KS_ALIAS:-repower}"

echo "build-tools: $BT"

for abi in arm64-v8a armeabi-v7a x86 x86_64; do
  if [ ! -s "app/lib/$abi/libgojni.so" ]; then
    echo "Missing app/lib/$abi/libgojni.so; download the native-libraries ZIP from the GitHub release." >&2
    exit 1
  fi
done

# 1) apktool build
rm -f Repower-unsigned.apk Repower-aligned.apk
java -jar "$APKTOOL" b -f --use-aapt2 app -o Repower-unsigned.apk 2>&1 | tail -2

# 2) inject prebuilt dex (Bridge bindings + CrashGuard + WarpHttp) — exact names from prebuilt/
# NOTE: $PWD must be captured BEFORE cd /tmp/stage — zip's target must be the real APK path.
mkdir -p /tmp/stage
rm -f /tmp/stage/classes*.dex /tmp/stage/Repower-unsigned.apk
cp prebuilt/build_classes2.dex /tmp/stage/classes2.dex
cp prebuilt/build_classes3.dex /tmp/stage/classes3.dex
cp prebuilt/build_classes4.dex /tmp/stage/classes4.dex
STAGE_APK="$PWD/Repower-unsigned.apk"
(cd /tmp/stage && zip -q "$STAGE_APK" classes2.dex classes3.dex classes4.dex)
if ! unzip -l Repower-unsigned.apk classes4.dex | grep -q classes4.dex; then
  echo "FATAL: dex injection failed"; exit 1
fi
echo "dex files packed: $(unzip -l Repower-unsigned.apk 'classes*.dex' | grep -c classes)"

# 2b) native Xray core (gomobile) — 4 ABIs; packed by apktool if app/lib decoded,
#     otherwise inject manually
if ! unzip -l Repower-unsigned.apk 'lib/*/libgojni.so' | grep -q libgojni; then
  (cd app && zip -q -r "$(pwd)/../Repower-unsigned.apk" lib)
fi
echo "libgojni ABIs packed: $(unzip -l Repower-unsigned.apk 'lib/*/libgojni.so' | grep -c libgojni)"

# 2c) resources.arsc must be STORED (uncompressed) + aligned — required on Android 11+
mkdir -p /tmp/arscfix
unzip -o -j Repower-unsigned.apk resources.arsc -d /tmp/arscfix >/dev/null
zip -0 -X -j Repower-unsigned.apk /tmp/arscfix/resources.arsc

# 3) align + sign (v1+v2+v3 for maximum installer compatibility)
"$BT/zipalign" -f -p 4 Repower-unsigned.apk Repower-aligned.apk
"$BT/apksigner" sign --v1-signing-enabled true --v2-signing-enabled true --v3-signing-enabled true \
  --ks "$KS" --ks-pass env:KS_PASS --ks-key-alias "$KS_ALIAS" \
  --out RepowerVpn-1.1.0.apk Repower-aligned.apk

# 4) verify
"$BT/apksigner" verify RepowerVpn-1.1.0.apk && echo "APK verifies OK"
"$BT/zipalign" -c -p 4 RepowerVpn-1.1.0.apk && echo "ALIGN OK"
"$BT/aapt" dump badging RepowerVpn-1.1.0.apk 2>/dev/null | grep -E "^package|launchable|native-code"
ls -la RepowerVpn-1.1.0.apk
