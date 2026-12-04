#
# Copyright (C) 2026  Autodesk, Inc. All Rights Reserved.
#
# SPDX-License-Identifier: Apache-2.0
#

# The '_configure_options' list gets reset and initialized in 'RV_CREATE_STANDARD_DEPS_VARIABLES'. Only the shared library is built: no tools, tests, image
# format support (tools only), or GPL plugins.
LIST(APPEND _configure_options "-DCMAKE_INSTALL_LIBDIR=lib")
LIST(APPEND _configure_options "-DLCMS2_BUILD_SHARED=ON")
LIST(APPEND _configure_options "-DLCMS2_BUILD_STATIC=OFF")
LIST(APPEND _configure_options "-DLCMS2_BUILD_TOOLS=OFF")
LIST(APPEND _configure_options "-DLCMS2_BUILD_TESTS=OFF")
LIST(APPEND _configure_options "-DLCMS2_WITH_JPEG=OFF")
LIST(APPEND _configure_options "-DLCMS2_WITH_TIFF=OFF")
LIST(APPEND _configure_options "-DLCMS2_WITH_ZLIB=OFF")
LIST(APPEND _configure_options "-DLCMS2_WITH_FASTFLOAT=OFF")
LIST(APPEND _configure_options "-DLCMS2_WITH_THREADED_PLUGIN=OFF")

EXTERNALPROJECT_ADD(
  ${_target}
  URL ${_download_url}
  URL_MD5 ${_download_hash}
  DOWNLOAD_NAME ${_target}_${_version}.tar.gz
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
