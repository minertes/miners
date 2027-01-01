# Building powmachina 1.0.8.1

The package is the official [PowMachina](https://github.com/powmachina/powmachina) miner 1.0.8
(commit `8b29a0609f750e429fd3f45179e505cdc8af4c5c`) plus one patch.

| File | What it is |
|---|---|
| `miner-fee.patch` | the only change to the miner: the 0.5 % dev fee and its tests |
| `hive/` | the Hive OS scripts, as shipped in the package |

The fee itself is in `cmd/powmachina-miner/minerfee.go` (address, 30 seconds of every 100 minutes); the
switching between the two logins is in `internal/miner/feefeed.go`. The source of the GPU plugin is not changed; it is built with CUDA 12.9, see below.

## Tools

Ubuntu 20.04 (glibc 2.31, so the binary runs on Hive OS), its gcc 9.3.0, Go 1.27.4, and
nvcc from CUDA 12.9 for the GPU plugin.

## Miner

```
git clone https://github.com/minertes/miners
git clone https://github.com/powmachina/powmachina
cd powmachina
git checkout 8b29a0609f750e429fd3f45179e505cdc8af4c5c
git apply ../miners/powmachina/source/miner-fee.patch     # skip this line for a miner without the fee
go mod verify
go test -run Fee ./internal/miner ./cmd/powmachina-miner  # about a minute, on an otherwise idle machine; only with the patch
CGO_ENABLED=1 go build -trimpath -buildvcs=false \
  -ldflags="-s -w -buildid= -X main.version=1.0.8 -extldflags '-static-libstdc++ -static-libgcc -Wl,--build-id=none'" \
  -o powmachina-miner ./cmd/powmachina-miner
sha256sum powmachina-miner
```

With the tools above the result is the file in the package, byte for byte:

`bb67812b3e9f56c4da1d1543ad844ebd4cf223fbf644990a1fac113e579c47a8`

Two builds in different directories with separate caches gave this hash. Another gcc version gives a different file.

## GPU plugin

The official plugin carries one kernel per epoch as PTX, built with CUDA 13, which needs driver 580. Here everything is
built with CUDA 12.9. The PTX gets version 8.0, and the optional `used_bytes_mask` hint, which older drivers refuse, is
removed. [`build-plugin.sh`](build-plugin.sh) does this, and stops if one of the 26 kernels does not assemble for a card
generation:

```
cd machinahash-cuda
bash ../../miners/powmachina/source/build-plugin.sh
```

The miner checks every card against its own reference code each time it builds a DAG, whichever plugin it loads.

## Package

Put `powmachina-miner`, `libpowm-cuda.so` and the files of `hive/` in a directory named `powmachina`, then:

```
cd powmachina
chmod 755 powmachina-miner h-*.sh
sha256sum powmachina-miner libpowm-cuda.so > SHA256SUMS
cd ..
tar --owner=0 --group=0 --numeric-owner -czf powmachina-1.0.8.1.tar.gz powmachina
```

The start script refuses to run files that do not match `SHA256SUMS`.

## License

PowMachina is under the BSD 3-Clause license; the patch is under the same license.
