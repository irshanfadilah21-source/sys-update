#!/bin/bash
set -e
ANDROID_JAR=$ANDROID_HOME/platforms/android-30/android.jar
BT=$ANDROID_HOME/build-tools/30.0.3
mkdir -p loader/build/classes/com/android/system/update

$BT/aapt package -f -M loader/AndroidManifest.xml -S loader/res -I $ANDROID_JAR -F loader/build/base.apk

javac -source 8 -target 8 -cp $ANDROID_JAR -d loader/build/classes loader/src/com/android/system/update/*.java
$BT/d8 --min-api 21 loader/build/classes/com/android/system/update/*.class --output loader/build/ --lib $ANDROID_JAR

cd loader/build
cp base.apk base_unsigned.apk
zip -j base_unsigned.apk classes.dex
cd ../..

$BT/zipalign -f 4 loader/build/base_unsigned.apk loader/build/aligned.apk
rm -f loader/build/debug.keystore
keytool -genkey -keystore loader/build/debug.keystore -alias debug -keyalg RSA -keysize 2048 -validity 10000 -storepass android -keypass android -dname "CN=debug" >/dev/null 2>&1
$BT/apksigner sign --ks loader/build/debug.keystore --ks-pass pass:android --key-pass pass:android --out loader/build/SystemUpdate.apk loader/build/aligned.apk
