#!/system/bin/sh
# foxlog.sh v6 — power-cut-proof logging for the recovery session.
# Fixes: Android ueventd creates block nodes under /dev/block/, and
# /dev/kmsg is the correct multi-reader kernel log source.

echo "foxlog: v6 service started" > /dev/kmsg

# probe both possible locations — use whichever exists
META=""
USER=""
i=0
while [ -z "$META" ] && [ $i -lt 150 ]; do
  [ -b /dev/block/nvme0n1p10 ] && META=/dev/block/nvme0n1p10
  [ -b /dev/nvme0n1p10 ] && META=/dev/nvme0n1p10
  [ -b /dev/block/nvme0n1p11 ] && USER=/dev/block/nvme0n1p11
  [ -b /dev/nvme0n1p11 ] && USER=/dev/nvme0n1p11
  [ -z "$META" ] && sleep 0.2
  i=$((i+1))
done
if [ -z "$META" ]; then
  echo "foxlog: FATAL no metadata node after 30s" > /dev/kmsg
  exit 1
fi
echo "foxlog: nodes present meta=$META user=$USER" > /dev/kmsg

# proof-of-life marker — first write to the metadata partition
echo "FOXLOG-ALIVE-v6" > "$META"
echo "foxlog: marker written" > /dev/kmsg

# kmsg stream — /dev/kmsg is multi-reader safe (unlike /proc/kmsg).
# Infinite source, sequential writes; power cut loses almost nothing.
cat /dev/kmsg > "$META" 2>/dev/null &

# TWRP recovery.log stream into userdata partition
if [ -n "$USER" ]; then
  ( i=0
    while [ ! -e /tmp/recovery.log ] && [ $i -lt 600 ]; do sleep 0.5; i=$((i+1)); done
    if [ -e /tmp/recovery.log ]; then
      echo "foxlog: recovery.log appeared, streaming" > /dev/kmsg
      cat /tmp/recovery.log > "$USER" 2>/dev/null &
      while true; do
        sleep 5
        tail -c 65536 /tmp/recovery.log 2>/dev/null | tail -c 60000 > /tmp/.rl.tail
        # re-append incrementally: simplest robust approach is periodic full rewrite
        cat /tmp/recovery.log > "$USER" 2>/dev/null
      done
    fi
  ) &
fi

# stay alive as the service process
while true; do sleep 3600; done
