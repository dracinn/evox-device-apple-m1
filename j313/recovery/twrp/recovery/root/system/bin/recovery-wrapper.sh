#!/system/bin/sh
WRAPPER_VERSION=v28
echo "============================================" > /dev/kmsg
echo 0 > /sys/fs/selinux/enforce 2>/dev/null; setenforce 0 2>/dev/null
echo "v28: proc-fb=[$(cat /proc/fb 2>/dev/null)] sysdev=[$(cat /sys/class/graphics/fb0/dev 2>/dev/null)]" > /dev/kmsg
FBMM=$(cat /sys/class/graphics/fb0/dev 2>/dev/null)
mkdir /dev/graphics 2>/dev/null
if [ -n "$FBMM" ]; then
  MJ=${FBMM%:*}; MN=${FBMM#*:}
  mknod /dev/graphics/fb0 c $MJ $MN 2>/dev/null
  mknod /dev/fb0 c $MJ $MN 2>/dev/null
else
  mknod /dev/graphics/fb0 c 29 0 2>/dev/null; mknod /dev/fb0 c 29 0 2>/dev/null
fi
chmod 666 /dev/graphics/fb0 /dev/fb0 2>/dev/null
echo "v28: fb open test: $(ls -l /dev/graphics/fb0 /dev/fb0 2>&1)" > /dev/kmsg
setprop sys.use_memfd true 2>/dev/null
echo "v28: use_memfd=[$(getprop sys.use_memfd 2>&1)] treble=[$(getprop ro.treble.enabled 2>&1)]" > /dev/kmsg
echo "RECOVERY-WRAPPER v28 BOOTED" > /dev/kmsg
echo "============================================" > /dev/kmsg
# recovery-wrapper v28 — persistent logging target priority chain:
#   1. ESP (nvme0n1p4, vfat)  — readable as plain files from macOS
#   2. metadata as diag (nvme0n1p10, ext4) — dedicated log partition role;
#      blank during bring-up, zero conflict. harvest: dd p10 + strings.
# userdata is deliberately NOT a target anymore — it must become a real
# data partition. All writes are FILES on real filesystems because raw
# block writes die in the SSD volatile cache without flush commands.
# Writes to every mounted target each cycle: persistence of each backend
# is empirically cross-verified in a single boot.

mkdir /esp /diag 2>/dev/null

# --- target 1: ESP --------------------------------------------------------
if ! grep -q " /esp " /proc/mounts 2>/dev/null; then
  for i in 1 2 3 4 5 6 7 8 9 10; do
    mount -t vfat -o rw,sync /dev/block/nvme0n1p4 /esp > /dev/kmsg 2>&1 && break
    sleep 1
  done
  echo "v28: esp mount attempts=$i rc=$(grep -c ' /esp ' /proc/mounts 2>/dev/null)" > /dev/kmsg
fi
ESP_OK=0
grep -q " /esp " /proc/mounts 2>/dev/null && ESP_OK=1
mkdir /esp/evox/log 2>/dev/null

# --- target 2: metadata as dedicated diag partition ------------------------
if ! grep -q " /diag " /proc/mounts 2>/dev/null; then
  if ! mount -t ext4 /dev/block/nvme0n1p10 /diag 2>/dev/null; then
    if [ ! -e /tmp/.diagfmt ]; then
      echo "v28: formatting metadata as ext4 diag partition" > /dev/kmsg
      mke2fs -t ext4 -q /dev/block/nvme0n1p10 > /dev/kmsg 2>&1
      echo "v28: diag mkfs rc=$?" > /dev/kmsg
      echo 1 > /tmp/.diagfmt
    fi
    mount -t ext4 /dev/block/nvme0n1p10 /diag 2>/dev/null
  fi
fi
DIAG_OK=0
grep -q " /diag " /proc/mounts 2>/dev/null && DIAG_OK=1

# --- harvest ---------------------------------------------------------------
do_harvest() {
  if [ "$ESP_OK" = "1" ]; then
    [ -e /tmp/recovery.log ] && cp /tmp/recovery.log /esp/evox/log/recovery.log 2>/dev/null
    dmesg 2>/dev/null > /esp/evox/log/kmsg.txt
    echo "v28 esp harvest $1" > /esp/evox/log/alive.txt
  fi
  if [ "$DIAG_OK" = "1" ]; then
    [ -e /tmp/recovery.log ] && cp /tmp/recovery.log /diag/recovery.log 2>/dev/null
    dmesg 2>/dev/null > /diag/kmsg.txt
    echo "v28 diag harvest $1" > /diag/alive.txt
  fi
  sync
}

CNT=0
[ -e /tmp/.cycles ] && CNT=$(cat /tmp/.cycles 2>/dev/null)
CNT=$((CNT+1))
echo "$CNT" > /tmp/.cycles 2>/dev/null

do_harvest "cycle $CNT"
echo "v28: harvest cycle $CNT esp=$ESP_OK diag=$DIAG_OK" > /dev/kmsg

# --- crashloop timeout: final dump, frozen screen, hold --------------------
if [ "$CNT" -gt 6 ]; then
  echo "========================================" > /dev/kmsg
  echo "CRASHLOOP TIMEOUT after $CNT cycles" > /dev/kmsg
  tail -60 /tmp/recovery.log > /dev/kmsg 2>&1
  do_harvest "final"
  [ "$ESP_OK" = "1" ] && echo "V26-FINAL" > /esp/evox/log/marker.txt
  [ "$DIAG_OK" = "1" ] && echo "V26-FINAL" > /diag/marker.txt
  sync
  echo "DUMP COMPLETE - holding. safe to power off" > /dev/kmsg
  while true; do sleep 3600; done
fi

# --- continuous background harvester -------------------------------------
# the old design harvested once at wrapper start, so kmsg always ended at
# ~2s — before usb enumeration/scsi scans complete. this loop re-copies
# every 5s for the life of the boot. survives exec because it is a forked
# subshell, not part of the exec'd process.
(
  while true; do
    sleep 5
    if ! grep -q " /esp " /proc/mounts 2>/dev/null; then
      mkdir /esp 2>/dev/null
      mount -t vfat -o rw,sync /dev/block/nvme0n1p4 /esp 2>/dev/null
    fi
    if grep -q " /esp " /proc/mounts 2>/dev/null; then
      dmesg 2>/dev/null > /esp/evox/log/kmsg.txt
      [ -e /tmp/recovery.log ] && cp /tmp/recovery.log /esp/evox/log/recovery.log 2>/dev/null
      cat /proc/partitions > /esp/evox/log/partitions.txt 2>/dev/null
      ls /dev/block/ > /esp/evox/log/blockdevs.txt 2>/dev/null
      echo "continuous harvest alive: $(cat /proc/uptime)" > /esp/evox/log/alive.txt
      sync
    fi
  done
) &

exec /system/bin/recovery.real "$@" > /dev/kmsg 2>&1
