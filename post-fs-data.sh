#!/system/bin/sh
M=${0%/*}

# Меняем SELinux-контекст и на нижнем слое модуля, и на смонтированном пути
chcon u:object_r:hal_fingerprint_default_exec:s0 "$M/system/vendor/bin/hw/mfp-daemon" 2>/dev/null
chcon u:object_r:hal_fingerprint_default_exec:s0 /vendor/bin/hw/mfp-daemon 2>/dev/null
chcon u:object_r:vendor_file:s0 "$M/system/vendor/lib64/librodin_fp_compat.so" 2>/dev/null
chcon u:object_r:vendor_file:s0 /vendor/lib64/librodin_fp_compat.so 2>/dev/null

for NODE in \
  /sys/devices/platform/goodix_ts.0/fod_enable \
  /sys/devices/platform/focaltech_ts.0/fod_enable \
  /sys/devices/virtual/touch/touch_dev/fod_enable \
  /sys/class/touch/touch_dev/fod_enable
do
  if [ -e "$NODE" ]; then
    chown system:system "$NODE"
    chmod 0660 "$NODE"
  fi
done
