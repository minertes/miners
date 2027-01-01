# athominer: Atho (ATHO) GPU miner

NVIDIA GPU miner for [Atho](https://atho.io) (SHA3-384) with its own node, for **Hive OS** and **Windows 10/11**. **Dev fee: 5 %** ([how it is taken](#dev-fee-5-)).

> **Tested on RTX 5080 only.** Version 1.0.1.1 has mined on mainnet on a real Hive OS rig and found a block on our own PC, both with RTX 5080. It has not run on other GPU models yet; every GPU is checked against the CPU at start.
> Please [report](https://github.com/minertes/miners/issues) what works and what does not.

| | Download | SHA-256 |
|---|---|---|
| Hive OS | [athominer-1.0.1.1.tar.gz](https://github.com/minertes/miners/releases/download/atho-v1.0.1.1/athominer-1.0.1.1.tar.gz) | `cae2460aef69da9bc162d4d07ffee598ea8d204a8075153f9acc28e42f6b68ee` |
| Windows | [athominer-1.0.1.1-windows.zip](https://github.com/minertes/miners/releases/download/atho-v1.0.1.1/athominer-1.0.1.1-windows.zip) | `79dd87366da37c492f316b6de8eb752ae2908d732894352ee95c6ad52761b4e1` |

- GPUs: the package contains code for GTX 10xx, RTX 20xx, 30xx, 40xx and 50xx. Only RTX 5080 has been tested.
- Driver: 525 or newer on Hive OS, 528 or newer on Windows. RTX 50xx needs 570 / 572 or newer.
- About 500 MB of free disk space. No port has to be opened.
- Solo mining only: there is no public Atho pool, and the public servers give no mining work. The package runs the Atho node on your own machine.

## First start: please wait for the node

**The GPUs stay idle at 0 MH/s until the node has downloaded the chain. This is normal, not an error.**

- In our tests on 28 Dec 2026 (about 3,500 blocks) this took **1 to 3 minutes**. It can take longer on a slow connection or disk, and as the chain grows.
- The log (Hive OS) or the window (Windows) shows the progress: `node syncing: height 1675, 3 peers`, or `Node height: 1675, 3 peers`.
- Mining starts by itself. On Hive OS the log then says `node synced`; on both systems the first `hashrate total=` line follows a little later.
- The chain is kept on disk, so later starts only fetch the missing blocks. A newly rented or reinstalled rig starts from zero again.
- If the height does not rise for 10 minutes, check the internet connection and [tell us](https://github.com/minertes/miners/issues).

## Speed

One RTX 5080 at stock settings, same card, 12 seconds each:

| | Speed | Power | |
|---|---|---|---|
| OpenCL kernel of Atho Core v1.0.1 (official) | 713 MH/s | about 218 W | 3.3 MH/s per W |
| CUDA kernel of athominer | **3,393 MH/s** | about 250 W | 13.6 MH/s per W |

That is about 4.8 times the official kernel. How it was measured: the official kernel ran in our own test program, on Windows, with the batch size of
the official miner. We did not run the complete official miner, so its speed on your machine may differ. In longer or complete runs athominer showed:

| Package | Speed per RTX 5080 |
|---|---|
| Hive OS package on a rented Hive OS rig, mainnet, 60 C, 256 W | about 3,350 MH/s |
| Hive OS package on our own PC, mainnet, 11 minutes | about 3,200 MH/s |
| Windows package, 12 seconds | about 3,000 MH/s |

The dev fee is not subtracted from any of these numbers. Other cards have not been measured.

**Why it is faster:** the fixed part of the block header is computed once per block template, so each attempt needs one Keccak permutation instead of four,
and the GPU gets larger batches. The proof of work and the network rules are unchanged.

## Dev fee: 5 %

- In every 60 minutes the miner works **57 minutes for you and 3 minutes for the developer** (180 of 3,600 seconds). Nothing else is deducted.
- During those 3 minutes all your GPUs mine to the dev fee address. **If a block is found in that time, the whole block reward (8 ATHO now) goes to the developer.**
  If none is found, the developer gets nothing.
- A block found in the other 57 minutes is **yours in full**, including the transaction fees in it.
- Solo mining is luck. Over a long time the fee averages 5 % of the blocks; on a single day it can be more or less.
- The 3 minutes start at a random point of the hour, chosen each time the miner starts. The rate is the same for everyone and cannot be changed or switched off.
- You can follow it in the log:

```
dev fee 5%: address A29ACDYNXH2CfqEu2GARyusNfYNzWPzxfr3Q5Q8a9dJ8g6e8reUXp
mining for you for the next 1420 s
mining for the developer (dev fee) for the next 180 s
block_mined ... for=you
block_mined ... for=developer
```

Dev fee address: `A29ACDYNXH2CfqEu2GARyusNfYNzWPzxfr3Q5Q8a9dJ8g6e8reUXp`

## Hive OS

1. Wallet: add your Atho **mainnet** address (`A...`).
2. Flight sheet: pool *Configure in miner*, miner **Custom**, then:

| Field | Value |
|---|---|
| Installation URL | `https://github.com/minertes/miners/releases/download/atho-v1.0.1.1/athominer-1.0.1.1.tar.gz` |
| Wallet and worker template | `%WAL%` |
| Pool URL | `local` |
| Extra config arguments (optional) | `--devices 0,2` |

3. Apply it. [Wait for the node](#first-start-please-wait-for-the-node) (1 to 3 minutes, 0 MH/s until then), then the log shows `node synced` and mining starts.

Log: `/var/log/miner/custom/athominer.log`. Accepted shares in Hive OS = blocks found for you.

### Hive OS shows no hashrate (n/a)?

If the log shows `hashrate total=` lines but the Hive OS page still says **n/a** after 2 to 3 minutes, run this once in Hive Shell and reload the page after 2 to 3 minutes:

```
miner restart
```

We saw this on a freshly started rented rig: Hive OS had started the miner before its own folder `/run/hive` existed, so it did not notice that the miner was running
(the log then begins with `cannot touch '/run/hive/MINER_RUN'`). Mining itself is not affected, and blocks found in the meantime are yours. The chain stays on disk, so the restart is quick.

## Windows

1. Extract the zip, double-click `START.bat` and paste your address once.
2. The node starts in the background and mining starts in the same window when the chain is there ([1 to 3 minutes](#first-start-please-wait-for-the-node)). Ctrl+C stops both.
3. `config.txt` selects the GPUs and has a heat guard: mining stops when a GPU stays above 80 C.

Windows Defender may flag any miner as "CoinMiner" and remove files. `START.bat` checks every file against `SHA256SUMS` before it starts.

## What to expect

A block pays 8 ATHO straight to your address and can be spent after 200 blocks, about 2 hours. How often you find one depends only on your share of the
network's hashrate: a small rig can wait for hours or longer. ATHO is a new coin; we know of no exchange that lists it.

**Never enter recovery words, a password or a private key anywhere.** Mining needs only your public address.

## Source

Based on [Atho-Labs/Atho-Core](https://github.com/Atho-Labs/Atho-Core) v1.0.1, commit `4983bd4`, Apache-2.0, built from source. The node and `atho-cli` are unchanged.
The changed files are listed in `NOTICE` in the package. Not made or endorsed by the Atho project.

## Changelog

- **1.0.1.1** (28 Dec 2026): first release for Hive OS and Windows.
