#!/system/bin/sh
# conninfra_loader downloads the connectivity chip's firmware and sets
# vendor.connsys.driver.ready=yes once the patch is in.
#
# The system's libraries come first: a vendor program given /vendor/lib64 first
# loads the vendor's libbinder_ndk.so instead of the recovery's and dies with
# "cannot locate symbol ... referenced by libbinder_ndk.so".
LD_LIBRARY_PATH=/system/lib64:/vendor/lib64
export LD_LIBRARY_PATH
exec /vendor/bin/conninfra_loader
