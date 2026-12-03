# ColorOS-OTA

OTA update feeds and Full Hybrid Base releases for ColorOS 17 custom ports on **Xiaomi 12S (`mayfly`)** and **Xiaomi 12 (`cupid`)**, powered by **100% stock ColorOS 17 `OTA.apk` UI** + automatic OrangeFox/TWRP flashing (`ota-bridge/`, fail-closed security `QA-083`).

> **MANDATORY KERNEL REQUIREMENT — DoraCore 6.6 (`Rebase-6.6`):**
> This ColorOS 17 port **requires [DoraCore Kernel (`Rebase-6.6`)](https://github.com/dopaemon/android_kernel_xiaomi_common)** (Linux `6.6.162-DoraCore`, NonGKI full-stack `boot` + `vendor_boot` + `dtbo` + `vendor_dlkm` + `system_dlkm`, KernelSU-Next v3.4.2 + SUSFS v2.4.0 + Baseband-guard + BORE + WALT, universal SM8450/SM8475/SM7475 support).
> DoraCore + OrangeFox R12.0 Recovery are already bundled inside each Full Hybrid Base release (`base-mayfly`, `base-cupid`) and inside verified Patch/Full OTA updates.

---

## Full Hybrid Base ROM Download (Auto-Download, Verify & Join `< 2 GiB` Parts)

Each Full Hybrid Release (`base-<device>`) supports **both** direct **TWRP / OrangeFox** flashing AND **PC Fastboot** (`clean_flash.sh` / `clean_flash.bat`):
- **Xiaomi 12S (`mayfly`):** [`base-mayfly`](https://github.com/dopaemon/ColorOS-OTA/releases/tag/base-mayfly)
- **Xiaomi 12 (`cupid`):** [`base-cupid`](https://github.com/dopaemon/ColorOS-OTA/releases/tag/base-cupid)

### Android Termux (saves directly to `/sdcard/`)
> **Required:** Run `termux-setup-storage` and grant storage permission first — `download.sh` enforces this before downloading.

```sh
termux-setup-storage
curl -fsSL https://raw.githubusercontent.com/dopaemon/ColorOS-OTA/main/download.sh -o download.sh
chmod +x download.sh
./download.sh mayfly   # or: ./download.sh cupid
```

### macOS / Linux (`sh`, `bash`, `zsh` — saves to `~/Downloads/`)
```sh
curl -fsSL https://raw.githubusercontent.com/dopaemon/ColorOS-OTA/main/download.sh -o download.sh
chmod +x download.sh
./download.sh mayfly   # or: ./download.sh cupid
```

### Windows (CMD / PowerShell — saves to `%USERPROFILE%\Downloads`)
```cmd
curl.exe -fsSL https://raw.githubusercontent.com/dopaemon/ColorOS-OTA/main/download.bat -o download.bat
download.bat mayfly
:: or: download.bat cupid
```

---

## OTA Channels

### Xiaomi 12S (`mayfly`)
| Channel | Manifest URL | Notes |
|---|---|---|
| **Official (Stable)** | `https://raw.githubusercontent.com/dopaemon/ColorOS-OTA/main/mayfly/ota.json` | Stable release channel |
| **Beta Program** | `https://raw.githubusercontent.com/dopaemon/ColorOS-OTA/main/mayfly/beta.json` | Latest Beta (`v20261206-beta` + DoraCore `#6`: SDM `TryLegacyWCG` P3 Z-order fix, real OP13 GameOpt HAL, ColorOS eBPF, FastDiscard, LinkPower GenL) |

### Xiaomi 12 (`cupid`)
| Channel | Manifest URL | Notes |
|---|---|---|
| **Official (Stable)** | `https://raw.githubusercontent.com/dopaemon/ColorOS-OTA/main/cupid/ota.json` | Stable release channel (`v20261206` baseline + DoraCore 6.6.162 + OrangeFox R12.0) |
| **Beta Program** | `https://raw.githubusercontent.com/dopaemon/ColorOS-OTA/main/cupid/beta.json` | Beta channel (`v20261206` baseline, 100% feature parity with `mayfly`) |

Switch between **Official** and **Beta** directly on the device under **Settings → About device → ColorOS 17 → `⋮` → Beta Program** (*Chương trình Beta*).

## Source Repositories

- **ROM Port (`mayfly` / `lineage-base`):** [`dopaemon/ColorOS-mayfly`](https://github.com/dopaemon/ColorOS-mayfly)
- **Mandatory Kernel (`Rebase-6.6`):** [`dopaemon/android_kernel_xiaomi_common`](https://github.com/dopaemon/android_kernel_xiaomi_common)
