#!/bin/env bash

# Define compile function
function compile() {
  # Set environment variables
  export LC_ALL=C

  TANGGAL=$(date +"%Y%m%d-%H")
  export ARCH=arm64
  export KBUILD_BUILD_HOST=Nebula
  export KBUILD_BUILD_USER="HELLINFIX"

 
  # Download clang if not present
  if [[ ! -d "linux-x86" ]]; then
  git clone --branch ks-kernel.lnx.4.0.r15-rel https://git.codelinaro.org/clo/la/kernelplatform/prebuilts-master/clang/host/linux-x86 --depth=1
  fi

  # create output directory and do a clean or dirty build
  read -p "Wanna do dirty build? (Y/N): " build_type
  if [[ $build_type == "N" || $build_type == "n" ]]; then
  echo Deleting out directory and doing clean Build
  rm -rf out && mkdir -p out
  fi
  if [[ $build_type == "Y" || $build_type == "y" ]]; then
  echo Warning :- Doing dirty build
  fi
  if ! [[ $build_type == "Y" || $build_type == "y" ]]; then
  if ! [[ $build_type == "N" || $build_type == "n" ]]; then
  echo Invalid Input , Read carefully before typing
  echo Trying to restart script
  . build.sh && exit
  fi
  fi

  # Build the kernel
  make -j$(nproc --all) O=out ARCH=arm64 spaced_defconfig

  # Add clang bin directory to PATH
  PATH="${PWD}/linux-x86/clang-r510928/bin:${PATH}"

  # Build the kernel with clang and log output
  make -j$(nproc --all) O=out CC="clang" LLVM=1 CONFIG_NO_ERROR_ON_MISMATCH=y 2>&1 | tee build.log
}

# Run functions
compile
