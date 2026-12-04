#
# Copyright (C) 2026  Autodesk, Inc. All Rights Reserved.
#
# SPDX-License-Identifier: Apache-2.0
#

# FreeType: https://freetype.org, sources: https://gitlab.freedesktop.org/freetype/freetype

IF(RV_TARGET_LINUX)
  # Qt links the system FreeType on Linux, so use the same one to avoid ODR violations.
  FIND_PACKAGE(Freetype REQUIRED)
  SET(RV_DEPS_FREETYPE_VERSION
      "${FREETYPE_VERSION_STRING}"
      CACHE INTERNAL "" FORCE
  )
ELSE()
  RV_CREATE_STANDARD_DEPS_VARIABLES("RV_DEPS_FREETYPE" "${RV_DEPS_FREETYPE_VERSION}" "" "" FORCE_LIB)

  # FreeType ships CMake CONFIG files (Freetype::Freetype); Homebrew only ships a pkg-config file. Not in conan/packages.yml: Conan has no macOS/Windows-only
  # filter and its generated FindFreetype.cmake would shadow the system FreeType on Linux.
  RV_FIND_DEPENDENCY(
    TARGET
    ${_target}
    PACKAGE
    freetype
    VERSION
    ${_version}
    PKG_CONFIG_NAME
    freetype2
    DEPS_LIST_TARGETS
    Freetype::Freetype
  )

  SET(_download_url
      "https://download.savannah.gnu.org/releases/freetype/freetype-${_version}.tar.xz"
  )
  SET(_download_hash
      ${RV_DEPS_FREETYPE_DOWNLOAD_HASH}
  )

  # FreeType forces a "d" debug postfix on every platform.
  IF(CMAKE_BUILD_TYPE MATCHES "^Debug$")
    SET(_freetype_name
        "freetyped"
    )
  ELSE()
    SET(_freetype_name
        "freetype"
    )
  ENDIF()
  SET(_libname
      ${CMAKE_STATIC_LIBRARY_PREFIX}${_freetype_name}${CMAKE_STATIC_LIBRARY_SUFFIX}
  )
  SET(_libpath
      ${_lib_dir}/${_libname}
  )
  SET(_byproducts
      ${_libpath}
  )

  IF(NOT ${_target}_FOUND)
    INCLUDE(${CMAKE_CURRENT_LIST_DIR}/build/freetype.cmake)

    # Static library: linked into the consumers, nothing to stage.
    RV_ADD_IMPORTED_LIBRARY(
      NAME
      Freetype::Freetype
      TYPE
      STATIC
      LOCATION
      ${_libpath}
      INCLUDE_DIRS
      ${_include_dir}/freetype2
      DEPENDS
      ${_target}
    )
  ELSE()
    IF(NOT TARGET Freetype::Freetype)
      # pkg-config found path (e.g. Homebrew freetype): create the imported target from the unversioned shared library symlink.
      RV_ADD_IMPORTED_LIBRARY(
        NAME
        Freetype::Freetype
        TYPE
        SHARED
        LOCATION
        ${_lib_dir}/${CMAKE_SHARED_LIBRARY_PREFIX}freetype${CMAKE_SHARED_LIBRARY_SUFFIX}
        INCLUDE_DIRS
        ${_include_dir}/freetype2
        DEPENDS
        ${_target}
      )
    ENDIF()

    # Only a shared FreeType has to be staged.
    RV_RESOLVE_IMPORTED_LOCATION(Freetype::Freetype _freetype_location)
    IF(_freetype_location MATCHES "${CMAKE_SHARED_LIBRARY_SUFFIX}$")
      RV_STAGE_DEPENDENCY_LIBS(TARGET ${_target} TARGET_LIBS Freetype::Freetype)
    ENDIF()
  ENDIF()
ENDIF()

# src/pub/FTGL links the plain "freetype" target name.
ADD_LIBRARY(freetype ALIAS Freetype::Freetype)
