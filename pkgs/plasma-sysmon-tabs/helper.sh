#!/bin/sh
# Coleta dados para o widget org.efraim.sysmontabs.
# Saída em seções simples para ser parseada pelo QML.

echo "@@CPU"
ps -eo pid=,comm=,%cpu=,rss= --sort=-%cpu 2>/dev/null | head -n 12

echo "@@RAM"
ps -eo pid=,comm=,%mem=,rss= --sort=-%mem 2>/dev/null | head -n 12

echo "@@GPU"
if command -v nvidia-smi >/dev/null 2>&1; then
  nvidia-smi pmon -c 1 2>/dev/null || true
fi

echo "@@GPUMEM"
if command -v nvidia-smi >/dev/null 2>&1; then
  nvidia-smi --query-compute-apps=pid,used_memory --format=csv,noheader,nounits 2>/dev/null | while IFS=, read -r pid mem; do
    pid="$(echo "$pid" | tr -d ' ')"
    mem="$(echo "$mem" | tr -d ' ')"
    [ -n "$pid" ] || continue
    name="$(cat "/proc/$pid/comm" 2>/dev/null || echo "pid-$pid")"
    echo "$pid|$name|$mem"
  done
fi
