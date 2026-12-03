#!/system/bin/sh
#
# Brings the MT6991 connac3 WLAN up in recovery.
#
# Ported from the Skyward recovery for the same device; every step below was
# verified on the device in recovery mode. The order matters:
#
#  1. /vendor/lib/modules is a symlink into vendor_dlkm, and TWRP mounts
#     neither dlkm partition on its own.
#  2. conninfra_loader must have patched the chip before the WLAN driver
#     loads, otherwise the driver's firmware thread finds nothing and the
#     power-on write fails with EIO.
#  3. rfkill, libarc4 and bluetooth.ko must come from system_dlkm: the copies
#     in the ramdisk and in vendor_dlkm are other builds, and the kernel
#     refuses the ramdisk's rfkill with EPERM.
#  4. The power-on write is only accepted after conninfra's pre-calibration,
#     which needs Bluetooth's callback (uart_launcher opens the UART) and can
#     take a minute.

log() { echo "twrp-wifi: $*" > /dev/kmsg; }

mount_ro() {
    mountpoint -q "$2" && return 0
    mkdir -p "$2"
    mount -t erofs -o ro "$1" "$2" 2>/dev/null || mount -t ext4 -o ro "$1" "$2"
}

# The modules and the phone's own programs live on partitions TWRP leaves
# unmounted, and the calibration lives on nvdata.
mount_ro /dev/block/by-name/vendor_dlkm /vendor_dlkm || log "vendor_dlkm not mounted"
mount_ro /dev/block/by-name/system_dlkm /system_dlkm || log "system_dlkm not mounted"
mount_ro /dev/block/by-name/nvdata /mnt/vendor/nvdata || log "nvdata not mounted"

if [ ! -x /vendor/bin/conninfra_loader ]; then
    log "/vendor is not mounted, giving up"
    exit 1
fi

load() {
    name=$(basename "$1" .ko)
    lsmod | grep -q "^$name " && return 0
    insmod "$1" || log "insmod $name failed"
}

# The chip's firmware loader runs before the driver's modules: its patch gives
# the driver's firmware thread the pointer it reads at load time.
if [ "$(getprop vendor.connsys.driver.ready)" != "yes" ]; then
    setprop ctl.start wifi_conninfra_loader
    n=0
    while [ "$n" -lt 30 ] && [ "$(getprop vendor.connsys.driver.ready)" != "yes" ]; do
        n=$((n + 1))
        sleep 1
    done
    log "connsys driver ready: $(getprop vendor.connsys.driver.ready)"
fi

load /system_dlkm/lib/modules/rfkill.ko
load /system_dlkm/lib/modules/libarc4.ko
load /system_dlkm/lib/modules/bluetooth.ko
load /vendor_dlkm/lib/modules/cfg80211.ko
load /vendor_dlkm/lib/modules/btmtk_uart_unify.ko
load /vendor_dlkm/lib/modules/wmt_chrdev_wifi_connac3.ko
load /vendor_dlkm/lib/modules/wlan_drv_gen4m_6991_6653.ko

# The drivers create their nodes root-owned; the vendor's own rules give
# /dev/wmtWifi to the wifi account the assistant runs as, and a recovery's
# ueventd never read those rules because /vendor was not mounted in time.
chown 1010:1010 /dev/wmtWifi
chmod 0660 /dev/wmtWifi
chown 1000:1000 /dev/conninfra_dev
chmod 0660 /dev/conninfra_dev

# Bluetooth's side of conninfra's pre-calibration: the launcher opens the UART
# and the btmtk driver registers its callback. Without it the chip's pre-cal
# never completes and the power-on write keeps failing.
setprop ctl.start wifi_uart_launcher

# The chip's calibration sits in nvdata. The phone's NVRAM service can take
# minutes to say it read it, and what the assistant waits for is the saying,
# not the reading (it reads the files itself), so the properties are set here.
wifi_size=$(stat -c %s /mnt/vendor/nvdata/APCFG/APRDEB/WIFI 2>/dev/null)
setprop vendor.mtk.nvram.ready 1
[ -n "$wifi_size" ] && setprop vendor.service.wifi_nvram "Ready:1,$wifi_size"
setprop vendor.service.nvram_init Ready
setprop vendor.service.connxo_nvram.file /mnt/vendor/nvdata/APCFG/APRDEB/CONNXO

setprop ctl.start wifi_assistant
sleep 1

# The assistant watches the node for an attribute change and hands the chip its
# NVRAM when it sees one; giving it its owner again is that change.
chown 1010:1010 /dev/wmtWifi
chmod 0660 /dev/wmtWifi

# Power on. Until the pre-calibration is done the write is refused with EIO.
n=0
while [ "$n" -lt 120 ]; do
    if echo 1 > /dev/wmtWifi 2>/dev/null; then
        log "chip powered on after ${n}s"
        break
    fi
    n=$((n + 1))
    sleep 1
done
if [ "$n" -ge 120 ]; then
    log "the power-on write kept failing"
    exit 1
fi

n=0
while [ "$n" -lt 60 ] && [ ! -e /sys/class/net/wlan0 ]; do
    n=$((n + 1))
    sleep 1
done
if [ ! -e /sys/class/net/wlan0 ]; then
    log "wlan0 did not appear"
    exit 1
fi

ifconfig wlan0 up
log "wlan0 is up"

# toybox ping (what the GUI's connection test runs) uses an unprivileged ICMP
# socket, and the kernel's default range here is "1 0" - empty - so every ping
# fails with "socket SOCK_DGRAM: Permission denied". The range is per-netns and
# this one only lives as long as the recovery.
echo 0 2147483647 > /proc/sys/net/ipv4/ping_group_range 2>/dev/null
