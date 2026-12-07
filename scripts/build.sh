#!/usr/bin/env bash
# Build + sign Repower VPN 1.3.0 from the apktool project in ./app
# Set BT (build-tools path), KS, KS_PASS, and KS_ALIAS before running.
set -e
cd "$(dirname "$0")/.."

BT="${BT:-/opt/android/build-tools/34.0.0}"          # zipalign, apksigner, aapt
APKTOOL="${APKTOOL:-apktool.jar}"                    # java -jar
KS="${KS:-repower.keystore}"
KS_PASS="${KS_PASS:?Set KS_PASS to the signing keystore password}"
KS_ALIAS="${KS_ALIAS:-repower}"
SDK_ROOT="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-"$(cd "$BT/../.." && pwd)"}}"
ANDROID_JAR="${ANDROID_JAR:-$SDK_ROOT/platforms/android-34/android.jar}"
D8="${D8:-$BT/d8}"

echo "build-tools: $BT"
if [ ! -s "$ANDROID_JAR" ]; then
  echo "Missing Android platform jar: $ANDROID_JAR" >&2
  exit 1
fi
if [ ! -x "$D8" ]; then
  echo "Missing D8 tool: $D8" >&2
  exit 1
fi

for abi in arm64-v8a armeabi-v7a x86 x86_64; do
  if [ ! -s "app/lib/$abi/libgojni.so" ]; then
    echo "Missing app/lib/$abi/libgojni.so; download the native-libraries ZIP from the GitHub release." >&2
    exit 1
  fi
done

# 1) apktool build
rm -f Repower-unsigned.apk Repower-aligned.apk
java -jar "$APKTOOL" b -f --use-aapt2 app -o Repower-unsigned.apk 2>&1 | tail -2

UPDATER_TEMP="$(mktemp -d)"
trap 'rm -rf "$UPDATER_TEMP"' EXIT
mkdir -p "$UPDATER_TEMP/classes" "$UPDATER_TEMP/dex" "$UPDATER_TEMP/stage"
javac -source 8 -target 8 -classpath "$ANDROID_JAR" -d "$UPDATER_TEMP/classes" \
  java_src/DeltaPatch.java java_src/NetworkPolicy.java java_src/DeltaUpdateManager.java java_src/ContentPackManager.java \
  java_src/OAuthPkce.java java_src/MozillaOAuthConfig.java java_src/MozillaTokenStore.java \
  java_src/MozillaAuthManager.java java_src/UpdateInstallReceiver.java
mapfile -t UPDATER_CLASS_FILES < <(find "$UPDATER_TEMP/classes" -type f -name '*.class' -print)
"$D8" --min-api 24 --lib "$ANDROID_JAR" --output "$UPDATER_TEMP/dex" "${UPDATER_CLASS_FILES[@]}"
cp "$UPDATER_TEMP/dex/classes.dex" "$UPDATER_TEMP/stage/classes5.dex"

# 2) inject prebuilt bridge DEX files and the compiled updater.
cp prebuilt/build_classes2.dex "$UPDATER_TEMP/stage/classes2.dex"
cp prebuilt/build_classes3.dex "$UPDATER_TEMP/stage/classes3.dex"
cp prebuilt/build_classes4.dex "$UPDATER_TEMP/stage/classes4.dex"
STAGE_APK="$PWD/Repower-unsigned.apk"
(cd "$UPDATER_TEMP/stage" && zip -q "$STAGE_APK" classes2.dex classes3.dex classes4.dex classes5.dex)
if ! unzip -l Repower-unsigned.apk classes5.dex | grep -q classes5.dex; then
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
  --out RepowerVpn-1.3.0-v11.apk Repower-aligned.apk

# 4) verify
"$BT/apksigner" verify RepowerVpn-1.3.0-v11.apk && echo "APK verifies OK"
"$BT/zipalign" -c -p 4 RepowerVpn-1.3.0-v11.apk && echo "ALIGN OK"
"$BT/aapt" dump badging RepowerVpn-1.3.0-v11.apk 2>/dev/null | grep -E "^package|launchable|native-code"
ls -la RepowerVpn-1.3.0-v11.apk
