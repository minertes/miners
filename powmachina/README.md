# powmachina: PowMachina (POWM) miner

NVIDIA GPU and CPU miner for [PowMachina](https://powmachina.com) (MachinaHash-G and MachinaHash-C), for **Hive OS** and **Ubuntu**.
Both lanes at once, on the project's free servers or another pool. **Dev fee: 0.5 %** ([how it is taken](#dev-fee-05-)).

| | Download | SHA-256 |
|---|---|---|
| Hive OS, Ubuntu (NVIDIA, CPU) | [powmachina-1.0.8.1.tar.gz](https://github.com/minertes/miners/releases/download/powm-v1.0.8.1/powmachina-1.0.8.1.tar.gz) | `fb4d39009cc45c43501ed776b2120780f86a858279a40033d1833edd842fc9cc` |
| Hive OS (AMD) | [older test build](#amd-cards-test-build-testers-wanted) | |

> **Community miner.** The official PowMachina miner 1.0.8, built from source, with a dev fee added. We tested it on a real card: see [what was tested](#tested).
> Your hashrate and feedback are welcome in the [issues](https://github.com/minertes/miners/issues).

**Contents:** [Speed](#speed) · [Tested](#tested) · [Dev fee](#dev-fee-05-) · [Solo or pool](#solo-or-pool) · [Hive OS](#hive-os) · [Ubuntu](#ubuntu) · [AMD](#amd-cards-test-build-testers-wanted) · [Problems](#problems) · [The coin](#the-coin)

**Still on 1.0.3.1 or older?** Please update: on an RTX 5080 this version is about 1.8 times as fast.

## What you need

- For lane G: an NVIDIA card, RTX 20 series or newer, with 4 GB of memory or more.
- NVIDIA driver 525 or newer, RTX 50xx 570 or newer.
- For lane C: a 64-bit CPU and about 2.5 GB of free memory. It can be turned off.
- Hive OS or Ubuntu 20.04 or newer.
- A PowMachina address (`powm1q...`). Make the wallet with the project's own software and keep the recovery words on paper.

## Speed

| Card | powmachina 1.0.8.1 (this miner) | powmachina 1.0.3.1 (our old version) | |
|---|---|---|---|
| **RTX 5080** | **about 1.68 MH/s, 252 W** | 0.93 MH/s, 257 W | **1.8 times as fast** |

- **The speed is that of the official miner 1.0.8.** The GPU kernels are the same; this package does not claim to be faster.
- Measured with a 250 W power limit, in the miner's own log. At 300 W the same kernels gave 1.79 MH/s on this card.
- The dev fee is not subtracted. With it, 1.68 MH/s are 1.67 MH/s for you.
- Other cards have not been measured with this version. [Tell us](https://github.com/minertes/miners/issues) what yours does.
- The first 1 to 2 minutes show 0: the card builds its dataset and looks for its best settings.

## Tested

| What | Card | Result |
|---|---|---|
| This package with its Hive OS scripts on Ubuntu, PowMachina mainnet, project's server | RTX 5080 | about 1.68 MH/s, shares accepted, **0 rejected** |
| GPU kernels against the project's reference code | RTX 5080 | 500 of 500 test vectors and 12 epochs match |
| Dev fee on a local test server | CPU | began and ended as stated, no share lost |

Not tested yet: this version on a Hive OS rig, other cards, drivers older than 610, solo mining with this package.
Every card is checked against the reference code before it mines, so a card that computes wrong does not start.

## Dev fee: 0.5 %

- The miner works **30 seconds of every 100 minutes** for the developer, the rest for you. GPU and CPU alike.
- It starts at a random point of the first 100 minutes. In those 30 seconds the shares are credited to the developer.
- The log says so at the start and every time: `miner fee 0.5%: 30s of every 1h40m0s`, `miner fee: mining for the package author for 30s`, `miner fee: done, back to your address`.
- If the developer's work cannot be fetched, the miner keeps working for you.
- It is separate from the 5 % dev fee of the PowMachina chain, which is part of the consensus rules and the same in every miner.

Dev fee address: `powm1q3f0gw66n9mlp9m6cvl0f65j6gmeu5ctwvxvgh0xxrxdkukdajezqjlvnct`

## Solo or pool

| | Project's servers or a pool | Solo |
|---|---|---|
| Node | none needed | your own `powmachinad` with its RPC on |
| You are paid | for your shares, by the chain itself on the project's servers | for the work you submit yourself |
| Fees | dev fee 0.5 %; the project's servers are free | dev fee 0.5 % |
| Where | Hive OS, Ubuntu | Ubuntu, `--node` instead of `--pool` |

The project's servers are `stratum-1.powmachina.com:7699` and `stratum-2.powmachina.com:7699`.
On Hive OS they back each other up: set one, and the other is used when it is lost for about a minute.

## Hive OS

1. **Wallet:** add your `powm1q...` address. If the coin is not in the list, type `POWM`.
2. **Flight sheet:** pool *Configure in miner*, miner **Custom**, then *Setup Miner Config*:

| Field | Value |
|---|---|
| Installation URL | `https://github.com/minertes/miners/releases/download/powm-v1.0.8.1/powmachina-1.0.8.1.tar.gz` |
| Hash algorithm | leave it as it is |
| Wallet and worker template | `%WAL%.%WORKER_NAME%` |
| Pool URL | `stratum+tcp://stratum-2.powmachina.com:7699`, or several addresses separated by spaces |
| Pass | empty |
| Extra config arguments (optional) | `--cpu=false` (GPUs only) `--threads 8` (CPU threads) `--gpu-devices 0,2` |

3. **Apply** it to the rig.

A good start looks like this:

```
GPU 0: epoch 1 DAG built and verified against the reference in 50.293s (grid 84×512, 10 per thread)
speed GPU0 1.68 MH/s | accepted 12, rejected 0, blocks 0, stale 0
```

Log: `/var/log/miner/custom/powmachina.log`. With GPUs mining, Hive OS shows the GPU speeds only; the CPU speed is in the `speed` lines of the log.

## Ubuntu

The same package runs from a terminal:

```
wget https://github.com/minertes/miners/releases/download/powm-v1.0.8.1/powmachina-1.0.8.1.tar.gz
tar xzf powmachina-1.0.8.1.tar.gz
cd powmachina
sha256sum -c SHA256SUMS
```

Put your own address in the first line. One miner runs all cards and the CPU; add `--cpu=false` for the cards only:

```
ADDRESS=powm1q_your_address
./powmachina-miner --pool stratum+tcp://stratum-2.powmachina.com:7699 --address $ADDRESS --worker pc1 --cuda-lib $PWD/libpowm-cuda.so
```

Stop it with Ctrl+C. Started this way, nothing restarts the miner, changes the server or watches the temperature.

## AMD cards: test build, testers wanted

**This build has never run on a real AMD card, and it has the older, slower GPU kernels.** It is meant for Radeon RX 5000, 6000, 7000 and 9000;
RX 400/500 and Vega are not supported. The flight sheet is the same as above, except for two fields:

| Field | Value |
|---|---|
| Installation URL | `https://github.com/minertes/miners/releases/download/powm-amd-v1.0.3.1-test/powmachina-amd-1.0.3.1.tar.gz` |
| Extra config arguments | `--cpu=false` |

The download is 150 MB (the AMD HIP runtime is included). Dev fee of this older build: 0.25 %.
SHA-256: `edd2706cae79920c9ef1dea45eaea5e902a72f233618bfe07da57bf7bfbc9299`

After about 3 minutes, please [open an issue](https://github.com/minertes/miners/issues) with your card, the Hive OS version and the output of
`tail -n 60 /var/log/miner/custom/powmachina-amd.log`. The log contains your public mining address; remove it if you prefer.
Details and source: [release page](https://github.com/minertes/miners/releases/tag/powm-amd-v1.0.3.1-test).

## Problems

| You see | What to do |
|---|---|
| `speed GPU0 0 H/s` at the start | Normal for 1 to 2 minutes. |
| `the generic kernel mines, it is slower` | The driver refused the fast kernel. Update the NVIDIA driver, and [tell us](https://github.com/minertes/miners/issues) the driver version and the card. |
| `this build carries the kernels of epochs 0-25 only` | From about the middle of June 2027. Update the miner. |
| `no GPU plugin found` or `no supported card found` | Update the NVIDIA driver, and check that `nvidia-smi` lists the card. On Ubuntu, check the `--cuda-lib` path. |
| `the DAG does not fit in VRAM` | The card has too little free memory, or another miner still runs on it. |
| `only ... MiB of memory available: CPU lane off` | Less than 4 GB of memory is free. The GPUs mine alone. |
| `ERROR: wallet must be a PowMachina address` | The wallet must be your `powm1q...` address. |
| `ERROR: checksum mismatch` | The download is damaged. Install the package again. |

Anything else: [open an issue](https://github.com/minertes/miners/issues) with the last 30 lines of the log. **Never post or enter recovery words, a password or a key.**
Mining needs only your public address.

## The coin

| | |
|---|---|
| Proof of work | two lanes with their own difficulty: MachinaHash-G (GPU, BLAKE3 and a 1 GB dataset that grows) and MachinaHash-C (CPU, RandomX v2) |
| Block time | 30 seconds, 60 seconds for each lane |
| Block reward | 10 POWM, 5 % of it to the project's dev fee until block 2,100,000 (about 2 years) |
| Spendable after | 400 blocks, about 3 hours and 20 minutes |
| Halving | every 4,200,000 blocks, about 4 years, down to 0.24975 POWM per block; no fixed cap |
| Links | [Website](https://powmachina.com) · [Explorer](https://powmachina.com/explorer/) · [Source](https://github.com/powmachina/powmachina) |

## Source and license

The fee patch, the Hive OS scripts and the build steps are in [`source/`](source/). The miner itself can be rebuilt byte for byte.
To build without the fee, skip the patch. PowMachina is under the BSD 3-Clause license; its license files are in the package.
Not made or endorsed by the PowMachina project.

## Changelog

- **1.0.8.1:** official miner 1.0.8 (commit `8b29a060`) with the fast GPU kernels, about 1.8 times as fast on an RTX 5080. Dev fee 0.5 % instead of 0.25 %. All rigs should update.
- **1.0.3.1:** official miner 1.0.3.
- **1.0.2.5:** source of the fee and build steps published.
- **1.0.2.4:** first public release.
