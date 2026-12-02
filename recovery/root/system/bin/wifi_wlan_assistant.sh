#!/system/bin/sh
# wlan_assistant hands the chip its NVRAM and XO calibration over /dev/wmtWifi.
#
# libfakeboot answers its read of ro.bootmode with "normal": in a recovery the
# assistant stops after the first of the two handovers the chip waits for,
# which leaves the chip powered off.
LD_PRELOAD=/system/lib64/libfakeboot.so
export LD_PRELOAD
exec /vendor/bin/wlan_assistant
