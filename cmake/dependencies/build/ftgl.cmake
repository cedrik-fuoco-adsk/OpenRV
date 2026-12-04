#
# Copyright (C) 2026  Autodesk, Inc. All Rights Reserved.
#
# SPDX-License-Identifier: Apache-2.0
#

# The '_configure_options' list gets reset and initialized in 'RV_CREATE_STANDARD_DEPS_VARIABLES'. FTGL still declares cmake_minimum_required(2.8), which CMake
# 4 rejects without a policy floor.
LIST(APPEND _configure_options "-DCMAKE_POLICY_VERSION_MINIMUM=3.5")
LIST(APPEND _configure_options "-DCMAKE_POSITION_INDEPENDENT_CODE=ON")
LIST(APPEND _configure_options "-DBUILD_SHARED_LIBS=OFF")

# Point FTGL's FindFreetype at the FreeType RV uses. On Linux that is the system FreeType, which FindFreetype finds on its own.
IF(NOT RV_TARGET_LINUX)
  RV_RESOLVE_IMPORTED_LINKER_FILE(Freetype::Freetype _ftgl_freetype_library)
  RV_RESOLVE_IMPORTED_INCLUDE_DIR(Freetype::Freetype _ftgl_freetype_include_dir)
  LIST(APPEND _configure_options "-DFREETYPE_LIBRARY=${_ftgl_freetype_library}")
  LIST(APPEND _configure_options "-DFREETYPE_INCLUDE_DIR_ft2build=${_ftgl_freetype_include_dir}")
  LIST(APPEND _configure_options "-DFREETYPE_INCLUDE_DIR_freetype2=${_ftgl_freetype_include_dir}")
ENDIF()

# The 2.4.0 tag lists a src/FTLibrary.h that doesn't exist (fixed on master), and FreeType 2.13.3+ declares FT_Outline::tags as unsigned char.
SET(_patch_command
    patch -p1 < ${CMAKE_CURRENT_SOURCE_DIR}/patch/ftgl_2.4.0_missing_ftlibrary_header.patch && patch -p1 <
    ${CMAKE_CURRENT_SOURCE_DIR}/patch/ftgl_2.4.0_freetype_unsigned_outline_tags.patch
)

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
  DEPENDS Freetype::Freetype
  PATCH_COMMAND ${_patch_command}
  CONFIGURE_COMMAND ${CMAKE_COMMAND} ${_configure_options}
  BUILD_COMMAND ${_cmake_build_command}
  INSTALL_COMMAND ${_cmake_install_command}
  BUILD_IN_SOURCE FALSE
  BUILD_ALWAYS FALSE
  BUILD_BYPRODUCTS ${_byproducts}
  USES_TERMINAL_BUILD TRUE
)
