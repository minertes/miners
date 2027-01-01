# miners

GPU miners for new proof-of-work coins, packaged for **Hive OS**, **Linux** and **Windows**.
Built from the coins' own source code. Every package states its dev fee, and needs only your public address.

> **Please note:** these miners are made for the community in the early days of a new coin,
> when no Hive OS miner exists for it yet. They do not get long-term updates or maintenance.
> Please keep this in mind when you use them, and check whether a newer or faster miner is available for your coin.

| Coin | Setup guide | GPUs | Platform | Dev fee | Download |
|---|---|---|---|---|---|
| Internet Money (IMN) | [**imnminer**](imoney/README.md#hive-os) | NVIDIA RTX 20xx+, 6 GB+ | Hive OS, [Ubuntu](imoney/README.md#ubuntu) | 2 % | [1.1.0.2](https://github.com/minertes/miners/releases/download/imn-v1.1.0.2/imnminer-1.1.0.2.tar.gz) |
| Internet Money (IMN) | [**imnminer**](imoney/README.md#windows) | NVIDIA RTX 20xx+, 6 GB+ | Windows 10/11 | 2 % | [1.1.0.1](https://github.com/minertes/miners/releases/download/imn-v1.1.0.2/imnminer-1.1.0.1-windows.zip) |
| Swanomaly (SWNM) | [**swnmminer**](swanomaly/README.md#hive-os) | NVIDIA RTX 20xx+ | Hive OS | 5 % | [0.2.1.0](https://github.com/minertes/miners/releases/download/swnm-v0.2.1.0/swnmminer-0.2.1.0.tar.gz) |
| Swanomaly (SWNM) | [**swnmminer**](swanomaly/README.md#windows) | NVIDIA RTX 20xx+ | Windows 10/11 | 5 % | [0.2.1.0](https://github.com/minertes/miners/releases/download/swnm-v0.2.1.0/swnmminer-0.2.1.0-windows.zip) |
| Atho (ATHO) | [**athominer**](atho/README.md#hive-os) | NVIDIA GTX 10xx+ | Hive OS | 5 % | [1.0.1.1](https://github.com/minertes/miners/releases/download/atho-v1.0.1.1/athominer-1.0.1.1.tar.gz) |
| Atho (ATHO) | [**athominer**](atho/README.md#windows) | NVIDIA GTX 10xx+ | Windows 10/11 | 5 % | [1.0.1.1](https://github.com/minertes/miners/releases/download/atho-v1.0.1.1/athominer-1.0.1.1-windows.zip) |
| QUBIQOIN (QBQ) | [**qubiqoinkh8**](qubiqoin/README.md) | NVIDIA RTX 20xx+ | Hive OS | 1 % | [1.2.10.2](https://github.com/minertes/miners/releases/download/qbq-v1.2.10.2/qubiqoinkh8-1.2.10.2.tar.gz) |
| PowMachina (POWM) | [**powmachina**](powmachina/README.md) | NVIDIA RTX 20xx+, CPU | Hive OS | 0.25 % | [1.0.3.1](https://github.com/minertes/miners/releases/download/powm-v1.0.3.1/powmachina-1.0.3.1.tar.gz) |
| PowMachina (POWM) | [**powmachina-amd**](powmachina/README.md#amd-cards-test-build-testers-wanted) | AMD Radeon RX 5000 to 9000 | Hive OS | 0.25 % | [1.0.3.1 **TEST**](https://github.com/minertes/miners/releases/download/powm-amd-v1.0.3.1-test/powmachina-amd-1.0.3.1.tar.gz) |
| FearDC (FDCX) | [**fdcxminer**](fdcx/README.md) | NVIDIA / AMD, 6 GB+ | Hive OS | 1 % | [0.21.2.1](https://github.com/minertes/miners/releases/download/fdcx-v0.21.2.1/fdcxminer-0.21.2.1.tar.gz) |
| Genoryn Krypton (GNR) | [**genorynkh8**](genoryn/README.md) | NVIDIA RTX 20xx+ | Hive OS, Linux | 1 % | [1.0.54.7](https://github.com/minertes/miners/releases/download/v1.0.54.7/genorynkh8-1.0.54.7.tar.gz) |
| Genoryn Krypton (GNR) | [**genorynkh8**](genoryn/README.md#quick-start-windows) | NVIDIA RTX 20xx+ | Windows 10/11 | 1 % | [1.0.54.7](https://github.com/minertes/miners/releases/download/v1.0.54.7/genorynkh8-1.0.54.7-windows.zip) |

athominer has only run on RTX 5080 cards so far.

**TEST** = powmachina-amd has never run on a real AMD card. [Testers wanted](powmachina/README.md#amd-cards-test-build-testers-wanted).

Each guide has the flight sheet, measured hashrates, the dev fee and its address, SHA-256 checksums and the changelog.

## Hive OS in three steps

1. Add a wallet with your public address.
2. Create a flight sheet: pool *Configure in miner*, miner **Custom**, and paste the download link above into
   **Installation URL**. The other fields are in the coin's guide.
3. Apply it to the rig.

## What to expect

- **The dev fee is never hidden.** It is stated here and in the coin's guide, and printed in the miner's log.
- **No recovery words, password or wallet file, ever.**
- **The launcher checks the miner's SHA-256** before it starts it.

Something does not work, or you want a miner for another coin? [Open an issue](https://github.com/minertes/miners/issues).

## License

Each package keeps the license of its coin's miner; see the coin's guide.
