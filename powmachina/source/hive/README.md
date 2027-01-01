# PowMachina (POWM) miner for HiveOS

PowMachina miner v1.0.8, built from the upstream source
(github.com/powmachina/powmachina, commit 8b29a0609f750e429fd3f45179e505cdc8af4c5c).
This is an unofficial package. The source of the change and the build steps:
https://github.com/minertes/miners/tree/main/powmachina/source

**Miner fee: 0.5 %.** For 30 seconds out of every 100 minutes the miner works for the author of this package.
Every such slice is written to the log (`miner fee: ...`). The fee is the only change to the miner.
It is separate from the 5 % dev fee of the chain, which is part of the consensus rules and the same in every miner.

- Lane G: NVIDIA GPUs, RTX 20 series and newer. 4 GB of video memory or more is recommended.
- Lane C: CPU (RandomX v2). On by default, needs about 2.5 GB of free memory.
- AMD GPUs are not included.
- Built with CUDA 12.9: NVIDIA driver 525 or newer, RTX 50 series 570 or newer. HiveOS on Ubuntu 20.04 or newer.

## Flight sheet

| Field | Value |
|---|---|
| Miner | Custom |
| Installation URL | the link to this package |
| Hash algorithm | leave empty |
| Wallet and worker template | `%WAL%.%WORKER_NAME%` |
| Pool URL | `stratum+tcp://stratum-2.powmachina.com:7699` |
| Extra config arguments | empty, or e.g. `--cpu=false` (GPU only), `--threads 8` |

## Backup pool

The public servers `stratum-1` and `stratum-2` back each other up: set one, and the other is used when it is lost
for about a minute. For other pools write several URLs in the Pool URL field, separated by spaces or commas.

A `powm1q...` address mines mainnet, a `tpowm1q...` address mines testnet.

Log: `/var/log/miner/custom/powmachina.log`

In the log, `DAG built and verified against the reference` means the card passed the built-in check.

With GPUs mining, HiveOS shows the GPU speeds only; the CPU speed is in the log, in the `speed` lines.

Measured: RTX 5080 about 1.7 MH/s at 250 W. See the guide on GitHub for other cards.
