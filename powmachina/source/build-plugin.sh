#!/bin/bash
# Builds libpowm-cuda.so in powmachina/machinahash-cuda with nvcc from CUDA 12.9. Result: bin/libpowm-cuda.so
set -euo pipefail
mkdir -p bin/epoch
g++ -O2 -std=c++17 -o bin/epoch/pack tools/pack.cpp
n=$(sed -n 's/^#define PMC_EPOCH_COUNT //p' plugin/epoch_ops.h)
seq 0 $((n-1)) | xargs -P 8 -I{} nvcc -O3 -std=c++17 -ptx -arch=compute_75 -DMH_EPOCH_INDEX={} -o bin/epoch/e{}.ptx plugin/epoch_kernel.cu
# used_bytes_mask is an optional hint of PTX 8.3; the program is the same without it
sed -i 's/^\.version .*/.version 8.0/; /\.pragma "used_bytes_mask/d' bin/epoch/e*.ptx
# every kernel has to assemble under its new version line, for old and new cards
ok() {
    for a in sm_75 sm_80 sm_86 sm_89 sm_90 sm_120; do
        ptxas -arch=$a -O1 -o /dev/null bin/epoch/e$1.ptx || { echo "e$1 $a refused"; exit 255; }
    done
}
export -f ok
seq 0 $((n-1)) | xargs -P 8 -I{} bash -c 'ok {}'
ptx=(); for ((e = 0; e < n; e++)); do ptx+=(bin/epoch/e$e.ptx); done
bin/epoch/pack plugin/epoch_pack.h "${ptx[@]}"
arch=""; for a in 75 80 86 89 90 120; do arch="$arch -gencode arch=compute_$a,code=sm_$a"; done
nvcc -O3 -std=c++17 $arch -gencode arch=compute_120,code=compute_120 -shared -Xcompiler -fPIC -cudart static \
    -DPOWM_EPOCH_PACK -o bin/libpowm-cuda.so plugin/powm_cuda.cu
strip --strip-unneeded bin/libpowm-cuda.so
