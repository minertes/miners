# Genoryn Krypton (GNR) miner for Hive OS, Linux and Windows

[All miners](../README.md) · [Releases](https://github.com/minertes/miners/releases) · [Report a problem](https://github.com/minertes/miners/issues)

**genorynkh8** mines Genoryn Krypton (GNR, KryptoHash v1) on NVIDIA RTX 20 series and newer. Dev fee: **1 %**.
Built from the coin's own miner source (1.0.54) with our kh8 kernel.

Download: [**genorynkh8-1.0.54.7.tar.gz**](https://github.com/minertes/miners/releases/download/v1.0.54.7/genorynkh8-1.0.54.7.tar.gz) · [**genorynkh8-1.0.54.7-windows.zip**](https://github.com/minertes/miners/releases/download/v1.0.54.7/genorynkh8-1.0.54.7-windows.zip)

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

## Speed

| GPU | genorynkh8 |
|---|---|
| RTX 5080 (250 W) | ~114 MH/s |
| RTX 3090 | ~65–81 MH/s (depends on GDDR6X memory temperature) |

**Compared with the official miner.** Official versions before 1.0.69 used one thread per hash: 48 MH/s on the
same RTX 5080, against 112 MH/s with the kh8 kernel. Since 1.0.69 the official CUDA kernel also reads memory with
8 threads per hash, so do not expect that gap against a current official miner. We have not measured the two
side by side yet.

KryptoHash is memory bound, so speed follows the card's memory bandwidth.

- One process per GPU, all cards busy at once.
- The node is polled and shares are sent in the background, so a remote node does not stall the GPU.

## Safety by design

- **Self-test at start:** every GPU checks kh8 against the CPU (`kh8 self-test passed`). If the test
  fails, that GPU uses the original kernel. A wrong share is never sent.
- **Every share is verified on the CPU** before it is submitted.
- **The miner refuses work that does not pay the address it mines for.**
- **Checksum before start:** the Hive OS launcher runs the miner only if its SHA-256 matches.
- **Only a public address is needed.** No recovery words, password or wallet file, ever.

## Dev fee: 1 %, disclosed

Each GPU mines **1 minute of every 100** for the developer and 99 minutes for you. The miner prints
`dev fee 1%` at start and a line each time it switches. The window starts at a random point of the
100-minute cycle in each GPU process.

Dev fee address (the same in the Hive OS / Linux and Windows builds):
`gnrs1ksy7xmcv5dhvvpdql6eeoyleflaxo4hs6vm2a6no7qstln5pwqfa`

## Verify your download

| File | SHA-256 |
|---|---|
| `genorynkh8-1.0.54.7.tar.gz` | `d472f914bff626ab6b87a70dfd7054fecbc9ed26284cea33246ffcd2a2761f9a` |
| `genorynkh8-1.0.54.7-windows.zip` | `c75542babacdd24743148998ac7ff754dbfc68def417ed9bc8271e8c40c07dc2` |

```
sha256sum genorynkh8-1.0.54.7.tar.gz
certutil -hashfile genorynkh8-1.0.54.7-windows.zip SHA256
```

## Changelog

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

Genoryn Krypton is licensed under MIT or Apache-2.0; the license files ship in every package.
The kh8 kernel and the packaging are distributed in binary form.
