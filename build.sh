#!/bin/bash
DEFCONFIG="vendor/fog-perf_defconfig"
CLANG_DIR="$HOME/toolchain/neutron-clang"
export PATH="$CLANG_DIR/bin:$PATH"
export KBUILD_BUILD_USER="ɴ֟፝͠emesis⦮ ⦯"
export KBUILD_BUILD_HOST="RIVER STONES"
export ARCH=arm64
export SUBARCH=arm64

ZIP_NAME="Columbina-Hyposelenia-少女-$(date +%Y%m%d-%H%M).zip"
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
    -e THINLTO \
    -e LTO_CLANG_THIN \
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
output_final="out/Image.gz"
dtb="out"

if [ -f "$kernel" ]; then
    echo -e "\n====================================="
    echo -e "COMPILE SUCCESSFUL"
    echo -e "-------------------------------------"
    
    if [ -d "$dtb_dir" ] && ls "$dtb_dir"/*.dtb >/dev/null 2>&1; then
        cat "$dtb_dir"/*.dtb > "$dtb/dtb"
        # cat "$kernel" "$dtb/dtb_combined" > "$output_final"
        # echo -e "EXTRACT & MERGE PROCESS SUCCESSFUL!"
        #echo -e "Flash Ready Final Result: $output_final"
    else
        # echo -e "Warning: .dtb file not found in $dtb_dir"
        # echo -e "Failed to create Image.gz-dtb, please check dts configuration."
    fi
    
    if [ -d "$AK3_DIR" ]; then
        echo -e "\n-------------------------------------"
        echo -e "Packing AnyKernel3 Zip..."
        rm -f "$AK3_DIR"/Image* "$AK3_DIR"/dtb* "$AK3_DIR"/*.zip

        cp "$output_final" "$AK3_DIR/Image.gz"
        
        cd "$AK3_DIR" || exit 1
        zip -r9 "$ZIP_NAME" * -x .git README.md *placeholder
        cd - >/dev/null || exit 1
        
        mv "$AK3_DIR/$ZIP_NAME" out/
        rm -f "$AK3_DIR/Image.gz"
        
        echo -e "ZIP Created Successfully: out/$ZIP_NAME"
    else
        echo -e "\nWarning: AnyKernel3 directory ($AK3_DIR) not found! Skipping zip creation."
    fi

        echo -e "-------------------------------------"
    if [ $USE_CCACHE -eq 1 ]; then
        # echo -e "Ccache Status After Build:"
        # ccache -s
    fi
    echo -e "====================================="
    else
    echo -e "\nCompilation Failed!"
    exit 1
    fi
