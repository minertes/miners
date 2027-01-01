# imnminer: Internet Money (IMN) GPU miner

NVIDIA GPU miner for [Internet Money](https://internetmoneynetwork.org) (FishHash), for **Hive OS**, **Ubuntu** and **Windows 10/11**.
**Solo** with its own node, or on a **pool**. **Dev fee: 2 %** ([how it is taken](#dev-fee-2-)).

| | Download | SHA-256 |
|---|---|---|
| Hive OS, Ubuntu | [imnminer-1.1.0.2.tar.gz](https://github.com/minertes/miners/releases/download/imn-v1.1.0.2/imnminer-1.1.0.2.tar.gz) | `2961503d44965dc0aea9af2d900a1c5e7d2dd6312e9bbac5000af479ae584509` |
| Windows | [imnminer-1.1.0.1-windows.zip](https://github.com/minertes/miners/releases/download/imn-v1.1.0.2/imnminer-1.1.0.1-windows.zip) | `e176b0f4ac5295d04629d2a548ab29a5c17cda5d18c4b9084fc702583ed5e066` |

> **Community miner.** Made for the early days of IMN and shared as it is. We tested it on real machines: see [what was tested](#tested).
> Your hashrate and feedback are welcome in the [issues](https://github.com/minertes/miners/issues).

**Contents:** [Speed](#speed) · [Tested](#tested) · [Dev fee](#dev-fee-2-) · [Solo or pool](#solo-or-pool) · [Hive OS](#hive-os) · [Ubuntu](#ubuntu) · [Windows](#windows) · [Problems](#problems) · [The coin](#the-coin)

## What you need

- An NVIDIA card, RTX 20 series or newer, with **6 GB of memory or more**. The dataset alone takes 4.6 GB. AMD cards are not supported.
- Driver 525 or newer on Hive OS and Ubuntu, 528 or newer on Windows. RTX 50xx needs 570 / 572 or newer.
- Solo only: 1 GB of free disk space for the chain. No port has to be opened.
- An IMN address (`imn:...`). Make the wallet with the project's own software and keep the recovery words on paper.

## Speed

| Card | imnminer (this miner) | Official miner 1.0.0 | |
|---|---|---|---|
| **RTX 5080** | **74.3 MH/s, 213 W** | 21.5 MH/s, 179 W | **3.5 times as fast** |
| **RTX 5090** | **about 140 MH/s, about 390 W** | - | |
| **RTX 4080 Super** | **about 52 MH/s** | - | reported by a user |

Per watt, the RTX 5080 does 0.35 MH/s instead of 0.12. The RTX 5090 does about 0.36.

**How this was measured**

- RTX 5080: both miners on the same card with a 250 W power limit, imnminer as a 10 minute average. On Hive OS it
  showed about 75 MH/s, on Windows 74.5 MH/s.
- The official miner (OpenCL, built from source) **did not start on our RTX 5080** as released: `CL_INVALID_BUFFER_SIZE`. The 21.5 MH/s are
  from our own small change that splits its dataset into two buffers. Other cards, drivers or later versions may behave differently.
- RTX 5090: read from the log on Hive OS, running our build without the fee. The power is what Hive OS showed; we did not note the
  power limit.
- The dev fee is not subtracted. With it, 74.3 MH/s are 72.8 MH/s for you.
- Other cards have not been measured. [Tell us](https://github.com/minertes/miners/issues) what yours does.

**Why it is faster:** FishHash is limited by the card's memory. Eight GPU threads work on one hash together, so each 128 byte dataset item is one
memory read instead of eight. The proof of work is unchanged: at every start each card is checked against the CPU, and mining begins only if the results match.

## Tested

All on IMN mainnet:

| What | Card | Result |
|---|---|---|
| Hive OS package, project's pool | RTX 5080 | about 75 MH/s, shares accepted, **0 rejected**, dev fee began and ended as stated |
| Windows package, solo | RTX 5080 | 74.5 MH/s, block found and accepted, **0 rejected** (a run of about 80 seconds) |
| Hive OS, solo, same miner before the fee was added | RTX 5080, RTX 5090 | blocks found and accepted |

Not tested yet: RTX 20xx and 30xx, other 40xx and 50xx models, pools other than the project's, the Hive OS package with the fee in solo mode,
accepted shares with the Windows package on a pool, and the speed on Ubuntu (a user's shares were accepted there on the project's pool).

## Dev fee: 2 %

- Every card mines **30 seconds of every 25 minutes** for the developer, the rest for you. Solo and on a pool alike.
- **Solo:** a block found in those 30 seconds pays the developer, every other block pays you in full.
- **Pool:** the shares of those 30 seconds are credited to the developer. The pool's own fee is separate.
- The log says so at the start and every time: `dev fee 2%: 30 of every 1500 seconds`, `dev fee: begins`, `dev fee: ends`.
- The accepted and rejected counts are your own only.
- If the developer's work cannot be fetched, the card keeps mining for you.

Dev fee address: `imn:q8wuew4fe3x2947llhdzjzlllxlfktf666p0claradk0ghzsr363su8j5dc`

## Solo or pool

| | Solo | Pool |
|---|---|---|
| Setting | `local` | `pool`, or `host:port` |
| Node | runs on your machine, started by the package | none needed |
| You are paid | the whole miner's part of a block (4.75 IMN), when you find one | a share of the pool's blocks, steadily |
| Fees | dev fee 2 % | dev fee 2 % and the pool's fee |
| Good for | many cards, or patience | one or a few cards |

- `pool` is the project's pool, `pool.internetmoneynetwork.org:18557`. It keeps 1.5 % and pays from 1 IMN on (as of December 2026).
  Your balance: [pool page](https://internetmoneynetwork.org/pool/).
- `host:port` is for any other pool that speaks the project's Stratum
  ([docs/STRATUM.md](https://gitlab.com/internet-money-network/imoney/-/blob/v1.0.0/docs/STRATUM.md)). Only the project's pool has been tested.

**How often does solo find a block?** The network finds one about every 5 seconds, so on average:

```
seconds per block = 5 x network hashrate / your hashrate
```

Example: with 75 MH/s on a 5 GH/s network, one block about every 5 and a half minutes. On a 50 GH/s network, about every 56 minutes.
It is luck: the next block can come at once or take several times as long. The network's hashrate is in the [explorer](https://internetmoneynetwork.org/explorer/).

## Hive OS

1. **Wallet:** add your `imn:...` address. If the coin is not in the list, type `IMN`.
2. **Flight sheet:** pool *Configure in miner*, miner **Custom**, then *Setup Miner Config*:

| Field | Solo | Pool |
|---|---|---|
| Installation URL | `https://github.com/minertes/miners/releases/download/imn-v1.1.0.2/imnminer-1.1.0.2.tar.gz` | the same |
| Hash algorithm | leave it as it is | leave it as it is |
| Wallet and worker template | `%WAL%` | `%WAL%.%WORKER_NAME%` |
| Pool URL | `local` | `pool` or `host:port` |
| Pass | empty | empty |
| Extra config arguments (optional) | `--devices 0,2` `--peer host:port` | `--devices 0,2` |

3. **Apply** it to the rig.
4. **Wait.** Solo: the cards stay at 0 MH/s until the node has the chain. This took seconds when the coin was new and takes longer as the chain grows.
   Then, and on a pool right away, each card builds its dataset (a few seconds) and starts.

A good start looks like this:

```
[GPU0] card 0: 64 dataset items and 256 hashes match the CPU
[GPU0] dev fee 2%: 30 of every 1500 seconds
[GPU0] rate 74.97 MH/s | accepted 49 rejected 0 wrong 0
```

Logs: `/var/log/miner/custom/imnminer.log`, the node's in `imnminer.node.log`. Solo, "accepted" counts blocks; on a pool, shares.

## Ubuntu

The Hive OS package also runs on Ubuntu 20.04 or newer (64-bit), from a terminal. Download and unpack it:

```
wget https://github.com/minertes/miners/releases/download/imn-v1.1.0.2/imnminer-1.1.0.2.tar.gz
tar xzf imnminer-1.1.0.2.tar.gz
cd imnminer
sha256sum -c SHA256SUMS
```

Put your own address in the first line of the commands below. They start one miner for each card.

**Pool:**

```
ADDRESS=imn:your_address
export CUDA_DEVICE_ORDER=PCI_BUS_ID
for i in $(nvidia-smi --query-gpu=index --format=csv,noheader); do
  ./imn-cuda-miner --pool pool.internetmoneynetwork.org:18557 --address $ADDRESS.gpu$i --genesis $(cat GENESIS) --device $i &
done
```

**Solo:** start the node in a first terminal and leave it open:

```
ADDRESS=imn:your_address
S=internetmoneynetwork.org
./imoney-node --data-dir ./chain --rpc-bind 127.0.0.1:18556 --mining-address $ADDRESS \
  --peers seed.$S:18555,seed1.$S:18555,seed2.$S:18555,seed3.$S:18555
```

Wait until it has the chain: `curl -s http://127.0.0.1:18556/api/v1/info` shows `total_blocks`, which should rise only slowly, about one every 5 seconds.
Then start the miners in a second terminal, in the same folder:

```
ADDRESS=imn:your_address
export CUDA_DEVICE_ORDER=PCI_BUS_ID
for i in $(nvidia-smi --query-gpu=index --format=csv,noheader); do
  ./imn-cuda-miner --node http://127.0.0.1:18556 --address $ADDRESS --genesis $(cat GENESIS) --device $i &
done
```

**Stop the miners:** `pkill -TERM imn-cuda-miner`. Stop the node with Ctrl+C.
Started this way, a miner that ends is not restarted, and nothing watches the temperature: keep an eye on `nvidia-smi`.

## Windows

1. **Extract the zip** (right-click, *Extract All...*). Do not run it from inside the zip.
2. **Solo or pool:** open `config.txt` and set `MINE=local`, `MINE=pool` or `MINE=host:port`. Solo is the default.
3. **Double-click `START.bat`** and paste your `imn:...` address once. A mistyped address is refused.
4. Solo: wait until the window says `Node ready`. Mining starts in the same window. **Ctrl+C** stops everything.

| `config.txt` | |
|---|---|
| `MINE` | `local`, `pool` or `host:port` |
| `WORKER` | a name for this PC on a pool |
| `DEVICES` | empty = all GPUs, or a list such as `0,2` |
| `PEER` | one more node to connect to (solo) |
| `MAX_TEMP` | mining stops when a GPU stays above this for about 30 seconds (default 80 C, 0 = off) |

## Problems

| You see | What to do |
|---|---|
| `waiting for the chain` | Normal at the first solo start. If the number of blocks does not rise for 10 minutes, check the internet connection. |
| `NO PEERS for a minute: mining waits` | The node lost the network. Mining goes on by itself when it is back. |
| `out of memory` | The card has less than 6 GB, or another miner is still running on it. |
| A rate far too low, such as 1 or 2 MH/s | The card may be held at low clocks. Look at `nvidia-smi` while mining. On Ubuntu, `sudo nvidia-smi -rgc` and `sudo nvidia-smi -rmc` remove clock locks; then restart the PC. |
| `driver ... is too old` | Update the NVIDIA driver. |
| `the wallet in the Flight Sheet is not an IMN address` | The wallet must be your `imn:...` address. |
| Port 18555 or 18556 is in use (Windows) | Another IMN node runs on this PC. Close it, or mine on a pool. |
| Missing file (Windows) | Antivirus programs flag most miners. `START.bat` checks the files against `SHA256SUMS` at every start. |
| No speed on the Hive OS page, but `rate` lines in the log | Run `miner restart` once. |

Anything else: [open an issue](https://github.com/minertes/miners/issues) with the last 30 lines of the log. **Never post or enter recovery words, a password or a key.**
Mining needs only your public address.

## The coin

| | |
|---|---|
| Proof of work | FishHash (Hallmark), 4.6 GB dataset |
| Block time | 5 seconds |
| Block reward | 5 IMN: 4.75 to the miner, 0.25 to the project's fund for the first 3 years |
| Spendable after | 20 blocks, about 2 minutes |
| Halving | every 4 years, down to 0.3125 IMN per block; no fixed cap |
| Links | [Website](https://internetmoneynetwork.org) · [Explorer](https://internetmoneynetwork.org/explorer/) · [Source](https://gitlab.com/internet-money-network/imoney) |

## Source and license

The node is built unchanged from [Internet Money v1.0.0](https://gitlab.com/internet-money-network/imoney), MIT license. The miner's port of the
project's FishHash code is under the Mozilla Public License 2.0; its source, `imn.h`, is in both packages. The rest of the miner is closed source.
Not made or endorsed by the Internet Money project.

## Changelog

- **1.1.0.2 for Hive OS, 1.1.0.1 for Windows:** first public release.
