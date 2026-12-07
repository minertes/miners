# Building fdcxminer for HiveOS

Reproduces the `fdcxminer` binary of the HiveOS package (Linux x86_64, glibc 2.31).

Build host: Ubuntu 20.04 (focal), x86_64.

```sh
apt-get install -y build-essential gcc-10 g++-10 cmake ninja-build pkg-config python3 git ca-certificates curl make patch xz-utils

git clone https://github.com/fdcx-chain/fdcx-miner
cd fdcx-miner
git checkout 0.20.0            # commit 04c251b5d62065530418b2830878bcbc7a4b8228
git submodule update --init    # fdcx-hash at 413684a50c87b740e702db44eae513e89ff96769

git apply ../01-nonce-split.patch
git apply ../02-dev-fee.patch

# dependencies (boost, jsoncpp, OpenCL headers/ICD) from their official archives, sha256-checked
make -C depends HOST=x86_64-pc-linux-gnu CC=gcc-10 CXX=g++-10 -j"$(nproc)"

cmake -S . -B build/linux -G Ninja -DCMAKE_BUILD_TYPE=Release -DAPICORE=OFF \
  -DCMAKE_TOOLCHAIN_FILE=$PWD/depends/x86_64-pc-linux-gnu/toolchain.cmake \
  -DCMAKE_EXE_LINKER_FLAGS="-static-libstdc++ -static-libgcc"
cmake --build build/linux
# result: build/linux/fdcxminer/fdcxminer  (needs libOpenCL.so.1 from the GPU driver)
```

To build without the developer fee, skip `02-dev-fee.patch`.

License: GNU GPL v3, same as upstream ethminer / fdcx-miner.
