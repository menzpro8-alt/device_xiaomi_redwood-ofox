#!/system/bin/sh
#
# Unified kernel module loader for xiaomi/redwood (Kernel 6.18 & 5.4)
#

KVER="$(uname -r)"

load_from_dir() {
    local mod_dir="$1"
    if [ -f "$mod_dir/modules.load" ]; then
        while IFS= read -r mod; do
            [ -z "$mod" ] && continue
            [ -f "$mod_dir/$mod" ] && insmod "$mod_dir/$mod" 2>/dev/null
        done < "$mod_dir/modules.load"
    else
        for mod in "$mod_dir"/*.ko; do
            [ -f "$mod" ] && insmod "$mod" 2>/dev/null
        done
    fi
}

case "$KVER" in
    6.*)
        load_from_dir "/vendor/lib/modules/6.18"
        ;;
    5.4.*)
        load_from_dir "/vendor/lib/modules/5.4"
        ;;
    *)
        load_from_dir "/vendor/lib/modules/6.18"
        load_from_dir "/vendor/lib/modules/5.4"
        ;;
esac

setprop twrp.modules.loaded true
