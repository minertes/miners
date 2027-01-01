# swnmminer: Swanomaly (SWNM) GPU miner

CUDA GPU miner for [Swanomaly](https://swanomaly.org), a chain whose work is scientific simulation: every block draws one
table (extreme rainfall, cyclones, geomagnetic storms, market crashes...) and miners run its model. Built from the public
source [obworldsearch/swanomaly-public](https://github.com/obworldsearch/swanomaly-public), with rewritten CUDA kernels.

| | Download | Guide |
|---|---|---|
| Hive OS | [swnmminer-0.2.1.0.tar.gz](https://github.com/minertes/miners/releases/download/swnm-v0.2.1.0/swnmminer-0.2.1.0.tar.gz) | [Hive OS](#hive-os) |
| Windows 10/11 | [swnmminer-0.2.1.0-windows.zip](https://github.com/minertes/miners/releases/download/swnm-v0.2.1.0/swnmminer-0.2.1.0-windows.zip) | [Windows](#windows) |

NVIDIA RTX 20xx or newer, driver 580 or newer recommended. Dev fee 5 % ([details](#dev-fee-5--disclosed)).

### Speed: stock miner and swnmminer

Attempts per second (M = million):

| Table | Stock miner, RTX 5080 | swnmminer, RTX 5080, Linux | swnmminer, RTX 5080, Windows | Gain | swnmminer, RTX 4090, Hive OS |
|---|---|---|---|---|---|
| SWX-01 v2 | 0.334 M | **17.3 M** | **17.7 M** | **52x** | **20.3 M** |
| SPA-06 v1 | 0.246 M | **11.1 M** | **11.5 M** | **45x** | **15.4 M** |
| PHY-12 v2 | 1.16 M | **44.7 M** | **46.1 M** | **39x** | **55.5 M** |
| ATM-04 v1 | 0.089 M | **2.37 M** | **2.43 M** | **27x** | **3.29 M** |
| SWX-04 v1 | 17.1 M | **283 M** | **300 M** | **17x** | **380 M** |
| FIN-01 v2 | 2.22 M | **27.2 M** | **28.2 M** | **12x** | 36.2 M (0.2.0.0) |

Speed per watt and RTX 4090 against RTX 5080, Linux:

| Table | RTX 5080 at 250 W | RTX 4090 at 350 W | RTX 4090 vs. RTX 5080 |
|---|---|---|---|
| SWX-01 v2 | 69 k per watt | 58 k per watt | +17 % |
| SPA-06 v1 | 44 k per watt | 44 k per watt | +39 % |
| PHY-12 v2 | 179 k per watt | 159 k per watt | +24 % |
| ATM-04 v1 | 9 k per watt | 9 k per watt | +39 % |
| SWX-04 v1 | 1,132 k per watt | 1,086 k per watt | +34 % |
| FIN-01 v2 | 109 k per watt | 103 k per watt (0.2.0.0) | not measured yet |

RTX 3070 Ti at 280 W, Hive OS, while mining with 0.2.0.0: PHY-12 16.7 M, FIN-01 11.0 M. The other tables were not measured on it.

RTX 5090: not tested yet.

How it was measured:

- **Stock miner:** built from the public mainnet source `205b3485`, its own benchmark command, on the same RTX 5080.
- **RTX 5080, Linux:** 250 W power limit. SWX-04 and FIN-01: benchmark command of 0.2.1.0; the other tables: while mining with 0.2.0.0.
- **RTX 5080, Windows:** benchmark command, 5 seconds per table, 250 W power limit. SWX-04 and FIN-01 with 0.2.1.0, the others with 0.2.0.0.
- **RTX 4090:** while mining on the mainnet with 0.2.1.0, 80 to 350 seconds per table, 350 W power limit. FIN-01: benchmark command of 0.2.0.0.
- Gain compares the stock miner with swnmminer on Linux. The stock miner was not measured on the RTX 4090.
- Your numbers depend on the power limit and clocks of the card.

Tables differ in cost, so the speed Hive OS shows changes from block to block. That is normal.

## Before you start

1. **Wallet:** make one at [wallet.swanomaly.org](https://wallet.swanomaly.org). Write the recovery words on paper; nobody else ever needs
   them, no miner and no pool.
2. **Address:** copy the public address, `swnm1...`. This is all the miner needs.
3. **Choose how to mine:**

| | Node / Pool URL | Pool address | Who pays you |
|---|---|---|---|
| **Solo, project node (default)** | `https://node-us-central.swanomaly.org` | none | the chain, straight to your address |
| **Solo, own node** | the node included in the package | none | the chain, straight to your address |
| **Pool** | the server address of the pool | the pool's `swnm1...` address | the pool, by its own rules |

**Start with the default.** `node-us-central.swanomaly.org` is the project's public node, not a pool: it hands out work, and what you find
pays your own address. Solo mining here does not mean waiting for a whole block: each block also pays up to 128 shares, and a
share is 64 times easier to find than a block. Rewards can be spent after 720 blocks, about 24 hours.

**When to use your own node:** you learn of new blocks without the detour over a distant server, and you keep mining when the public node is
down or busy.

## Hive OS

### 1. Wallet

Wallets → *Add wallet*: coin `SWNM` (type it), address: your `swnm1...` address.

### 2. Flight Sheet

Coin `SWNM`, your wallet, pool **Configure in miner**, miner **Custom** → *Setup Miner Config*:

| Field | Solo, project node (default) | Solo, own node on the rig | Pool |
|---|---|---|---|
| Installation URL | `https://github.com/minertes/miners/releases/download/swnm-v0.2.1.0/swnmminer-0.2.1.0.tar.gz` | the same | the same |
| Miner name | `swnmminer` | the same | the same |
| Hash algorithm | leave as it is | the same | the same |
| Wallet and worker template | `%WAL%` | `%WAL%` | `%WAL%` |
| **Pool URL** | `https://node-us-central.swanomaly.org` | `http://127.0.0.1:18746` | `<server address of the pool>` |
| Pass | empty | empty | empty |
| **Extra config arguments** | empty | empty | `--pool <swnm1... address of the pool>` |

- Some GPUs only: add `--devices 0,1` to the extra config arguments.
- One node for several rigs: Pool URL `http://<its address in your network>:<port>`. Do not open that port to the internet.

### 3. Apply it and check

Apply the Flight Sheet to the rig. After a minute or two, in the Hive Shell:

```bash
tail -n 40 /var/log/miner/custom/swnmminer.log
```

| Log line | Meaning |
|---|---|
| `engines ready ready=6` | all six engines passed their test |
| `new work` | mining this block |
| `shares_verified=N` | shares the node replayed and accepted |
| `dev fee 5%: ...` | the dev fee time starts or ends |

## Windows

### Solo, project node (default)

1. Download the zip and extract it: right-click, *Extract All...*. Do not run it from inside the zip.
2. Double-click `START.bat` and paste your `swnm1...` address. It asks once and keeps it in `address.txt`.
3. One window per GPU opens and mining starts. Close the windows to stop.

### Own node or pool

Open `config.txt` with Notepad, change the lines, save, run `START.bat` again:

| | `NODE=` | `POOL=` |
|---|---|---|
| Solo, project node (default) | `https://node-us-central.swanomaly.org` | empty |
| Solo, own node | `own` | empty |
| Pool | `<server address of the pool>` | `<swnm1... address of the pool>` |

With `NODE=own`, `START.bat` starts the included node, waits until it has caught up with the network and then starts the GPUs.
`DEVICES=0,2` uses only those GPUs.

### If Windows stops it

- **"Missing file":** Windows Defender may flag any miner as "CoinMiner", a generic warning for mining software, and remove it. Compare
  the SHA-256 of the zip with the one on this page before you decide to allow it.
- **"nvidia-smi not found":** install or update the NVIDIA driver.
- **Wrong address:** delete `address.txt` and run `START.bat` again.

## Pools

The project runs no pool that we know of, so this page names none. The miner works with pools that run the project's own pool server
(`swanomaly-pool`), not with pools that use a protocol of their own. A pool gives you two things: its **server address** and its **`swnm1...` address**. Enter both as shown above; your wallet stays
your own address. The miner stops if the pool names another address or sends work that pays someone else.

The pool holds the coins until it pays you: choose one you trust, and read its fee and payout rules first.

## The miner

### What is different from the stock miner

| | Stock miner | swnmminer |
|---|---|---|
| Engines | downloaded and loaded while mining | **inside the package**, nothing is downloaded at run time |
| First block of each table | waits while the engine loads and is checked | **all engines ready before the first block** |
| Several GPUs | one process, one GPU | **one process per GPU** |
| Stalled block above the engine's range | the miner stops | waits and **asks for the easier template every 3 seconds** |
| Share a busy pool turns away | lost | **sent again** |
| Seeds and tickets | made on the CPU | **made on the card** |
| Node | separate | **included**: the rig can run its own |

### Safety by design

- **Self-test:** every engine must reproduce 1,000 golden vectors on your GPU before it mines.
- **Checksums:** the launcher and the miner refuse to start if any file differs from `SHA256SUMS`.
- **The miner refuses work that does not pay the address it mines for.**
- **Only a public address is needed.** No recovery words, password or wallet file, ever.

Tested on RTX 5080 (Windows and Linux) and RTX 4090 (Hive OS). RTX 5090 and RTX 20xx are not tested yet, reports are welcome.

## Questions

- **The speed jumps up and down.** Every block draws one of six tables and they differ in cost by a factor of 100. That is normal.
- **No share yet.** Shares are found by chance. A small rig can wait hours for the first one.
- **The balance is there but cannot be spent.** Rewards unlock after 720 blocks, about 24 hours.
- **Where are my rewards?** Look up your address on [explorer.swanomaly.org](https://explorer.swanomaly.org).

## SHA-256

```
25bc70a18ad8152a6bc890cee99fac2303bc425886b48dc936dd6e70b8f9c31a  swnmminer-0.2.1.0.tar.gz
7731099a7b437f65c2d30ef9036b750490d388743153518a6aaa9b854268b700  swnmminer-0.2.1.0-windows.zip
```

## Dev fee: 5 %, disclosed

On the mainnet each GPU process mines **180 seconds of every 3,600** for the developer, from a random start. The miner prints
`dev fee 5%` at start and a line at every switch.

Shares and blocks found in that time go to the dev fee address. Since 0.2.1.0 this applies everywhere, pools included.

Dev fee address: `swnm1q8kz6kv5cqhqd6lkxmlgfc5euwemtxku3cw2tszs`

## License

Swanomaly is licensed under Apache-2.0; the license and a notice of the changes ship in the package.

## Changelog

- **0.2.1.0**: SWX-04 and FIN-01 faster. No more message about table 8010, which the network does not draw.
  The dev fee now applies everywhere, pools included.
- **0.2.0.0**: first public release. Hive OS and Windows, open lottery (block 300 and later), search on the card, own node included.
