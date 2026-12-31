#!/bin/sh
# Coleta dados para o widget org.efraim.sysmontabs.
# Saída em seções simples (marcadores @@CPU, @@RAM, @@GPU, @@GPUMEM) para ser
# parseada pelo Full.qml. Executado pelo DataSource do Plasma (P5Support).

# ---- Seção CPU ----
# Lista os 12 processos com maior uso de CPU: PID, comando, %CPU e RSS (KiB).
echo "@@CPU"
ps -eo pid=,comm=,%cpu=,rss= --sort=-%cpu 2>/dev/null | head -n 12

# ---- Seção RAM ----
# Lista os 12 processos com maior uso de memória: PID, comando, %MEM e RSS.
echo "@@RAM"
ps -eo pid=,comm=,%mem=,rss= --sort=-%mem 2>/dev/null | head -n 12

# ---- Seção GPU ----
# Uma amostra do nvidia-smi pmon: tipo de processo (C/G/C+G), SM, MEM,
# encoder/decoder (ENC/DEC), JPG e OFA por processo.
echo "@@GPU"
if command -v nvidia-smi >/dev/null 2>&1; then
  nvidia-smi pmon -c 1 2>/dev/null || true
fi

# ---- Seção GPUMEM ----
# Consulta a memória dedicada usada por cada processo CUDA/Compute e
# complementa com o nome do executável lido de /proc/<pid>/comm.
# Formato emitido: "pid|nome|memoria_mib".
echo "@@GPUMEM"
if command -v nvidia-smi >/dev/null 2>&1; then
  nvidia-smi --query-compute-apps=pid,used_memory --format=csv,noheader,nounits 2>/dev/null | while IFS=, read -r pid mem; do
    # Remove espaços extras que o nvidia-smi coloca ao redor dos valores.
    pid="$(echo "$pid" | tr -d ' ')"
    mem="$(echo "$mem" | tr -d ' ')"
    # Ignora linhas sem PID.
    [ -n "$pid" ] || continue
    # Obtém o nome do processo (fallback "pid-<pid>" se ele já morreu).
    name="$(cat "/proc/$pid/comm" 2>/dev/null || echo "pid-$pid")"
    echo "$pid|$name|$mem"
  done
fi
