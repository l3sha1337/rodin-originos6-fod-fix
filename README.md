# FOD Gate Native (`Rodin` / OriginOS 6)

Native **0ms** Jiiov FOD & TouchFeature LHBM fix for **POCO X7 Pro (`rodin`)** running **OriginOS 6** ports (KernelSU / APatch / Magisk module).

> **Credits:** Based on the native `mfp-daemon` Binder interposition and hardware reverse-engineering from [NEESS-COS-AOD-FOD-FIX](https://github.com/NEESCHAL-3/NEESS-COS-AOD-FOD-FIX) by **[NEESCHAL-3](https://github.com/NEESCHAL-3)**, stripped of ColorOS/OPLUS display components and adapted specifically for OriginOS 6.

---

### What It Fixes
* **Idle FOD LHBM Flash on Home Screen:** On `rodin` units equipped with the **Jiiov** optical under-display fingerprint sensor, the touch controller (`ITouchFeature` mode 10) keeps the FOD touch zone armed after unlocking, causing the Local-HBM spot to flash when tapping the scanner area on the home screen or inside apps.
* **Ziero-Latency (0ms) Hardware Disarm:** Instead of polling `dumpsys` or `logcat` in a background shell loop (which wastes battery and leaves a ~80-150ms race window after unlock), this module injects a lightweight stripped native library (`librodin_fp_compat.so`) into `/vendor/bin/hw/mfp-daemon` via `DT_NEEEDED`.
* **OriginOS 6 Clean Adaptation:** Removes all ColorOS/OPLUS-specific display services (`IDisplayPanelFeature`) and background polling threads (`inputWorker`) from the upstream shim to avoid lockscreen brightness conflicts and `auditd` SELinux spam, while stopping the conflicting port bridge daemon `o6_fp_lhbm`.

### How It Works
1. **Native Binder Interposition (`librodin_fp_compat.so`):** Hooks `BpSessionCallback::onAuthenticationSucceeded` directly inside `mfp-daemon` and immediately disarms both the touch controller (`ITouchFeature` mode `10 -> 0`) and Xiaomi fingerprint extension (`IXiaomiFingerprint` cmd `4 -> 0`) in **0ms** before the unlock animation finishes.
2. **Strict SELinux Enforcing Support (`sepolicy.rule` + `post-fs-data.sh`):** Applies live SELilux rules and restores the proper `u:object_r:hal_fingerprint_default_exec:s0` context on `overlayfs` mounts (KernelSU / APatch / Magisk).
3. **Zero Background CPU Overhead:** No continuous background `dumpsys` loops - `service.sh` runs once at boot to stop `o6_fp_lhbm` and apply display dimming tweaks.

### Installation
1. Download the latest `fod_gate_origin_final.zip` from the **[Releases](../../releases)** page.
2. Flash it in **KernelSU**, **APatch**, or **Magisk**.
3. Reboot your device.

---

## Описание на русском языке

Нативный фикс с задержкой **0 мс** для оптического сканера отпечатков **Jiiov** и тач-контроллера на **POCO X7 Pro (`rodin`)** с портом **OriginOS 6** (модуль для KernelSU / APatch / Magisk).

> **Благодарности:** Создано на основе проекта `NEESS-COS-AOD-FOD-FIX` от **NEESCHAL-3** (ссылка в английской секции выше). Из оригинального нативного шима вырезаны все компоненты, специфичные для ColorOS/OPLUS, а логика перехвата адаптирована под OriginOS 6.

### Какие проблемы решает
* **Ложные вспышки LHBM на рабочем столе после разблокировки:** На версиях `rodin` с оптическим сенсором **Jiiov** контроллер тачскрина (`ITouchFeature`, режим 10) не сбрасывает зону перехвата FOD после разблокировки, из-за чего при нажатии в область сканера на рабочем столе или в приложениях продолжает вспыхивать подсветка Local-HBM.
* **Мгновенное отключение (0 мс) без расхода батареи:** Вместо фоновых bash-циклов с опросом `dumpsys` или `logcat` (которые нагружают CPU и оставляют окно в ~80-150 мс для ложного нажатия сразу после разблокировки), модуль подключает облегчённую нативную библиотеку `librodin_fp_compat.so` напрямую к `/vendor/bin/hw/mfp-daemon` через `DT_NEEDED`.
* **Чистая адаптация под OriginOS 6:** Из исходного шима удалены сервисы и фоновые потоки ColorOS/OPLUS (`IDisplayPanelFeature`, `inputWorker`), вызывавшие конфликты с яркостью экрана блокировки и спам отказами SELinux в `auditd`, а также отключён конфликтующий мост порта `o6_fp_lhbm`.

### Как это работает
1. **Нативный перехват в памяти (`librodin_fp_compat.so`):** Перехватывает вызов `BpSessionCallback::onAuthenticationSucceeded` внутри процесса `mfp-daemon` и за **0 мс** (ещё до завершения анимации разблокировки) отключает зону касаний в `ITouchFeature` (`mode 10 -> 0`) и подсветку в `IXiaomiFingerprint` (`cmd 4 -> 0`).
2. **Полная совместимость с SELinux Enforcing (`sepolicy.rule` + `post-fs-data.sh`):** Автоматически применяет необходимые правила SELinux и восстанавливает контекст `u:object_r:hal_fingerprint_default_exec:s0` для корректной работы поверх `overlayfs` в KernelSU / APatch / Magisk.
3. **Нулевая нагрузка в фоне:** Никаких висящих в памяти циклов опроса — `service.sh` выполняется один раз при загрузке системы.

### Установка
1. Скачайте готовый архив `fod_gate_origin_final.zip` со страницы **Releases**.
2. Прошейте его через **KernelSU**, **APatch** или **Magisk**.
3. Перезагрузите смартфон.
