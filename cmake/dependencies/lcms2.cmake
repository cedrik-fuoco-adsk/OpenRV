#
# Copyright (C) 2026  Autodesk, Inc. All Rights Reserved.
#
# SPDX-License-Identifier: Apache-2.0
#

# Little CMS: https://www.littlecms.com, sources: https://github.com/mm2/Little-CMS

RV_CREATE_STANDARD_DEPS_VARIABLES("RV_DEPS_LCMS2" "${RV_DEPS_LCMS2_VERSION}" "" "" FORCE_LIB)

# lcms2 ships CMake CONFIG files (lcms2::lcms2) since 2.17. Conan's lcms recipe is mapped to the same names in openrvcore-conanfile.py. Homebrew's little-cms2
# only ships a pkg-config file.
RV_FIND_DEPENDENCY(
  TARGET
  ${_target}
  PACKAGE
  lcms2
  VERSION
  ${_version}
  PKG_CONFIG_NAME
  lcms2
  DEPS_LIST_TARGETS
  lcms2::lcms2
)

SET(_download_url
    "https://github.com/mm2/Little-CMS/releases/download/lcms${_version}/lcms2-${_version}.tar.gz"
)
SET(_download_hash
    ${RV_DEPS_LCMS2_DOWNLOAD_HASH}
)

# lcms2 sets VERSION "<major>.<minor>.0" and SOVERSION 2 on the shared library. MSVC builds get a "d" debug postfix.
IF(NOT RV_TARGET_WINDOWS)
  RV_MAKE_STANDARD_LIB_NAME("lcms2" "${_version_major}.${_version_minor}.0" "SHARED" "")
ELSE()
  RV_MAKE_STANDARD_LIB_NAME("lcms2" "" "SHARED" "d")
ENDIF()

IF(NOT ${_target}_FOUND)
  INCLUDE(${CMAKE_CURRENT_LIST_DIR}/build/lcms2.cmake)

  RV_STAGE_DEPENDENCY_LIBS(TARGET ${_target} LIBNAME ${_libname})

  RV_ADD_IMPORTED_LIBRARY(
    NAME
    lcms2::lcms2
    TYPE
    SHARED
    LOCATION
    ${_libpath}
    SONAME
    ${_libname}
    IMPLIB
    ${_implibpath}
    INCLUDE_DIRS
    ${_include_dir}
    DEPENDS
    ${_target}
    ADD_TO_DEPS_LIST
  )

  IF(RV_TARGET_WINDOWS)
    # Matches the INTERFACE definition in lcms2's exported target so the API is declared dllimport.
    SET_PROPERTY(
      TARGET lcms2::lcms2
      APPEND
      PROPERTY INTERFACE_COMPILE_DEFINITIONS CMS_DLL
    )
  ENDIF()
ELSE()
  IF(NOT TARGET lcms2::lcms2)
    # pkg-config found path (e.g. Homebrew little-cms2): create the imported target from the unversioned library symlink.
    RV_ADD_IMPORTED_LIBRARY(
      NAME
      lcms2::lcms2
      TYPE
      SHARED
      LOCATION
      ${_lib_dir}/${CMAKE_SHARED_LIBRARY_PREFIX}lcms2${CMAKE_SHARED_LIBRARY_SUFFIX}
      INCLUDE_DIRS
      ${_include_dir}
      DEPENDS
      ${_target}
    )
  ENDIF()

  RV_STAGE_DEPENDENCY_LIBS(TARGET ${_target} TARGET_LIBS lcms2::lcms2)
ENDIF()
