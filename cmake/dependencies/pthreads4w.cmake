#
# Copyright (C) 2026  Autodesk, Inc. All Rights Reserved.
#
# SPDX-License-Identifier: Apache-2.0
#

# pthreads4w (POSIX threads for Windows, successor of pthreads-win32): https://sourceforge.net/projects/pthreads4w

RV_CREATE_STANDARD_DEPS_VARIABLES("RV_DEPS_PTHREADS4W" "${RV_DEPS_PTHREADS4W_VERSION}" "" "")

# pthreads4w ships no CMake CONFIG files; Conan's pthreads4w recipe provides pthreads4w::pthreads4w.
RV_FIND_DEPENDENCY(
  TARGET
  ${_target}
  PACKAGE
  pthreads4w
  VERSION
  ${_version}
  DEPS_LIST_TARGETS
  pthreads4w::pthreads4w
)

SET(_download_url
    "https://sourceforge.net/projects/pthreads4w/files/pthreads4w-code-v${_version}.zip/download"
)
SET(_download_hash
    ${RV_DEPS_PTHREADS4W_DOWNLOAD_HASH}
)

# "VC" is the C cleanup-style DLL, which matches the default pthread.h consumers get. Debug builds add a "d" suffix.
RV_MAKE_STANDARD_LIB_NAME("pthreadVC${_version_major}" "" "SHARED" "d")

IF(NOT ${_target}_FOUND)
  INCLUDE(${CMAKE_CURRENT_LIST_DIR}/build/pthreads4w.cmake)

  RV_STAGE_DEPENDENCY_LIBS(TARGET ${_target} LIBNAME ${_libname})

  RV_ADD_IMPORTED_LIBRARY(
    NAME
    pthreads4w::pthreads4w
    TYPE
    SHARED
    LOCATION
    ${_libpath}
    IMPLIB
    ${_implibpath}
    INCLUDE_DIRS
    ${_include_dir}
    DEPENDS
    ${_target}
    ADD_TO_DEPS_LIST
  )
ELSE()
  RV_STAGE_DEPENDENCY_LIBS(TARGET ${_target} TARGET_LIBS pthreads4w::pthreads4w)
ENDIF()

# Old win_pthreads target name, kept for backward compatibility. It will be removed eventually.
ADD_LIBRARY(win_pthreads ALIAS pthreads4w::pthreads4w)
