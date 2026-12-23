#!/usr/bin/env bash
# Manual debug-APK build without Gradle (plain Java, zero dependencies).
# Normal build is gradle assembleDebug - this is a fallback that only
# needs JDK 17 + Android SDK platform 35 + build-tools 35.
# Usage: JAVA_HOME=/path/to/jdk ANDROID_HOME=/path/to/sdk ./tools/manual-build.sh
set -euo pipefail

cd "$(dirname "$0")/.."
: "${JAVA_HOME:?Set JAVA_HOME to JDK 17}"
: "${ANDROID_HOME:?Set ANDROID_HOME to Android SDK}"
export PATH="$JAVA_HOME/bin:$PATH"

BT="$ANDROID_HOME/build-tools/35.0.0"
ANDROID_JAR="$ANDROID_HOME/platforms/android-35/android.jar"
WORK="build/manual"
rm -rf "$WORK"
mkdir -p "$WORK/gen" "$WORK/classes" "$WORK/dex"

echo "== Compile resources =="
"$BT/aapt2" compile --dir app/src/main/res -o "$WORK/compiled-res.zip"

echo "== Link APK + generate R.java =="
# AGP injects the package from the Gradle namespace; aapt2 needs it
# in the manifest, so inject it into a copy (source stays modern).
sed 's|<manifest |<manifest package="com.manjunathgr.msresto" |' \
  app/src/main/AndroidManifest.xml > "$WORK/AndroidManifest.xml"
"$BT/aapt2" link \
  -I "$ANDROID_JAR" \
  --manifest "$WORK/AndroidManifest.xml" \
  -A app/src/main/assets \
  --java "$WORK/gen" \
  --min-sdk-version 26 \
  --target-sdk-version 35 \
  --version-code 10 \
  --version-name 1.9 \
  -o "$WORK/unsigned.apk" \
  "$WORK/compiled-res.zip"

echo "== Compile Java =="
find app/src/main/java "$WORK/gen" -name '*.java' > "$WORK/sources.txt"
javac -J-Xmx512m -encoding UTF-8 -source 17 -target 17 -cp "$ANDROID_JAR" \
  -d "$WORK/classes" @"$WORK/sources.txt"

echo "== Dex =="
find "$WORK/classes" -name '*.class' > "$WORK/classes.txt"
"$BT/d8" --lib "$ANDROID_JAR" --min-api 26 --output "$WORK/dex" @"$WORK/classes.txt"

echo "== Package =="
cp "$WORK/unsigned.apk" "$WORK/unaligned.apk"
(cd "$WORK/dex" && zip -q ../unaligned.apk classes.dex)
"$BT/zipalign" -f 4 "$WORK/unaligned.apk" "$WORK/aligned.apk"

echo "== Sign with debug key =="
# Persistent debug key (gitignored, never commit/share it) so manual
# builds install as updates over each other. Created once if missing.
KEYSTORE="tools/debug.keystore"
if [ ! -f "$KEYSTORE" ]; then
  keytool -genkeypair -keystore "$KEYSTORE" -storepass android -keypass android \
    -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US" >/dev/null 2>&1
fi
"$BT/apksigner" sign --ks "$KEYSTORE" --ks-pass pass:android \
  --key-pass pass:android --out ms-resto.apk "$WORK/aligned.apk"

echo "== Verify =="
"$BT/apksigner" verify --verbose ms-resto.apk
ls -lh ms-resto.apk
echo "Built: $(pwd)/ms-resto.apk"
