#!/system/bin/sh
# Runs the Wi-Fi supplicant for the recovery UI, which starts and stops the
# "wpa_supplicant" init service and drives it through wpa_cli.
#
# TWRP's recovery build installs as wpa_supplicant_recovery (some trees rename
# it to wpa_supplicant with a Soong stem); the vendor's supplicant is the
# fallback for a build that produced neither. The system's libraries must come
# first (see wpa_cli).
for supplicant in /system/bin/wpa_supplicant_recovery /system/bin/wpa_supplicant; do
    if [ -x "$supplicant" ]; then
        exec "$supplicant" "$@"
    fi
done

LD_LIBRARY_PATH=/system/lib64:/vendor/lib64
export LD_LIBRARY_PATH
exec /vendor/bin/hw/wpa_supplicant "$@"
