# QUBIQOIN (QBQ) miner for Hive OS

[All miners](../README.md) · [Releases](https://github.com/minertes/miners/releases) · [Report a problem](https://github.com/minertes/miners/issues)

**qubiqoinkh8** mines QUBIQOIN (QBQ, KryptoHash v1) on NVIDIA RTX 20 series and newer: **about 2.3x the original
kernel on an RTX 5080**. Built from the QUBIQOIN v1.2.10 source. Dev fee: **1 %**.

Download: [**qubiqoinkh8-1.2.10.2.tar.gz**](https://github.com/minertes/miners/releases/download/qbq-v1.2.10.2/qubiqoinkh8-1.2.10.2.tar.gz)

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

## Quick start: Hive OS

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

## Speed

| GPU | Original kernel | qubiqoinkh8 |
|---|---|---|
| RTX 5080 (250 W) | 48 MH/s | **~114 MH/s** |
| RTX 5090 (one rented card, 510 W limit) | ~40.5 MH/s | **~67 MH/s** |

The original kernel (one thread per hash) is still the one in QUBIQOIN 1.2.10. The RTX 5080 figure for it was
measured on Genoryn Krypton, which has the same KryptoHash v1 kernel. That RTX 5090 was slower than expected with
both kernels; other cards of this model may differ.

- The kh8 kernel uses 8 threads per hash, so memory reads are coalesced.
- Every GPU checks kh8 against the CPU at start and falls back to the original kernel if the test fails.
- One process per GPU, all cards busy at once.

## The node in the package

The public QUBIQOIN API is read-only, so the package also carries the QUBIQOIN node (`qubiqoind`,
mainnet, automatic updates off). It starts on the rig, downloads the chain once, and the miners
use it. It checks the mainnet genesis block and refuses any other chain.

## Dev fee: 1 %, disclosed

Each GPU process mines **1 minute of every 100** for the developer (random start). The miner prints
`dev fee 1%` at start and a line each time it switches; both are in the Hive OS log.

Dev fee address: `qbq1qnecuy8lszh9c3jn8dwtj0mg7h5m3qtw53r5zptj4gd0vf8k6xduqrj5lhq`

## Verify your download

| File | SHA-256 |
|---|---|
| `qubiqoinkh8-1.2.10.2.tar.gz` | `b5f36ec769eb3da6b0cad65212f7e1302525a344197dd99cb2120cb7b604eb92` |

```
sha256sum qubiqoinkh8-1.2.10.2.tar.gz
```

## Changelog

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

## License

QUBIQOIN is licensed under MIT or Apache-2.0; the license files ship in the package.
