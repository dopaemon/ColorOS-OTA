# ColorOS-OTA

OTA update feeds and Full Hybrid Base releases for ColorOS 17 custom ports on Xiaomi 12S (`mayfly`), powered by **100% stock ColorOS 17 `OTA.apk` UI** + automatic OrangeFox/TWRP flashing (`ota-bridge/`, fail-closed security `QA-083`).

> **MANDATORY KERNEL REQUIREMENT — DoraCore 6.6 (`Rebase-6.6` #6+):**
> This ColorOS 17 port **requires [DoraCore Kernel (`Rebase-6.6`)](https://github.com/dopaemon/android_kernel_xiaomi_common)** (Linux `6.6.162-DoraCore`, NonGKI full-stack `boot` + `vendor_boot` + `dtbo` + `vendor_dlkm` + `system_dlkm`, KernelSU-Next v3.4.2 + SUSFS v2.4.0 + Baseband-guard + BORE + WALT, KMI CRC `16,844/16,844`).
> DoraCore is already bundled inside the Full Hybrid Base release (`base-mayfly`) and inside verified Patch/Full OTA updates.

---

## Full Hybrid Base ROM Download (Auto-Download, Verify & Join `< 2 GiB` Parts)

Each Full Hybrid Release (`base-<device>`, e.g. [`base-mayfly`](https://github.com/dopaemon/ColorOS-OTA/releases/tag/base-mayfly)) supports **both** direct **TWRP / OrangeFox** flashing AND **PC Fastboot** (`clean_flash.sh` / `clean_flash.bat`).

### Android Termux (saves directly to `/sdcard/`)
> **Required:** Run `termux-setup-storage` and grant storage permission first — `download.sh` enforces this before downloading.

```sh
termux-setup-storage
curl -fsSL https://raw.githubusercontent.com/dopaemon/ColorOS-OTA/main/download.sh -o download.sh
chmod +x download.sh
./download.sh mayfly
```

### macOS / Linux (`sh`, `bash`, `zsh` — saves to `~/Downloads/`)
```sh
curl -fsSL https://raw.githubusercontent.com/dopaemon/ColorOS-OTA/main/download.sh -o download.sh
chmod +x download.sh
./download.sh mayfly
```

### Windows (CMD / PowerShell — saves to `%USERPROFILE%\Downloads`)
```cmd
curl.exe -fsSL https://raw.githubusercontent.com/dopaemon/ColorOS-OTA/main/download.bat -o download.bat
download.bat mayfly
```

---

## OTA Channels (`mayfly` — Xiaomi 12S)

| Channel | Manifest URL | Notes |
|---|---|---|
| **Official (Stable)** | `https://raw.githubusercontent.com/dopaemon/ColorOS-OTA/main/mayfly/ota.json` | Stable release channel |
| **Beta Program** | `https://raw.githubusercontent.com/dopaemon/ColorOS-OTA/main/mayfly/beta.json` | Latest Beta (`v20261206-beta` + DoraCore `#6`: SDM `TryLegacyWCG` P3 Z-order fix, real OP13 GameOpt HAL, ColorOS eBPF, FastDiscard, LinkPower GenL) |

Switch between **Official** and **Beta** directly on the device under **Settings → About device → ColorOS 17 → `⋮` → Beta Program** (*Chương trình Beta*).

## Source Repositories

- **ROM Port (`lineage-base`):** [`dopaemon/ColorOS-mayfly`](https://github.com/dopaemon/ColorOS-mayfly)
- **Mandatory Kernel (`Rebase-6.6`):** [`dopaemon/android_kernel_xiaomi_common`](https://github.com/dopaemon/android_kernel_xiaomi_common)
