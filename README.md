# miners

Optimized GPU miners for new proof-of-work coins, packaged for **Hive OS**, **Linux** and **Windows**.
Built from the coins' own source code with faster kernels. Every package states its dev fee. Downloads: [Releases](https://github.com/minertes/miners/releases).

| Coin | Miner | Version | Platform | GPUs | Dev fee | Download |
|---|---|---|---|---|---|---|
| Genoryn Krypton (GNR) | genorynkh8 | 1.0.54.7 | Hive OS / Linux | NVIDIA RTX 20xx+ | 1 % | [genorynkh8-1.0.54.7.tar.gz](https://github.com/minertes/miners/releases/download/v1.0.54.7/genorynkh8-1.0.54.7.tar.gz) |
| Genoryn Krypton (GNR) | genorynkh8 | 1.0.54.7 | Windows 10/11 | NVIDIA RTX 20xx+ | 1 % | [genorynkh8-1.0.54.7-windows.zip](https://github.com/minertes/miners/releases/download/v1.0.54.7/genorynkh8-1.0.54.7-windows.zip) |
| QUBIQOIN (QBQ) | qubiqoinkh8 | 1.2.10.2 | Hive OS / Linux | NVIDIA RTX 20xx+ | 1 % | [qubiqoinkh8-1.2.10.2.tar.gz](https://github.com/minertes/miners/releases/download/qbq-v1.2.10.2/qubiqoinkh8-1.2.10.2.tar.gz) |
| FDCX (FearDC) | fdcxminer | 0.21.2.1 | Hive OS / Linux | NVIDIA / AMD, 6 GB+ | 1 % | [fdcxminer-0.21.2.1.tar.gz](https://github.com/minertes/miners/releases/download/fdcx-v0.21.2.1/fdcxminer-0.21.2.1.tar.gz) |
| PowMachina (POWM) | powmachina | 1.0.3.1 | Hive OS | NVIDIA RTX 20xx+, CPU | 0.25 % | [powmachina-1.0.3.1.tar.gz](https://github.com/minertes/miners/releases/download/powm-v1.0.3.1/powmachina-1.0.3.1.tar.gz) |

---

## genorynkh8 — Genoryn Krypton (KryptoHash v1)

### Why it is faster

| | Stock miner | genorynkh8 |
|---|---|---|
| Kernel | 1 thread per hash | **kh8**: 8 threads per hash, coalesced memory reads |
| Several GPUs | worked one after another | **one process per GPU**, all busy at once |
| Remote node | GPU waits on every request | node polled in the background, **no stalls** |
| Shares | sent before the next launch | sent in the background |

KryptoHash is memory bound, so the gain follows the card's memory bandwidth.

**Measured**

| GPU | Hashrate |
|---|---|
| RTX 5080 (250 W) | ~114 MH/s |
| RTX 3090 | ~65–81 MH/s (depends on GDDR6X memory temperature) |

### Safety by design

- **Self-test at start:** every GPU checks kh8 against the CPU (`kh8 self-test passed`). If the test
  fails, that GPU uses the original kernel. A wrong share is never sent.
- **Every share is verified on the CPU** before it is submitted.
- **The miner refuses work that does not pay the address it mines for.**
- **Checksum before start:** the Hive OS launcher runs the miner only if its SHA-256 matches.
- **Only a public address is needed.** No recovery words, password or wallet file, ever.

### Dev fee: 1 %, disclosed

Each GPU mines **1 minute of every 100** for the developer and 99 minutes for you. The miner prints
`dev fee 1%` at start and a line each time it switches. The window starts at a random point of the
100-minute cycle in each GPU process.

Dev fee address (the same in the Hive OS / Linux and Windows builds):
`gnrs1ksy7xmcv5dhvvpdql6eeoyleflaxo4hs6vm2a6no7qstln5pwqfa`

---

## Quick start: Hive OS

1. **Wallet** → Add wallet: coin `GNR`, address = your **short** address `gnrs1...`
   (Genoryn wallet → Receive → *Publish short form*, once).
2. **Flight Sheet**: coin `GNR`, that wallet, pool *Configure in miner*, miner **Custom** → Setup Miner Config:

   | Field | Value |
   |---|---|
   | Installation URL | `https://github.com/minertes/miners/releases/download/v1.0.54.7/genorynkh8-1.0.54.7.tar.gz` |
   | Wallet and worker template | `%WAL%` |
   | Pool URL | `https://genoryn.io` (or `http://<LAN IP>:30334` of your own node) |
   | Extra config arguments | optional, e.g. `--devices 0,1` |

3. Apply the Flight Sheet to the rig. Logs: `/var/log/miner/custom/genorynkh8.log`.

## Quick start: Linux (without Hive OS)

The same `tar.gz` works on any x86-64 Linux with an NVIDIA driver 525 or newer. Run one miner per GPU:

```
tar -xzf genorynkh8-1.0.54.7.tar.gz && cd genorynkh8
sha256sum -c krypton-miner.sha256
export CUDA_DEVICE_ORDER=PCI_BUS_ID KRYPTON_MINER_ADDRESS=gnrs1...   # your address
./krypton-miner --node https://genoryn.io --backend cuda --devices 0   # repeat with --devices 1, 2, ...
```

## Quick start: Windows

1. Download the Windows zip, right-click → **Extract All**.
2. Double-click **`START.bat`** in the extracted folder and paste your GNR address
   (short `gnrs1...` once published, or the full `gnr1...`). One window opens per GPU.
3. NVIDIA driver 525 or newer. No CUDA toolkit needed.

> Windows Defender may flag any miner as "CoinMiner". That is a generic warning for mining
> software; compare `krypton-miner.exe` with `krypton-miner.exe.sha256` if in doubt.

---

## qubiqoinkh8 — QUBIQOIN (QBQ, KryptoHash v1)

> ### ⏱ First start: usually 2-5 minutes, up to 10 on a slow CPU
> **The GPUs stay idle and Hive OS shows no hashrate until the node has downloaded the chain.**
> **This is normal. Do not restart the rig.** It happens once per rig; later starts take seconds.
>
> **Check the node sync status** with this command on the rig (Hive OS: *Run command* or Hive Shell):
>
> ```
> tail -n 15 /var/log/miner/custom/qubiqoinkh8.log
> ```
>
> `node syncing: height 12000 of 19770` = still downloading, wait. `node synced` = done, mining starts.

Same kh8 kernel and one-process-per-GPU design as genorynkh8, built from the QUBIQOIN v1.2.10 source.
The public QUBIQOIN API is read-only, so the package also carries the QUBIQOIN node (`qubiqoind`,
mainnet, automatic updates off). It starts on the rig, downloads the chain once, and the miners
use it. It checks the mainnet genesis block and refuses any other chain.

| GPU | Hashrate |
|---|---|
| RTX 5080 (Hive OS, ~240 W) | ~114 MH/s |

### Quick start: Hive OS

1. **Wallet** → Add wallet: coin `QBQ` (type it if Hive OS does not list it), address = your
   QUBIQOIN address `qbq1...` (63 characters). Put the address in the **Address** field, not the name.
2. **Flight Sheet**: coin `QBQ`, that wallet, pool *Configure in miner*, miner **Custom** → Setup Miner Config:

   | Field | Value |
   |---|---|
   | Installation URL | `https://github.com/minertes/miners/releases/download/qbq-v1.2.10.2/qubiqoinkh8-1.2.10.2.tar.gz` |
   | Wallet and worker template | `%WAL%` |
   | Pool URL | **`local`** (the node bundled in the package). Hive OS does not save the field empty. |
   | Hash algorithm | `kryptohash` (display only) |
   | Extra config arguments | optional, e.g. `--devices 0,1` |

   Do not swap the two URL fields: the package link goes into **Installation URL**, `local` into
   **Pool URL**. If the rig shows *Unable to install miner*, check this first.
3. Apply the Flight Sheet to the rig.

**Node sync details.** The first download runs in memory (with about 4 GB of free RAM) and is then copied
to `/var/lib/qubiqoinkh8`. With less free RAM it goes straight to the disk, and a slow disk (USB stick)
can then need up to an hour. For exact numbers ask the node itself:

```
curl -s http://127.0.0.1:40334/v1/info | jq '{height, best_peer_height, synced, peers}'
```

What the log lines mean:

| Log line | Meaning |
|---|---|
| `node syncing: height 1216 of 1341, 2 peers` | still downloading the chain: wait |
| `node synced: height 1341, 2 peers` | done, the miners start now |
| `kernel kh8` / `kh8 self-test passed` | each GPU checked its kernel |
| `"event":"share" ... "result":"accepted"` | mining |

If the log file does not exist, the package is not installed: check that **Installation URL** has the
package link and **Pool URL** is `local` (`grep CUSTOM_ /hive-config/wallet.conf` shows what the rig received).

### Dev fee: 1 %, disclosed

Each GPU process mines **1 minute of every 100** for the developer (random start). The miner prints
`dev fee 1%` at start and a line each time it switches; both are in the Hive OS log.

Dev fee address: `qbq1qnecuy8lszh9c3jn8dwtj0mg7h5m3qtw53r5zptj4gd0vf8k6xduqrj5lhq`

---

## fdcxminer — FDCX (FearDC, FDCXHash)

OpenCL GPU miner for [FDCX](https://feardc.net), built from the upstream
[fdcx-chain/fdcx-miner](https://github.com/fdcx-chain/fdcx-miner) 0.21.2 (commit `3b5ea886`)
for Hive OS: Ubuntu 20.04 / glibc 2.29+ (the official Linux build needs glibc 2.38).
Upstream includes the multi-GPU nonce fix, the reconnect fix, the duplicate-share fix for fast GPUs,
**TLS** (`stratum+tls://`, TLS 1.3) and `--cl-usage`. The only change here is the dev fee below.

FDCXHash is memory bound (~12 KB of dataset reads per hash), so speed follows memory bandwidth.
Cards need 6 GB of VRAM or more; the ~4.5 GB dataset is built once at start (about a minute).

| GPU | Hashrate |
|---|---|
| RTX 5090 (Hive OS, 450 W) | ~140 MH/s (0.21.2.1 over TLS: 140.2 MH/s) |
| 2× RTX 5080 (Hive OS) | ~149.5 MH/s (~74.8 per GPU) |

### Quick start: Hive OS

1. **Wallet** → Add wallet: coin `FDCX`, address = your FDCX address `fdcx1...`.
2. **Flight Sheet**: coin `FDCX`, that wallet, pool *Configure in miner*, miner **Custom** → Setup Miner Config:

   | Field | Value |
   |---|---|
   | Installation URL | `https://github.com/minertes/miners/releases/download/fdcx-v0.21.2.1/fdcxminer-0.21.2.1.tar.gz` |
   | Wallet and worker template | `%WAL%.%WORKER_NAME%` |
   | Pool URL | `stratum+tls://pool.feardc.net:3331` (TLS) or `stratum+tcp://pool.feardc.net:3330` |
   | Extra config arguments | optional, e.g. `--cl-devices 0 1` or `--cl-usage 50` (less heat) |

3. Apply the Flight Sheet. Logs: `tail -n 40 /var/log/miner/custom/fdcxminer.log`
   (speed lines: `0:05 A120 145.10 Mh - cl0 72.42, cl1 72.68`).

The package needs only a public address. It refuses to start if the binary does not match
`fdcxminer.sha256`.

### Dev fee: 1 %, disclosed

On any stratum connection the miner spends **36 seconds of every hour** logged in to the same pool
with the developer address, starting at a random point of the hour. Every switch is logged
(`dev fee 1%: mining for the developer for 36 s`, `dev fee 1%: done, back to your address`).
The fee login uses the same pool and scheme as yours (TLS stays TLS).
The fee also applies on a pool's solo port; solo mining with `gbt://` to your own node has no fee.
For solo on Hive OS use a pool's solo port as the Pool URL, e.g. `stratum+tcp://fdcx.ariabrain.com:3331`.

Dev fee address: `fdcx1qnpgcaxwmaucldyt8typhpy39zqx0nl7u7hh8p3`

### Source (GPL v3)

fdcxminer is licensed under the GNU GPL v3 like ethminer and fdcx-miner. The patches and build steps
are in [`fdcx/source/`](fdcx/source/); applied to the upstream tag they reproduce this binary.
To build without the fee, skip `dev-fee.patch`.

---

## powmachina — PowMachina (POWM, MachinaHash-G + MachinaHash-C)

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

### Quick start: Hive OS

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

### Dev fee: 0.25 %, disclosed

The miner spends **15 seconds of every 100 minutes** logged in to the same pool with the developer
address, starting at a random point of the cycle. It is printed at start (`miner fee 0.25%`) and at every
switch (`miner fee: mining for the package author for 15s`, `miner fee: done, back to your address`).
This is separate from the 5 % dev fee of the PowMachina chain itself, which is part of the consensus
rules and the same in every miner.

Dev fee address: `powm1q3f0gw66n9mlp9m6cvl0f65j6gmeu5ctwvxvgh0xxrxdkukdajezqjlvnct`

### Source

The fee patch, the Hive OS scripts and the build steps are in [`powmachina/source/`](powmachina/source/).
The build is repeatable: with the listed tools you get the same `powmachina-miner` file, byte for byte.
To build without the fee, skip the patch.

---

## Verify your download

| File | SHA-256 |
|---|---|
| `genorynkh8-1.0.54.7.tar.gz` | `d472f914bff626ab6b87a70dfd7054fecbc9ed26284cea33246ffcd2a2761f9a` |
| `genorynkh8-1.0.54.7-windows.zip` | `c75542babacdd24743148998ac7ff754dbfc68def417ed9bc8271e8c40c07dc2` |
| `qubiqoinkh8-1.2.10.2.tar.gz` | `b5f36ec769eb3da6b0cad65212f7e1302525a344197dd99cb2120cb7b604eb92` |
| `fdcxminer-0.21.2.1.tar.gz` | `adace2411e1d276ea3e1ab886a4c2508a858c210b646b4f2594b5c8e41840d40` |
| `powmachina-1.0.3.1.tar.gz` | `14cac076309e357c406945995f5f36e48fba04d699395e3bd7317731aff95916` |

```
sha256sum genorynkh8-1.0.54.7.tar.gz                              # Linux
certutil -hashfile genorynkh8-1.0.54.7-windows.zip SHA256         # Windows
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

**qubiqoinkh8 1.2.10.2**
- Much faster first start on rigs with a slow disk: the chain is downloaded in memory, then copied to the
  disk. Measured from zero at 19,770 blocks: 99 seconds on a fast CPU. Miner and node are unchanged.

**qubiqoinkh8 1.2.10.1**
- Dev fee lowered from 5 % to **1 %** (1 minute of every 100 per GPU).
- Node and miner updated to QUBIQOIN 1.2.10. The consensus rules are unchanged; the node now also
  relays and mines payments that use the new low fees.
- The dev fee messages are now written to the Hive OS log.
- The launcher keeps waiting for a long first chain download as long as new blocks arrive.
- Same kh8 kernel as 1.0.1.1. The 1.0.1.1 release stays available, so existing rigs keep working;
  point the Installation URL at the newest version to get the lower fee.

**fdcxminer 0.21.2.1**
- Upstream fdcx-miner 0.21.2 (commit `3b5ea886`): TLS pool connections (`stratum+tls://pool.feardc.net:3331`,
  OpenSSL 3.5.9 linked in), duplicate-share fix for fast GPUs, `--cl-usage`, pool messages printed safely.
- Same 1 % dev fee; the fee login follows your scheme (TLS or plain). Plain port 3330 keeps working.
- Tested on Hive OS: RTX 5090, 140.2 MH/s over TLS 1.3.

**1.0.54.7**
- Dev fee lowered from 5 % to **1 %** (1 minute of every 100 per GPU). Nothing else changed: same
  kernel, same features. The 1.0.54.6 release stays available, so existing rigs keep working; point
  the Installation URL at 1.0.54.7 to get the lower fee.

**1.0.54.6**
- Maintenance release: same miner, features and 5 % dev fee as 1.0.54.4. Internal packaging change
  only; no action needed for existing rigs beyond pointing the Installation URL at this version.

**1.0.54.4**
- Node watched with a cheap tip check each second; a template is fetched only when a block arrives
  (stays within the node's rate limits with many GPUs behind one IP).
- Node polling and share submission moved off the GPU loop: no stalls on remote nodes.
- Dev fee address embedded in full; no node has to resolve it.
- Windows build: extract check, full addresses accepted, one window per GPU.

## License

PowMachina is licensed under the BSD 3-Clause license; the license files (PowMachina and RandomX) ship in
the package.

fdcxminer (FDCX) is licensed under the GNU GPL v3; the license file ships in the package and the
source patches are in `fdcx/source/`.


QUBIQOIN is licensed under MIT or Apache-2.0; the license files ship in the package.

Genoryn Krypton is licensed under MIT or Apache-2.0; the license files ship in every package.
The kh8 kernel and the packaging are distributed in binary form.
