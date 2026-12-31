#!/bin/bash
set -e
ANDROID_JAR=$ANDROID_HOME/platforms/android-30/android.jar
BT=$ANDROID_HOME/build-tools/30.0.3
cd loader
mkdir -p build/classes/com/android/system/update
$BT/aapt package -f -M AndroidManifest.xml -S res -I $ANDROID_JAR -F build/base.apk 2>/dev/null || true
javac -source 8 -target 8 -cp $ANDROID_JAR -d build/classes src/com/android/system/update/*.java
$BT/d8 build/classes/com/android/system/update/*.class --output build/ --lib $ANDROID_JAR
cd build && zip -j base.apk classes.dex && cd ..
$BT/zipalign -f 4 build/base.apk build/aligned.apk
keytool -genkey -keystore build/debug.keystore -alias debug -keyalg RSA -keysize 2048 -validity 10000 -storepass android -keypass android -dname "CN=debug"
$BT/apksigner sign --ks build/debug.keystore --ks-pass pass:android --key-pass pass:android --out build/SystemUpdate.apk build/aligned.apk
