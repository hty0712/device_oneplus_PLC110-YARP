#!/system/bin/sh
# Runs the Wi-Fi supplicant for the recovery UI, which starts and stops the
# "wpa_supplicant" init service and drives it through wpa_cli.
#
# device.mk names wpa_supplicant_recovery, which installs under its plain stem
# as /system/bin/wpa_supplicant; the vendor's supplicant is the fallback for a
# build that produced neither. The system's libraries must come first, or a
# vendor program loads the vendor's libbinder_ndk.so over the recovery's.
for supplicant in /system/bin/wpa_supplicant /system/bin/wpa_supplicant_recovery; do
    if [ -x "$supplicant" ]; then
        exec "$supplicant" "$@"
    fi
done

LD_LIBRARY_PATH=/system/lib64:/vendor/lib64
export LD_LIBRARY_PATH
exec /vendor/bin/hw/wpa_supplicant "$@"
