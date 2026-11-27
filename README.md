# miners

Fast GPU miners for new PoW coins, packaged for Hive OS (Linux and Windows builds as they come).
Every release states its dev fee.

| Coin | Miner | Version | GPUs | Dev fee | Download |
|---|---|---|---|---|---|
| Genoryn Krypton (GNR) | genorynkh8 (kh8 kernel) | 1.0.54.3 | NVIDIA, RTX 20xx and newer | 5 % | [genorynkh8-1.0.54.3.tar.gz](https://raw.githubusercontent.com/minertes/miners/main/gnr/genorynkh8-1.0.54.3.tar.gz) |

## Genoryn Krypton (GNR) on Hive OS

1. In the Genoryn wallet open Receive, press *Publish short form* once and copy your
   short address (`gnrs1...`).
2. Hive OS → Wallets → Add wallet: coin `GNR`, address = your short address.
3. Flight Sheet: coin `GNR`, that wallet, pool *Configure in miner*, miner **Custom** →
   Setup Miner Config:
   - Installation URL: `https://raw.githubusercontent.com/minertes/miners/main/gnr/genorynkh8-1.0.54.3.tar.gz`
   - Wallet and worker template: `%WAL%`
   - Pool URL: `https://genoryn.io`
   - Extra config arguments (optional): `--devices 0,1`
4. Apply the Flight Sheet to the rig. The log shows `kh8 self-test passed` for each GPU.

Dev fee: each GPU mines 3 minutes of every hour (5 %) for the developer, announced in the log.
Mining needs only a public address: never enter a recovery phrase in Hive OS.

SHA-256 of `gnr/genorynkh8-1.0.54.3.tar.gz`:
`3640ea1d047ea820b8aec88c12dbfd31543df80fbb04bc0239ce3579b89bd878`
