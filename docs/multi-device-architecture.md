# Multi-device architecture — sharing model for Apple Silicon Macs

Goal: adding a new Mac (j293 MBP13, j274 mini, j456 iMac, later t6000/t8112
families) must never mean copying a device tree. Anything true for more
than one device lives exactly once, at the lowest shared layer.

## Inheritance layers

```
apple silicon common      kernel, mesa/AGX, recovery wrapper+logging,
   (all devices)          simpledrm boot chain, pstore/diag design
        │
t8103 family common       this repo's common/ — init, ueventd, keylayout,
   (M1: j313 j293         fstab shape, partition map, HAL config,
    j274 j456)            BoardConfigCommon
        │
device                    j313/ — dtb selection, panel/display props,
                          permissions xml, thermal+battery quirks,
                          lunch target, FOX build device name
```

Later SoC families (t6000 M1Pro/Max, t8112 M2, …) get sibling family repos
(e.g. evox-device-apple-t6000) that reuse the top layer unchanged and
re-share everything that is genuinely identical. If something exists in
two family trees, that is a bug: factor it upward.

## What is shared, and why it is safe

- **One kernel for every device.** The asahi kernel builds all dtbs;
  per-device selection is a boot-chain concern (limine entry / U-Boot),
  never a kernel fork. Kernel repo must stay device-neutral.
- **Recovery graphics fixes are universal.** simpledrm inherits the
  bootloader framebuffer on every Mac; RGBX_8888 and the drmModeAddFB2
  failure mode are identical across models. Never fix per-device.
- **The v15 logging wrapper, crashloop timeout, diag partition** are
  device-independent and live in the shared overlay / build infra.
- **Partition map is identical across t8103 Macs** (nvme0n1p8 system,
  p9 vendor, p10 metadata/diag, p11 userdata). fstab stays in common.
- **Resolution does not matter** in recovery or bring-up Android — the
  inherited framebuffer is whatever the bootloader set. Do not hardcode
  j313's 2560x1600 anywhere shared.

## What is genuinely per-device

- dtb file + which one the boot entries reference
- hardware permissions/capability xml, display density/rotation hints
- input device variants (keylayout mostly shared; idc sometimes not)
- speaker/thermal/battery configuration once those subsystems land
- lunch target + FOX_BUILD_DEVICE + boot packaging metadata

## Rules

1. Fix once, in the lowest layer where the fix is true.
2. No copy-paste between device dirs — factor up immediately.
3. Device dirs contain deltas only; a device dir that keeps growing
   is a smell that something belongs in common.
4. Build scripts take the device as a parameter (FOX_BUILD_DEVICE /
   lunch target); nothing device-specific hardcoded in infra.

## Adding a new device — checklist

1. `mkdir <codename>/` beside j313, inherit common in BoardConfig.mk
2. Drop its dtb into prebuilts, wire boot packaging
3. Write only the delta files; move anything shared into common/ as you go
4. Add the lunch target mapping to build infra
5. Boot-test with the same shared recovery image mechanics
