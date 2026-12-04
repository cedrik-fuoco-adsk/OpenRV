#
# Copyright (C) 2026  Autodesk, Inc. All Rights Reserved.
#
# SPDX-License-Identifier: Apache-2.0
#

# FTGL: https://github.com/frankheckenbach/ftgl (maintained fork of the original SourceForge project)

RV_CREATE_STANDARD_DEPS_VARIABLES("RV_DEPS_FTGL" "${RV_DEPS_FTGL_VERSION}" "" "" FORCE_LIB)

# FTGL's CMake config exports a non-namespaced ftgl target and has no version file. Conan Center has no FTGL recipe, and Homebrew's FTGL 2.1.3 links its own
# shared FreeType, so pkg-config is not used.
RV_FIND_DEPENDENCY(TARGET ${_target} PACKAGE FTGL DEPS_LIST_TARGETS ftgl)

SET(_download_url
    "https://github.com/frankheckenbach/ftgl/archive/refs/tags/v${_version}.tar.gz"
)
SET(_download_hash
    ${RV_DEPS_FTGL_DOWNLOAD_HASH}
)

# FTGL sets a "d" debug postfix on every platform.
IF(CMAKE_BUILD_TYPE MATCHES "^Debug$")
  SET(_ftgl_name
      "ftgld"
  )
ELSE()
  SET(_ftgl_name
      "ftgl"
  )
ENDIF()
SET(_libname
    ${CMAKE_STATIC_LIBRARY_PREFIX}${_ftgl_name}${CMAKE_STATIC_LIBRARY_SUFFIX}
)
SET(_libpath
    ${_lib_dir}/${_libname}
)
SET(_byproducts
    ${_libpath}
)

IF(NOT ${_target}_FOUND)
  INCLUDE(${CMAKE_CURRENT_LIST_DIR}/build/ftgl.cmake)

  # Static library: linked into the consumers, nothing to stage.
  RV_ADD_IMPORTED_LIBRARY(
    NAME
    FTGL::FTGL
    TYPE
    STATIC
    LOCATION
    ${_libpath}
    INCLUDE_DIRS
    ${_include_dir}
    DEPENDS
    ${_target}
  )
  TARGET_LINK_LIBRARIES(
    FTGL::FTGL
    INTERFACE Freetype::Freetype
  )
ELSE()
  ADD_LIBRARY(FTGL::FTGL INTERFACE IMPORTED GLOBAL)
  TARGET_LINK_LIBRARIES(
    FTGL::FTGL
    INTERFACE ftgl Freetype::Freetype
  )

  # Only a shared FTGL has to be staged.
  RV_RESOLVE_IMPORTED_LOCATION(ftgl _ftgl_location)
  IF(_ftgl_location MATCHES "${CMAKE_SHARED_LIBRARY_SUFFIX}$")
    RV_STAGE_DEPENDENCY_LIBS(TARGET ${_target} TARGET_LIBS ftgl)
  ENDIF()
ENDIF()
