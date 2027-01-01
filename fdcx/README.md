# FDCX (FearDC) miner for Hive OS

[All miners](../README.md) · [Releases](https://github.com/minertes/miners/releases) · [Report a problem](https://github.com/minertes/miners/issues)

**fdcxminer** mines FDCX (FDCXHash) on NVIDIA and AMD cards with 6 GB or more. Dev fee: **1 %**. Source patches included.

Download: [**fdcxminer-0.21.2.1.tar.gz**](https://github.com/minertes/miners/releases/download/fdcx-v0.21.2.1/fdcxminer-0.21.2.1.tar.gz)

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

## Quick start: Hive OS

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

## Dev fee: 1 %, disclosed

On any stratum connection the miner spends **36 seconds of every hour** logged in to the same pool
with the developer address, starting at a random point of the hour. Every switch is logged
(`dev fee 1%: mining for the developer for 36 s`, `dev fee 1%: done, back to your address`).
The fee login uses the same pool and scheme as yours (TLS stays TLS).
The fee also applies on a pool's solo port; solo mining with `gbt://` to your own node has no fee.
For solo on Hive OS use a pool's solo port as the Pool URL, e.g. `stratum+tcp://fdcx.ariabrain.com:3331`.

Dev fee address: `fdcx1qnpgcaxwmaucldyt8typhpy39zqx0nl7u7hh8p3`

## Source (GPL v3)

fdcxminer is licensed under the GNU GPL v3 like ethminer and fdcx-miner. The patches and build steps
are in [`source/`](source/); applied to the upstream tag they reproduce this binary.
To build without the fee, skip `dev-fee.patch`.

## Verify your download

| File | SHA-256 |
|---|---|
| `fdcxminer-0.21.2.1.tar.gz` | `adace2411e1d276ea3e1ab886a4c2508a858c210b646b4f2594b5c8e41840d40` |

```
sha256sum fdcxminer-0.21.2.1.tar.gz
```

## Changelog

**fdcxminer 0.21.2.1**
- Upstream fdcx-miner 0.21.2 (commit `3b5ea886`): TLS pool connections (`stratum+tls://pool.feardc.net:3331`,
  OpenSSL 3.5.9 linked in), duplicate-share fix for fast GPUs, `--cl-usage`, pool messages printed safely.
- Same 1 % dev fee; the fee login follows your scheme (TLS or plain). Plain port 3330 keeps working.
- Tested on Hive OS: RTX 5090, 140.2 MH/s over TLS 1.3.

## License

fdcxminer is licensed under the GNU GPL v3; the license file ships in the package and the
source patches are in [`source/`](source/).
