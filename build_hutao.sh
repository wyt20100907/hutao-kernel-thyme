#!/bin/bash
# 4.19.325-cip326-hutao-perf builder for thyme (Xiaomi 10S)
# Usage: bash build_hutao.sh [miui|aosp]
set -e
OS_TYPE="${1:-miui}"
OUT_DIR="out_${OS_TYPE}"
export PATH="$HOME/zyc-clang/bin:${PATH}"
export ARCH=arm64 SUBARCH=arm64

MK=(-j"$(nproc)" O="${OUT_DIR}" ARCH=arm64 SUBARCH=arm64 LLVM=1 LLVM_IAS=1
  CC="ccache clang" HOSTCC="ccache clang"
  CROSS_COMPILE=aarch64-linux-gnu- CROSS_COMPILE_ARM32=arm-linux-gnueabi-)

# SukiSU Nova (builtin)
if [ ! -d KernelSU/kernel ]; then
  echo "[*] Integrating SukiSU Nova (builtin) ..."
  if ! (curl -LSs "https://git.zako.shirkneko.top:20004/shirkneko/SukiSU/raw/branch/main/kernel/setup.sh" | bash -s builtin); then
    git clone --depth 1 -b builtin https://git.zako.shirkneko.top:20004/shirkneko/SukiSU KernelSU
    ln -sfn ../KernelSU/kernel drivers/kernelsu
    grep -q 'obj-$(CONFIG_KSU) += kernelsu/' drivers/Makefile || echo 'obj-$(CONFIG_KSU) += kernelsu/' >> drivers/Makefile
    grep -q 'drivers/kernelsu/Kconfig' drivers/Kconfig || sed -i '/endmenu/i source "drivers/kernelsu/Kconfig"' drivers/Kconfig
  fi
fi

make "${MK[@]}" thyme_defconfig

scripts/config --file "${OUT_DIR}/.config" -e KSU -d KPM -e THREAD_INFO_IN_TASK -e KSU_SUSFS \
  -e KALLSYMS -e KALLSYMS_ALL -e KPROBES -e OVERLAY_FS

if [ "$OS_TYPE" == "miui" ]; then
  scripts/config --file "${OUT_DIR}/.config" \
    --set-str STATIC_USERMODEHELPER_PATH /system/bin/micd \
    -e PERF_CRITICAL_RT_TASK -e SF_BINDER -e MIGT -e MIGT_ENERGY_MODEL \
    -e MIHW -e PACKAGE_RUNTIME_INFO -e BINDER_OPT -e KPERFEVENTS -e PERF_HUMANTASK \
    -d LTO_CLANG -e LTO_NONE -d SHADOW_CALL_STACK -e XIAOMI_MIUI -d MI_MEMORY_SYSFS \
    -e TASK_DELAY_ACCT -e MIUI_ZRAM_MEMORY_TRACKING -e PERF_HELPER -e BOOTUP_RECLAIM \
    -e MI_RECLAIM -e RTMM -e MILLET_CGROUP -e MILLET_SIG -e MILLET_BINDER -e MILLET_PKG \
    -e MILLET_BINDER_GKI -e MILLET_CORE -e MILLET_HS -e BINDER_PRIO \
    -d REKERNEL -d REKERNEL_NETWORK
else
  scripts/config --file "${OUT_DIR}/.config" -e REKERNEL -e REKERNEL_NETWORK
fi

make "${MK[@]}" olddefconfig
echo "[*] Building ..."
make "${MK[@]}"
echo "[+] Done: ${OUT_DIR}/arch/arm64/boot/Image"
