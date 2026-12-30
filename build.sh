#!/bin/bash
DEFCONFIG="vendor/fog-perf_defconfig"
CLANG_DIR="$HOME/toolchain/neutron-clang"
export PATH="$CLANG_DIR/bin:$PATH"
export KBUILD_BUILD_USER="ɴ֟፝͠emesis⦮ ⦯"
export KBUILD_BUILD_HOST="RIVER STONES"
export ARCH=arm64
export SUBARCH=arm64
export PATH="$CLANG_DIR/bin:$RUST_DIR:$PATH"

ZIP_NAME="Columbina-Hyposelenia-QC-少女-$(date +%Y%m%d-%H%M).zip"
AK3_DIR="$(pwd)/../anykernel"

export KCFLAGS="-Wno-error -Wno-unused-variable -Wno-unused-function -Wno-pointer-sign -Wno-address-of-packed-member"

mkdir -p out
echo -e "\nGenerating defconfig: $DEFCONFIG"

make O=out \
     ARCH=arm64 \
     SUBARCH=arm64 \
     CC=clang \
     LLVM=1 \
     LLVM_IAS=1 \
     LD=ld.lld \
     $DEFCONFIG

./scripts/config --file out/.config \
    -d LTO_NONE \
    -e LTO_CLANG \
    -d THINLTO \
    -d LTO_CLANG_THIN \
    -e RELR

make O=out \
     ARCH=arm64 \
     SUBARCH=arm64 \
     CC=clang \
     LLVM=1 \
     LLVM_IAS=1 \
     LD=ld.lld \
     olddefconfig

CORES=$(nproc --all)
COMPILER_CC="clang"
    
make -j$CORES O=out \
     ARCH=arm64 \
     SUBARCH=arm64 \
     LLVM=1 \
     LLVM_IAS=1 \
     LD=ld.lld \
     AR=llvm-ar \
     NM=llvm-nm \
     OBJCOPY=llvm-objcopy \
     OBJDUMP=llvm-objdump \
     STRIP=llvm-strip \
     CC="$COMPILER_CC" \
     HOSTCC="clang" \
     HOSTCXX="clang++" \
     HOSTLD="ld.lld" \
     CLANG_TRIPLE=aarch64-linux-gnu- \
     CROSS_COMPILE=aarch64-linux-gnu- \
     CROSS_COMPILE_COMPAT=arm-linux-gnueabi- \
     Image.gz dtbs

kernel="out/arch/arm64/boot/Image.gz"
dtb_dir="out/arch/arm64/boot/dts/vendor/qcom"
dtb="out"

if [ -f "$kernel" ]; then
    echo -e "\n====================================="
    echo -e "COMPILE SUCCESSFUL"
    echo -e "-------------------------------------"

    cat "$dtb_dir"/*.dtb > "$dtb/dtb"
    cp "$kernel" "$AK3_DIR/Image.gz"
    cp "$dtb/dtb" "$AK3_DIR/dtb"
    cd "$AK3_DIR" || exit 1
    zip -r9 "$ZIP_NAME" * -x .git README.md *placeholder
    cd - >/dev/null || exit 1
    mv "$AK3_DIR/$ZIP_NAME" out/
fi
