# miners

Fast GPU miners for new PoW coins, packaged for Hive OS.
Every release states its dev fee.

| Coin | Miner | Version | GPUs | Dev fee | Download |
|---|---|---|---|---|---|
| Genoryn Krypton (GNR) | genorynkh8 (kh8 kernel) | 1.0.54.4 | NVIDIA, RTX 20xx and newer | 5 % | [genorynkh8-1.0.54.4.tar.gz](https://raw.githubusercontent.com/minertes/miners/main/gnr/genorynkh8-1.0.54.4.tar.gz) |
| Genoryn Krypton (GNR), Windows | genorynkh8 (kh8 kernel) | 1.0.54.4 | NVIDIA, RTX 20xx and newer | 5 % | [genorynkh8-1.0.54.4-windows.zip](https://raw.githubusercontent.com/minertes/miners/main/gnr/genorynkh8-1.0.54.4-windows.zip) |

## Genoryn Krypton (GNR) on Hive OS

1. In the Genoryn wallet open Receive, press *Publish short form* once and copy your
   short address (`gnrs1...`).
2. Hive OS → Wallets → Add wallet: coin `GNR`, address = your short address.
3. Flight Sheet: coin `GNR`, that wallet, pool *Configure in miner*, miner **Custom** →
   Setup Miner Config:
   - Installation URL: `https://raw.githubusercontent.com/minertes/miners/main/gnr/genorynkh8-1.0.54.4.tar.gz`
   - Wallet and worker template: `%WAL%`
   - Pool URL: `https://genoryn.io`
   - Extra config arguments (optional): `--devices 0,1`
4. Apply the Flight Sheet to the rig. The log shows `kh8 self-test passed` for each GPU.

Dev fee: each GPU mines 3 minutes of every hour (5 %) for the developer, announced in the log.
Mining needs only a public address: never enter a recovery phrase in Hive OS.

SHA-256 of `gnr/genorynkh8-1.0.54.4.tar.gz`:
`7e5bb6972046bef8e8eb4aefd8998a2709e88b9bae998a4ee091155c73ce78ec`

## Genoryn Krypton (GNR) on Windows

1. Download `gnr/genorynkh8-1.0.54.4-windows.zip`, right-click it and choose *Extract All*.
2. In the extracted folder double-click `START.bat`. The first time it asks for your GNR address
   and saves it in `address.txt`. One window opens per GPU.
3. Short address `gnrs1...`: publish it once in the Genoryn wallet (Receive, *Publish short form*);
   the full `gnr1...` address always works.
4. NVIDIA driver 525 or newer; no CUDA toolkit needed. Same kh8 kernel, self-test and 5 % dev fee.
   Measured: RTX 5080 ~114 MH/s, RTX 3090 ~65-81 MH/s (GDDR6X memory temperature matters).

SHA-256 of `gnr/genorynkh8-1.0.54.4-windows.zip`:
`b4d071fb90de2f3c6e9ceecf97c2f257c763dec2c7b9fe15c9188db44e1b0662`
