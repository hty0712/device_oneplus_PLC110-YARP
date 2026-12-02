#!/system/bin/sh
# uart_launcher opens the Bluetooth UART. The btmtk driver registers Bluetooth's
# side of conninfra's pre-calibration when the UART is opened, and WLAN's
# power-on waits for both sides to be registered.
LD_LIBRARY_PATH=/system/lib64:/vendor/lib64
export LD_LIBRARY_PATH
exec /vendor/bin/uart_launcher -f 1 -p /dev/ttyS3
