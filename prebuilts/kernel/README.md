# prebuilts/kernel — staging dir, NOT in git

The build orchestrator (evox-build-infra) stages here before `m`:

```
prebuilts/kernel/Image          — merged-config kernel image
prebuilts/kernel/dtbs/*.dtb     — device trees (t8103-j313.dtb among them)
```

Built by evox-kernel-apple-m1/scripts/build-kernel.sh from the pinned
aurora-silicon/linux commit. Do not commit binaries.
