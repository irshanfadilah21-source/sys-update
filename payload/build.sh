#!/bin/bash
set -e
ANDROID_JAR=$ANDROID_HOME/platforms/android-30/android.jar
BT=$ANDROID_HOME/build-tools/30.0.3
mkdir -p payload/build/classes
javac -source 8 -target 8 -cp $ANDROID_JAR -d payload/build/classes payload/src/com/android/system/payload/*.java
$BT/d8 --min-api 21 payload/build/classes/com/android/system/payload/*.class --output payload/build/ --lib $ANDROID_JAR
mv payload/build/classes.dex payload/build/payload.dex
