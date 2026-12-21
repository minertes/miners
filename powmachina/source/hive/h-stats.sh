#!/usr/bin/env bash
# Sourced by the Hive agent: must set $khs and $stats.
# Reads the last speed line, printed every 30 s, e.g.
#   2026/12/21 09:01:00 speed CPU 8.14 kH/s, GPU0 902.10 kH/s, GPU1 1.10 MH/s | accepted 12, rejected 0, blocks 1
. "$(dirname "${BASH_SOURCE[0]}")/h-manifest.conf"

LOG="$CUSTOM_LOG_BASENAME.log"
khs=0
stats=""
line=""
if [[ -f "$LOG" ]] && (( $(date +%s) - $(stat -c %Y "$LOG") < 90 )); then
    # only lines of the current run
    line=$(tail -n 400 "$LOG" | awk '/ PowMachina miner /{l=""} / speed .* \| accepted /{l=$0} END{print l}')
fi

if [[ -n "$line" ]]; then
    # one "index khs" pair per device, the CPU has index -1
    devs=$(grep -oE '(CPU|GPU[0-9]+) [0-9.]+ (H|kH|MH)/s' <<< "$line" | awk '{
        i = ($1 == "CPU") ? -1 : substr($1, 4)
        m = ($3 == "MH/s") ? 1000 : ($3 == "kH/s") ? 1 : 0.001
        printf "%d %.3f\n", i, $2 * m }')
    cpu=$(awk '$1 == -1 {print $2}' <<< "$devs"); cpu=${cpu:-0}
    gpus=$(awk '$1 >= 0' <<< "$devs")
    acc=$(grep -oE 'accepted [0-9]+' <<< "$line" | tr -dc '0-9')
    rej=$(grep -oE 'rejected [0-9]+' <<< "$line" | tr -dc '0-9')

    pid=$(pgrep -f -- '^\./powmachina-miner --pool' | head -1)
    uptime=0
    [[ -n "$pid" ]] && uptime=$(ps -o etimes= -p "$pid" | tr -d ' ')

    if [[ -n "$gpus" ]]; then
        # GPU indexes follow the PCI bus order, like nvidia-smi
        smi=$(nvidia-smi --query-gpu=pci.bus,temperature.gpu,fan.speed --format=csv,noheader,nounits 2>/dev/null)
        hs=(); bus=(); temp=(); fan=()
        while read -r i h; do
            IFS=', ' read -r b t f <<< "$(sed -n "$((i + 1))p" <<< "$smi")"
            hs+=("$h")
            [[ "$b" =~ ^0x[0-9a-fA-F]+$ ]] && bus+=("$((b))") || bus+=(null)
            [[ "$t" =~ ^[0-9]+$ ]] && temp+=("$t") || temp+=(0)
            [[ "$f" =~ ^[0-9]+$ ]] && fan+=("$f") || fan+=(0)
        done <<< "$gpus"
        khs=$(awk '{s += $2} END{printf "%.3f", s}' <<< "$gpus")
        algo=machinahash-g
    else
        hs=("$cpu"); bus=(null); temp=(0); fan=(0)
        khs=$cpu
        algo=machinahash-c
    fi
    arr() { printf '%s\n' "$@" | jq -cs '.'; }
    stats=$(jq -nc \
        --argjson hs "$(arr "${hs[@]}")" --argjson bus "$(arr "${bus[@]}")" \
        --argjson temp "$(arr "${temp[@]}")" --argjson fan "$(arr "${fan[@]}")" \
        --argjson up "${uptime:-0}" --arg ver "$CUSTOM_VERSION" --arg algo "$algo" \
        --argjson acc "${acc:-0}" --argjson rej "${rej:-0}" \
        '{hs: $hs, hs_units: "khs", temp: $temp, fan: $fan, bus_numbers: $bus,
          uptime: $up, ver: $ver, algo: $algo, ar: [$acc, $rej]}')
    # The CPU speed of a mixed rig is not sent: it is another algorithm, and Hive would show it on the first card.
fi

[[ -z "$stats" ]] && stats='{"hs":[],"hs_units":"khs","temp":[],"fan":[],"uptime":0,"ar":[0,0]}'
