#!/usr/bin/env bash
# Builds the miner config from the flight sheet.
#   Wallet template : %WAL%  or  %WAL%.%WORKER_NAME%   (powm1q... = mainnet, tpowm1q... = testnet)
#   Pool URL        : stratum+tcp://host:port or stratum+ssl://host:port; more than one, separated by
#                     spaces or commas = backup pools. A public PowMachina server on its own gets the
#                     other public one as its backup.
#   Extra config    : extra miner arguments, e.g. --cpu=false  or  --threads 8
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1
. ./h-manifest.conf

rm -f "$CUSTOM_CONFIG_FILENAME"

tpl="${CUSTOM_TEMPLATE:-}"
read -ra urls <<< "$(tr ',\r\n\t' '    ' <<< "${CUSTOM_URL:-}")"

addr="${tpl%%.*}"
worker="${WORKER_NAME:-rig}"
[[ "$tpl" == *.* ]] && worker="${tpl#*.}"
worker="${worker//[^A-Za-z0-9_-]/_}"
worker="${worker:0:32}"

if [[ "$addr" =~ ^powm1q[02-9ac-hj-np-z]{58}$ ]]; then
    net=mainnet
elif [[ "$addr" =~ ^tpowm1q[02-9ac-hj-np-z]{58}$ ]]; then
    net=testnet
else
    echo "ERROR: wallet must be a PowMachina address (powm1q...), got: '$addr'" >&2
    exit 1
fi

(( ${#urls[@]} )) || urls=("")
pools=()
for url in "${urls[@]}"; do
    [[ "$url" == *://* ]] || url="stratum+tcp://$url"
    if [[ ! "$url" =~ ^stratum\+(tcp|ssl)://[A-Za-z0-9.-]+:[0-9]{1,5}$ ]]; then
        echo "ERROR: pool URL must be stratum+tcp://host:port or stratum+ssl://host:port, got: '$url'" >&2
        exit 1
    fi
    pools+=("$url")
done
if (( ${#pools[@]} == 1 )); then
    case "${pools[0]}" in
        stratum+tcp://stratum-1.powmachina.com:7699) pools+=(stratum+tcp://stratum-2.powmachina.com:7699) ;;
        stratum+tcp://stratum-2.powmachina.com:7699) pools+=(stratum+tcp://stratum-1.powmachina.com:7699) ;;
    esac
fi

mkdir -p "$(dirname "$CUSTOM_CONFIG_FILENAME")"
{
    printf 'NET=%q\n' "$net"
    printf 'ADDR=%q\n' "$addr"
    printf 'WORKER=%q\n' "$worker"
    printf 'POOLS=('; printf ' %q' "${pools[@]}"; printf ' )\n'
    printf 'EXTRA_ARGS=%q\n' "${CUSTOM_USER_CONFIG:-}"
} > "$CUSTOM_CONFIG_FILENAME"
echo "config written: $net, ${pools[*]}, worker $worker"
