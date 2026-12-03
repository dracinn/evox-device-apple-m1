# evox-device-apple-m1

Device configuration for **Evolution X on Apple Silicon Macs**, initially
the M1 MacBook Air (MacBookAir10,1 / T8103 / **j313**). Syncs to
`device/apple/m1` in an Evolution X (`cnb` / Android 17 / lineage-24.0)
tree — see [evox-m1-manifest](https://github.com/dracinn/evox-m1-manifest).

## Layout

```
common/    family-shared: BoardConfigCommon, device-common.mk, init,
           keylayout, input-device config (Apple SPI keyboard/trackpad)
j313/      MacBook Air M1: product files, BoardConfig, fstab, sepolicy,
           overlays, vintf, recovery
prebuilts/ staging points for binary inputs (NOT in git):
           graphics/android/ — Mesa AGX Vulkan/GLES .so files built by
           evox-build-infra CI (mesa-android-latest release)
```

## Products

| product | purpose |
|---|---|
| `lineage_j313` | Evolution X — the daily-driver build |
| `aosp_j313` | pure-AOSP base (debugging platform vs EvoX-layer issues) |
| `twrp_j313` | OrangeFox recovery — later phase, needs the recovery manifest |

Build with `breakfast j313` then `brunch j313` — the Android 17 lunch
release suffix moves with QPRs, so no hardcoded lunch combos here.

## Hardware notes

- `ro.hardware=m1` — fstab.m1, init.m1.rc, ueventd.m1.rc naming follows it
- Wi-Fi/BT/AGX firmware is proprietary — extracted from macOS locally by
  the vendor packaging flow, never committed (see evox-build-infra docs)
- Mesa is consumed as validated prebuilts (`cc_prebuilt_library_shared`
  in prebuilts/graphics/Android.bp); `libdrm`/`libz` resolve to platform
  vendor variants — do not ship Mesa's own copies
- Android 17 / API 37 / lineage-24.0 — Mesa artifacts built against
  Android 16's NDK must be re-validated (ABI check is in the bp's
  shared_libs declarations, so Soong check_elf catches mismatches)

## Status

Structural bring-up — not yet validated by a completed build.
