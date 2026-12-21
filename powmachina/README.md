# PowMachina (POWM) miner for Hive OS

[All miners](../README.md) · [Releases](https://github.com/minertes/miners/releases) · [Report a problem](https://github.com/minertes/miners/issues)

**powmachina** mines POWM on NVIDIA GPUs (MachinaHash-G) and the CPU (MachinaHash-C) at once. Dev fee: **0.25 %**.
Fee source and a repeatable build included.

Download: [**powmachina-1.0.3.1.tar.gz**](https://github.com/minertes/miners/releases/download/powm-v1.0.3.1/powmachina-1.0.3.1.tar.gz)

Unofficial Hive OS package of the [PowMachina](https://github.com/powmachina/powmachina) miner 1.0.3
(commit `f1478729`), built from source on Ubuntu 20.04 (glibc 2.31). It mines both lanes at once:
**lane G on NVIDIA GPUs** and **lane C on the CPU** (RandomX v2). The only change to the miner is the
dev fee below; the speed is that of the official miner.

- **0.25 % dev fee, no pool fee** on the official PowMachina servers.
- **Backup pool:** if the server is lost for about a minute, the miner moves to the other official one.
- **Older drivers work:** NVIDIA driver 525 or newer (RTX 50 series: 570 or newer).
- **Every card is checked** against the reference code before it mines
  (`DAG built and verified against the reference`).

| GPU (stock clocks) | Hashrate |
|---|---|
| RTX 5080 (Hive OS, 257 W) | ~929 kH/s |
| RTX 3070 (Hive OS, 170 W) | ~402 kH/s |

NVIDIA RTX 20 series or newer, 4 GB of VRAM or more. The CPU lane needs about 2.5 GB of free RAM.
AMD GPUs are not supported.

## Quick start: Hive OS

1. **Wallet** → Add wallet: coin `POWM` (type it if Hive OS does not list it), address = your
   PowMachina address `powm1q...`.
2. **Flight Sheet**: coin `POWM`, that wallet, pool *Configure in miner*, miner **Custom** → Setup Miner Config:

   | Field | Value |
   |---|---|
   | Installation URL | `https://github.com/minertes/miners/releases/download/powm-v1.0.3.1/powmachina-1.0.3.1.tar.gz` |
   | Hash algorithm | leave as it is |
   | Wallet and worker template | `%WAL%.%WORKER_NAME%` |
   | Pool URL | `stratum+tcp://stratum-2.powmachina.com:7699` |
   | Extra config arguments | optional: `--cpu=false` (GPUs only), `--threads 8` (CPU threads) |

   For another pool put its address in **Pool URL**; several addresses separated by spaces are backups.
3. Apply the Flight Sheet. Log: `tail -n 40 /var/log/miner/custom/powmachina.log`

With GPUs mining, Hive OS shows the GPU speeds only; the CPU speed is in the `speed` lines of the log.

## Dev fee: 0.25 %, disclosed

The miner spends **15 seconds of every 100 minutes** logged in to the same pool with the developer
address, starting at a random point of the cycle. It is printed at start (`miner fee 0.25%`) and at every
switch (`miner fee: mining for the package author for 15s`, `miner fee: done, back to your address`).
This is separate from the 5 % dev fee of the PowMachina chain itself, which is part of the consensus
rules and the same in every miner.

Dev fee address: `powm1q3f0gw66n9mlp9m6cvl0f65j6gmeu5ctwvxvgh0xxrxdkukdajezqjlvnct`

## Source

The fee patch, the Hive OS scripts and the build steps are in [`source/`](source/).
The build is repeatable: with the listed tools you get the same `powmachina-miner` file, byte for byte.
To build without the fee, skip the patch.

## Verify your download

| File | SHA-256 |
|---|---|
| `powmachina-1.0.3.1.tar.gz` | `14cac076309e357c406945995f5f36e48fba04d699395e3bd7317731aff95916` |

```
sha256sum powmachina-1.0.3.1.tar.gz
```

## Changelog

**powmachina 1.0.3.1**
- PowMachina miner 1.0.3 (commit `f1478729`). Upstream changed only solo mining against your own node: the miner
  keeps working while the body of a new block is on its way. The mining code and the speed are the same.
- Rigs on a pool do not need to update; 1.0.2.x keeps working, but servers on 1.0.3 show it an update notice.

**powmachina 1.0.2.5**
- The source of the fee and the build steps are published, and the miner is built from exactly that source.
  Nothing else changed; rigs on 1.0.2.4 do not need to update.

**powmachina 1.0.2.4**
- First public release: PowMachina miner 1.0.2 (commit `d228f6a4`) for Hive OS, GPU and CPU lanes, backup pool,
  0.25 % dev fee.

## License

PowMachina is licensed under the BSD 3-Clause license; the license files (PowMachina and RandomX) ship in
the package.
