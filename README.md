# ColorOS-OTA

OTA update feeds and release assets for ColorOS 17 custom ports on Xiaomi 12S (`mayfly`), powered by **100% stock ColorOS 17 `OTA.apk` UI** + automatic OrangeFox/TWRP flashing (`ota-bridge/`, fail-closed security `QA-083`).

> **MANDATORY KERNEL REQUIREMENT — DoraCore 6.6 (`Rebase-6.6` #6+):**
> This ColorOS 17 port **requires [DoraCore Kernel (`Rebase-6.6`)](https://github.com/dopaemon/android_kernel_xiaomi_common)** (Linux `6.6.162-DoraCore`, NonGKI full-stack `boot` + `vendor_boot` + `dtbo` + `vendor_dlkm` + `system_dlkm`, KernelSU-Next v3.4.2 + SUSFS v2.4.0 + Baseband-guard + BORE + WALT, KMI CRC `16,844/16,844`).
> DoraCore supplies all ported OnePlus 13 ColorOS 17 kernel subsystems (`oplus_locking`, `oplus_ux`, `oplus_binder`, `oplus_hans`, `uxmem_opt`, `oplus_game_opt`, `oplus_game_frame_sync`, `oplus_ufs_fastdiscard`, `oplus_io_priority`, `oplus_net`, `oplus_linkpower`, `CONFIG_BPF_STREAM_PARSER=y`) plus Xiaomi `mayfly` thermal/BCL/PMIC/charger/haptics fixes.
>
> **Security (`QA-083`):** Automatic flashing of `/sdcard/DoraCore-auto.zip` has been permanently removed. DoraCore kernel updates are bundled directly inside SHA-256/MD5-verified Patch/Full OTA packages (or flashed manually via **Settings → About device → ColorOS 17 → `⋮` → Local Install**).

## Channels (`mayfly` — Xiaomi 12S)

| Channel | Manifest URL | Notes |
|---|---|---|
| **Official (Stable)** | `https://raw.githubusercontent.com/dopaemon/ColorOS-OTA/main/mayfly/ota.json` | Stable release channel |
| **Beta Program** | `https://raw.githubusercontent.com/dopaemon/ColorOS-OTA/main/mayfly/beta.json` | Latest builds (`v20261206-beta` + DoraCore `#6`: SDM `TryLegacyWCG` P3 Z-order fix, real OP13 GameOpt HAL, ColorOS eBPF, FastDiscard, LinkPower GenL) |

Switch between **Official** and **Beta** directly on the device under **Settings → About device → ColorOS 17 → `⋮` → Beta Program** (*Chương trình Beta*).

## Source Repositories

- **ROM Port (`lineage-base`):** [`dopaemon/ColorOS-mayfly`](https://github.com/dopaemon/ColorOS-mayfly)
- **Mandatory Kernel (`Rebase-6.6`):** [`dopaemon/android_kernel_xiaomi_common`](https://github.com/dopaemon/android_kernel_xiaomi_common)
