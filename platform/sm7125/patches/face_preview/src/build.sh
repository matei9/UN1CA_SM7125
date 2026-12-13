#!/usr/bin/env bash
# Regenerates ../smali/com/k4/face/*.smali from the Java source here (javac + d8 + baksmali). Public SDK only.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC_DIR="${SRC_DIR:-$(cd "$HERE/../../../../.." && pwd)}"
SDK="${ANDROID_HOME:-$HOME/Android/Sdk}"
BT="$(find "$SDK"/build-tools -mindepth 1 -maxdepth 1 | sort -V | tail -n 1)"
JAR="$(find "$SDK"/platforms -mindepth 1 -maxdepth 1 -name 'android-*' | sort -V | tail -n 1)/android.jar"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/cls" "$TMP/dex"
mapfile -t SOURCES < <(find "$HERE/com" -name '*.java')
javac -nowarn -source 11 -target 11 -g:none -XDstringConcat=inline -cp "$JAR" -d "$TMP/cls" "${SOURCES[@]}"
mapfile -t CLASSES < <(find "$TMP/cls" -name '*.class')
"$BT/d8" --release --min-api 34 --lib "$JAR" --output "$TMP/dex" "${CLASSES[@]}"
rm -rf "$HERE/../smali"
java -cp "$SRC_DIR/out/tools/bin/apktool.jar" com.android.tools.smali.baksmali.Main d -o "$HERE/../smali" "$TMP/dex/classes.dex"
find "$HERE/../smali" -name '*.smali' | sort
