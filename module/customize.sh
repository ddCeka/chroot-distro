#!/system/bin/sh
# shellcheck disable=SC2034
SKIPMOUNT=false
PROPFILE=false
POSTFSDATA=false
LATESTARTSERVICE=true

ui_print "- Checking BusyBox compatibility..."

if ! command -v busybox >/dev/null 2>&1; then
    ui_print "! BusyBox is not installed. Please install BusyBox v1.36.1 or newer."
    abort "! Installation aborted due to missing BusyBox"
fi

current_version=$(busybox | sed -n 's/.* v\([0-9]*\.[0-9]*\.[0-9]*\).*/\1/p')
if [ -z "$current_version" ]; then
    ui_print "! Unable to determine BusyBox version"
    abort "! Installation aborted due to BusyBox version detection failure"
fi

ver_major=$(echo "$current_version" | cut -d. -f1)
ver_minor=$(echo "$current_version" | cut -d. -f2)
ver_patch=$(echo "$current_version" | cut -d. -f3)
numeric_version=$((ver_major * 10000 + ver_minor * 100 + ver_patch))

if [ "$numeric_version" -lt 13601 ]; then
    ui_print "! BusyBox $current_version is unsupported."
    ui_print "! Please install BusyBox NDK v1.36.1 (recommended)."
    abort "! Installation aborted"
elif [ "$numeric_version" -gt 13601 ]; then
    ui_print "! Warning: BusyBox $current_version detected."
    ui_print "! v1.36.1 (osm0sis NDK) is recommended for best compatibility."
fi

ui_print "- BusyBox version $current_version detected - Compatible!"

# Ensure backup exists for module.prop self-healing
if [ -f "$MODPATH/module.prop" ]; then
    cp -f "$MODPATH/module.prop" "$MODPATH/module.prop.bak"
fi
