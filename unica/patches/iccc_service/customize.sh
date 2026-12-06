APPLY_PATCH "system" "system/framework/services.jar" \
    "$MODPATH/iccc/services.jar/0001-Nuke-ICCC-service.patch"

ICCC_SMALI="$(find "$APKTOOL_DIR/system/framework/services.jar" -type f \
    -path '*/com/android/server/IcccManagerService.smali' -print -quit)"
if [ -z "$ICCC_SMALI" ]; then
    ABORT "IcccManagerService.smali not found in /system/system/framework/services.jar"
fi

# Strip IcccManagerService dynamically so QB source hashes and helper bodies do not break git apply.
LOG "- Stubbing out ${ICCC_SMALI#"$APKTOOL_DIR"/}"
if ! awk '
    /^\.class[[:space:]]/ { print; next }
    /^\.super[[:space:]]/ { print ".super Ljava/lang/Object;"; next }
    /^\.method[[:space:]].*[[:space:]]native[[:space:]]/ {
        print ""
        print
        in_native = 1
        next
    }
    in_native {
        print
        if (/^\.end method/) {
            in_native = 0
        }
    }
' "$ICCC_SMALI" > "$ICCC_SMALI.tmp" || ! mv "$ICCC_SMALI.tmp" "$ICCC_SMALI"; then
    rm -f "$ICCC_SMALI.tmp"
    ABORT "Failed to stub out IcccManagerService.smali"
fi
unset ICCC_SMALI

APPLY_PATCH "system" "system/framework/framework.jar" \
    "$MODPATH/iccc/framework.jar/0001-Nuke-ICCC-service.patch"

EVAL "rm -f \"$APKTOOL_DIR/system/framework/framework.jar/smali_classes6/com/samsung/android/iccc/IIntegrityControlCheckCenter\\\$Stub.smali\""
EVAL "rm -f \"$APKTOOL_DIR/system/framework/framework.jar/smali_classes6/com/samsung/android/iccc/IIntegrityControlCheckCenter\\\$Stub\\\$Proxy.smali\""
EVAL "rm -f \"$APKTOOL_DIR/system/framework/framework.jar/smali_classes6/com/samsung/android/iccc/IIntegrityControlCheckCenter\\\$Default.smali\""
EVAL "rm -f \"$APKTOOL_DIR/system/framework/framework.jar/smali_classes6/com/samsung/android/iccc/IIntegrityControlCheckCenter.smali\""

EVAL "rm -f \"$APKTOOL_DIR/system/framework/services.jar/smali/com/android/server/IcccManagerService\\\$1.smali\""
