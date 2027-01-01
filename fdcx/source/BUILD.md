# Building fdcxminer for HiveOS

Reproduces the `fdcxminer` binary of the HiveOS package (Linux x86_64, glibc 2.29 or newer).

Build host: Ubuntu 20.04 (focal), x86_64.

```sh
apt-get install -y build-essential gcc-10 g++-10 cmake ninja-build pkg-config python3 git ca-certificates curl make patch xz-utils

git clone https://github.com/fdcx-chain/fdcx-miner
cd fdcx-miner
git checkout 3b5ea886f1d0b6767ae6de3fc7a03028dd992764   # 0.21.2: 0.21.1 + TLS + pool message safety
git submodule update --init    # fdcx-hash at ab0d3b0191737cbf38b5b7f6ed4e024221e926e7

git apply ../dev-fee.patch

# dependencies (boost, jsoncpp, OpenSSL 3.5.9, OpenCL headers/ICD) from their official archives, sha256-checked
make -C depends HOST=x86_64-pc-linux-gnu CC=gcc-10 CXX=g++-10 -j"$(nproc)"

cmake -S . -B build/linux -G Ninja -DCMAKE_BUILD_TYPE=Release -DAPICORE=OFF \
  -DCMAKE_TOOLCHAIN_FILE=$PWD/depends/x86_64-pc-linux-gnu/toolchain.cmake \
  -DCMAKE_EXE_LINKER_FLAGS="-static-libstdc++ -static-libgcc"
cmake --build build/linux
# result: build/linux/fdcxminer/fdcxminer  (needs libOpenCL.so.1 from the GPU driver)
```

To build without the developer fee, skip `dev-fee.patch`.

License: GNU GPL v3, same as upstream ethminer / fdcx-miner.
