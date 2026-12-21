# Building powmachina 1.0.3.1

The package is the official [PowMachina](https://github.com/powmachina/powmachina) miner 1.0.3
(commit `f1478729ad99de42eb7afc86255e7ed704ea8d85`) plus one patch.

| File | What it is |
|---|---|
| `miner-fee.patch` | the only change to the miner: the 0.25 % dev fee and its tests |
| `hive/` | the Hive OS scripts, as shipped in the package |

The fee itself is in `cmd/powmachina-miner/minerfee.go` (address, 15 seconds of every 100 minutes); the
switching between the two logins is in `internal/miner/feefeed.go`. The GPU plugin is not changed.

## Tools

Ubuntu 20.04 (glibc 2.31, so the binary runs on Hive OS), its gcc 9.3.0, Go 1.27.4, and
nvcc from CUDA 12.9 for the GPU plugin.

## Miner

```
git clone https://github.com/minertes/miners
git clone https://github.com/powmachina/powmachina
cd powmachina
git checkout f1478729ad99de42eb7afc86255e7ed704ea8d85
git apply ../miners/powmachina/source/miner-fee.patch     # skip this line for a miner without the fee
go mod verify
go test -run Fee ./internal/miner ./cmd/powmachina-miner  # about a minute, on an otherwise idle machine; only with the patch
CGO_ENABLED=1 go build -trimpath -buildvcs=false \
  -ldflags="-s -w -buildid= -X main.version=1.0.3 -extldflags '-static-libstdc++ -static-libgcc -Wl,--build-id=none'" \
  -o powmachina-miner ./cmd/powmachina-miner
sha256sum powmachina-miner
```

With the tools above the result is the file in the package, byte for byte:

`dd7a26cc9a67a446e5426dd332fbcd651afaac37d5d95b0a3ce06731ae985644`

Two builds in different directories with separate caches gave this hash. Another gcc version gives a different file.

## GPU plugin

```
cd machinahash-cuda
nvcc -O3 -std=c++17 \
  -gencode arch=compute_75,code=sm_75 -gencode arch=compute_80,code=sm_80 -gencode arch=compute_86,code=sm_86 \
  -gencode arch=compute_89,code=sm_89 -gencode arch=compute_90,code=sm_90 -gencode arch=compute_120,code=sm_120 \
  -gencode arch=compute_120,code=compute_120 \
  -shared -Xcompiler -fPIC -cudart static -o libpowm-cuda.so plugin/powm_cuda.cu
```

The hash of the plugin was not checked for repeatability. The miner checks every card against its own
reference code each time it builds a DAG, whichever plugin it loads.

## Package

Put `powmachina-miner`, `libpowm-cuda.so` and the files of `hive/` in a directory named `powmachina`, then:

```
cd powmachina
chmod 755 powmachina-miner h-*.sh
sha256sum powmachina-miner libpowm-cuda.so > SHA256SUMS
cd ..
tar --owner=0 --group=0 --numeric-owner -czf powmachina-1.0.3.1.tar.gz powmachina
```

The start script refuses to run files that do not match `SHA256SUMS`.

## License

PowMachina is under the BSD 3-Clause license; the patch is under the same license.
