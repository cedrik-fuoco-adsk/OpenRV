#
# Copyright (C) 2026  Autodesk, Inc. All Rights Reserved.
#
# SPDX-License-Identifier: Apache-2.0
#

# The '_configure_options' list gets reset and initialized in 'RV_CREATE_STANDARD_DEPS_VARIABLES'. RV only renders TrueType/OpenType fonts, so every optional
# dependency is disabled and the static library has no transitive link dependencies (gzip support falls back to FreeType's internal zlib).
LIST(APPEND _configure_options "-DCMAKE_INSTALL_LIBDIR=lib")
LIST(APPEND _configure_options "-DCMAKE_POSITION_INDEPENDENT_CODE=ON")
LIST(APPEND _configure_options "-DBUILD_SHARED_LIBS=OFF")
LIST(APPEND _configure_options "-DFT_DISABLE_ZLIB=TRUE")
LIST(APPEND _configure_options "-DFT_DISABLE_BZIP2=TRUE")
LIST(APPEND _configure_options "-DFT_DISABLE_PNG=TRUE")
LIST(APPEND _configure_options "-DFT_DISABLE_HARFBUZZ=TRUE")
LIST(APPEND _configure_options "-DFT_DISABLE_BROTLI=TRUE")
LIST(APPEND _configure_options "-DFT_DISABLE_HVF=TRUE")

EXTERNALPROJECT_ADD(
  ${_target}
  URL ${_download_url}
  URL_MD5 ${_download_hash}
  DOWNLOAD_NAME ${_target}_${_version}.tar.xz
  DOWNLOAD_DIR ${RV_DEPS_DOWNLOAD_DIR}
  DOWNLOAD_EXTRACT_TIMESTAMP TRUE
  SOURCE_DIR ${_source_dir}
  BINARY_DIR ${_build_dir}
  INSTALL_DIR ${_install_dir}
  CONFIGURE_COMMAND ${CMAKE_COMMAND} ${_configure_options}
  BUILD_COMMAND ${_cmake_build_command}
  INSTALL_COMMAND ${_cmake_install_command}
  BUILD_IN_SOURCE FALSE
  BUILD_ALWAYS FALSE
  BUILD_BYPRODUCTS ${_byproducts}
  USES_TERMINAL_BUILD TRUE
)
