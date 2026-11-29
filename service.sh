#!/system/bin/sh
PATH=/system/bin:/system/xbin:/vendor/bin; export PATH

until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 1; done

# Останавливаем конфликтующий shell-мост o6_fp_lhbm — теперь гашением за 0 мс управляет librodin_fp_compat.so
setprop ctl.stop o6_fp_lhbm

# Фикс тёмного экрана блокировки в OriginOS 6 (повторяем после старта SystemUI и FaceService)
for d in 3 8 15; do
  sleep "$d"
  resetprop -n persist.sys.vivo.face.wallpaper.brightness.adjustment 0
  resetprop -n persist.sys.vivo.face.privacy.brightness.adjustment 0
  resetprop -n persist.vendor.sys.fp.fod.lhbmoffafterresult 1
done
