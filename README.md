# miners

Optimized GPU miners for new proof-of-work coins, packaged for **Hive OS**, **Linux** and **Windows**.
Built from the coins' own source code with faster kernels. Every package states its dev fee. Downloads: [Releases](https://github.com/minertes/miners/releases).

| Coin | Miner | Version | Platform | GPUs | Dev fee | Download |
|---|---|---|---|---|---|---|
| Genoryn Krypton (GNR) | genorynkh8 | 1.0.54.6 | Hive OS / Linux | NVIDIA RTX 20xx+ | 5 % | [genorynkh8-1.0.54.6.tar.gz](https://github.com/minertes/miners/releases/download/v1.0.54.6/genorynkh8-1.0.54.6.tar.gz) |
| Genoryn Krypton (GNR) | genorynkh8 | 1.0.54.6 | Windows 10/11 | NVIDIA RTX 20xx+ | 5 % | [genorynkh8-1.0.54.6-windows.zip](https://github.com/minertes/miners/releases/download/v1.0.54.6/genorynkh8-1.0.54.6-windows.zip) |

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

### Dev fee: 5 %, disclosed

Each GPU mines **3 minutes of every 60** for the developer and 57 minutes for you. The miner prints
`dev fee 5%` at start and a line each time it switches. The window starts at a random point of the
hour in each GPU process.

Dev fee address (the same in the Hive OS / Linux and Windows builds):
`gnrs1ksy7xmcv5dhvvpdql6eeoyleflaxo4hs6vm2a6no7qstln5pwqfa`

---

## Quick start: Hive OS

1. **Wallet** → Add wallet: coin `GNR`, address = your **short** address `gnrs1...`
   (Genoryn wallet → Receive → *Publish short form*, once).
2. **Flight Sheet**: coin `GNR`, that wallet, pool *Configure in miner*, miner **Custom** → Setup Miner Config:

   | Field | Value |
   |---|---|
   | Installation URL | `https://github.com/minertes/miners/releases/download/v1.0.54.6/genorynkh8-1.0.54.6.tar.gz` |
   | Wallet and worker template | `%WAL%` |
   | Pool URL | `https://genoryn.io` (or `http://<LAN IP>:30334` of your own node) |
   | Extra config arguments | optional, e.g. `--devices 0,1` |

3. Apply the Flight Sheet to the rig. Logs: `/var/log/miner/custom/genorynkh8.log`.

## Quick start: Linux (without Hive OS)

The same `tar.gz` works on any x86-64 Linux with an NVIDIA driver 525 or newer. Run one miner per GPU:

```
tar -xzf genorynkh8-1.0.54.6.tar.gz && cd genorynkh8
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

## Verify your download

| File | SHA-256 |
|---|---|
| `genorynkh8-1.0.54.6.tar.gz` | `38acd7abef47807400cf6bbbf8c351ae4f6f8ced0143992acfec290e93b9092d` |
| `genorynkh8-1.0.54.6-windows.zip` | `336e6d61efe5351b785043c765be00761e0f44b748c4a7012206934b9da4210e` |

```
sha256sum genorynkh8-1.0.54.6.tar.gz                              # Linux
certutil -hashfile genorynkh8-1.0.54.6-windows.zip SHA256         # Windows
```

## Changelog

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
