#!/bin/bash

set -exo pipefail

if [[ "${target_platform}" == osx-* ]]; then
  # See https://conda-forge.org/docs/maintainer/knowledge_base.html#newer-c-features-with-old-sdk
  CXXFLAGS="${CXXFLAGS} -D_LIBCPP_DISABLE_AVAILABILITY"
fi

# Workaround for fx/gltf.h:70:13: error: narrowing conversion of '-1' from 'int' to 'char' [-Wnarrowing]
if [[ "${target_platform}" == *aarch64 || "${target_platform}" == *ppc64le ]]; then
  CXXFLAGS="${CXXFLAGS} -Wno-narrowing"
fi

if [[ "${target_platform}" == *ppc64le ]]; then
  CXXFLAGS="${CXXFLAGS} -DNO_WARN_X86_INTRINSICS"
fi

# Disable IO_USD on macOS or when openusd is not available
if [[ "${target_platform}" == osx-* ]]; then
  MOMENTUM_BUILD_IO_USD=OFF
elif [[ -d "${PREFIX}/include/pxr" ]]; then
  # openusd is available (check for pxr headers)
  MOMENTUM_BUILD_IO_USD=ON
else
  MOMENTUM_BUILD_IO_USD=OFF
fi

cmake $SRC_DIR \
  $CMAKE_ARGS \
  -G Ninja \
  -B build \
  -DBUILD_SHARED_LIBS=ON \
  -DCMAKE_BUILD_TYPE=Release \
  -DMOMENTUM_BUILD_EXAMPLES=ON \
  -DMOMENTUM_BUILD_IO_USD=$MOMENTUM_BUILD_IO_USD \
  -DMOMENTUM_BUILD_PYMOMENTUM=OFF \
  -DMOMENTUM_BUILD_TESTING=OFF \
  -DMOMENTUM_ENABLE_SIMD=OFF \
  -DMOMENTUM_INSTALL_EXAMPLES=ON \
  -DMOMENTUM_USE_SYSTEM_MDSPAN=ON \
  -DMOMENTUM_USE_SYSTEM_PYBIND11=OFF \
  -DMOMENTUM_USE_SYSTEM_RERUN_CPP_SDK=ON \
  -DFETCHCONTENT_SOURCE_DIR_UFBX="${SRC_DIR}/ufbx"

cmake --build build --parallel
cmake --build build --parallel --target install
