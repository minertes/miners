#!/usr/bin/env bash
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1
. ./h-manifest.conf

LOG="$CUSTOM_LOG_BASENAME.log"
mkdir -p "$(dirname "$LOG")"
say() { echo "$*" | tee -a "$LOG"; }

# refuse to run files that do not match the published checksums
if ! sha256sum -c --status SHA256SUMS; then
    say "ERROR: checksum mismatch, refusing to start"
    exit 1
fi

[[ -f "$CUSTOM_CONFIG_FILENAME" ]] || ./h-config.sh || exit 1
. "$CUSTOM_CONFIG_FILENAME"
[[ -n "${POOLS[0]}" && -n "$ADDR" ]] || { say "ERROR: no pool or wallet configured"; exit 1; }

exec 9>"${LOCK_FILE:-/run/powmachina.lock}"
# a miner that was just stopped may hold the lock until its next line of output
flock -w 40 9 || { echo "powmachina is already running"; exit 1; }

# keep one old log
if [[ -f "$LOG" ]] && (( $(stat -c %s "$LOG") > 20000000 )); then mv -f "$LOG" "$LOG.1"; fi

args=(--address "$ADDR" --worker "$WORKER" --cuda-lib "$PWD/libpowm-cuda.so")
[[ "$NET" == testnet ]] && args+=(--testnet)

# the finality key lives outside the package directory, so it survives package updates
keydir="${KEY_DIR:-/root/.powmachina-miner}/$NET"
if mkdir -p "$keydir" && chmod 700 "$keydir"; then args+=(--finality-key "$keydir/finality.key"); fi

# lane C (CPU) needs about 2.5 GiB; without room for it only the GPUs mine
read -ra extra <<< "$EXTRA_ARGS"
free_mb=$(awk '/^MemAvailable:/{print int($2/1024)}' /proc/meminfo)
if (( free_mb < 4000 )); then
    say "only $free_mb MiB of memory available: CPU lane off"
    args+=(--cpu=false)
elif (( free_mb > 6000 )) && [[ " $EXTRA_ARGS " != *" --cpu=false "* && " $EXTRA_ARGS " != *" -cpu=false "* ]]; then
    want=$(( 1280 + 64 * $(nproc) )); (( want > 2560 )) && want=2560
    have=$(cat /proc/sys/vm/nr_hugepages 2>/dev/null || echo 0)
    (( have < want )) && sysctl -qw vm.nr_hugepages="$want" 2>/dev/null
fi

if command -v nvidia-smi >/dev/null; then
    say "NVIDIA driver $(nvidia-smi --query-gpu=driver_version --format=csv,noheader 2>/dev/null | head -1)"
fi

export CUDA_DEVICE_ORDER=PCI_BUS_ID

reachable() {  # host:port of a pool URL answers
    local hp="${1#*://}"
    timeout 6 bash -c 'exec 3<>"/dev/tcp/$0/$1"' "${hp%:*}" "${hp##*:}" 2>/dev/null
}

pid=""
trap '[[ -n "$pid" ]] && kill "$pid" 2>/dev/null' EXIT
trap 'exit 143' TERM INT HUP

cur=0
while true; do
    pool="${POOLS[cur]}"
    say "pool $((cur + 1)) of ${#POOLS[@]}: $pool"
    # arguments from the flight sheet come last, so they win
    exec 3< <(exec ./powmachina-miner --pool "$pool" "${args[@]}" "${extra[@]}" 2>&1)
    pid=$!
    fails=0; since=$SECONDS; drops=(); next=-1
    while IFS= read -r -u 3 line; do
        printf '%s\n' "$line" | tee -a "$LOG"
        case "$line" in
            *"stratum: connected"*) fails=0 ;;
            *"stratum: "*"reconnecting in"*)
                (( fails++ == 0 )) && since=$SECONDS
                # lost connections of the last 10 minutes
                recent=("$SECONDS"); for t in "${drops[@]}"; do (( SECONDS - t < 600 )) && recent+=("$t"); done
                drops=("${recent[@]}")
                # no connection for 45 s, or one that keeps dropping: go to a backup that answers
                if (( ${#POOLS[@]} > 1 )) && { (( fails >= 4 && SECONDS - since >= 45 )) || (( ${#drops[@]} >= 10 )); }; then
                    for (( k = 1; k < ${#POOLS[@]}; k++ )); do
                        n=$(( (cur + k) % ${#POOLS[@]} ))
                        if reachable "${POOLS[n]}"; then next=$n; break; fi
                    done
                    if (( next >= 0 )); then
                        say "pool lost, switching to ${POOLS[next]}"
                        kill "$pid" 2>/dev/null
                        break
                    fi
                    say "pool lost and no backup pool answers, still trying"
                fi ;;
        esac
    done
    # let the old miner finish and free the cards before the next one starts
    for _ in {1..20}; do kill -0 "$pid" 2>/dev/null || break; sleep 0.5; done
    kill -9 "$pid" 2>/dev/null
    exec 3<&-
    pid=""
    (( next >= 0 )) || { say "miner stopped"; exit 1; }
    cur=$next
done
