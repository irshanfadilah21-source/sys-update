#!/bin/bash
set -e
ANDROID_JAR=$ANDROID_HOME/platforms/android-30/android.jar
BT=$ANDROID_HOME/build-tools/30.0.3
cd payload
mkdir -p build/classes
javac -source 8 -target 8 -cp $ANDROID_JAR -d build/classes src/com/android/system/payload/*.java
$BT/d8 build/classes/com/android/system/payload/*.class --output build/ --lib $ANDROID_JAR
