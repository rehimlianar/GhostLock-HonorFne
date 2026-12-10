#!/bin/bash
# Modulsuz RMO-NX1 — W1 + W2, modul/KernelSU YOK.
set -e
DEV=${1:-$ANDROID_SERIAL}
[ -z "$DEV" ] && { echo "usage: $0 <serial> [KPHYS]"; exit 1; }
KPHYS=${2:-}
GHOSTLOCK=${GHOSTLOCK:-./ghostlock}

echo "[*] pre-flight"
adb -s "$DEV" shell 'uname -r; id; getenforce'

echo "[*] push + run"
adb -s "$DEV" push "$GHOSTLOCK" /data/local/tmp/ghostlock
adb -s "$DEV" shell chmod 755 /data/local/tmp/ghostlock

if [ -n "$KPHYS" ]; then
  echo "[*] KPHYS=$KPHYS override"
  adb -s "$DEV" shell "cd /data/local/tmp && KPHYS=$KPHYS ./ghostlock 2>&1" || true
else
  adb -s "$DEV" shell "cd /data/local/tmp && ./ghostlock 2>&1" || true
fi

echo "[*] post-check"
adb -s "$DEV" shell 'id; getenforce' 2>/dev/null || \
  echo "[!] device unreachable — PANIC. Fallback: $0 $DEV 0x100000000"
