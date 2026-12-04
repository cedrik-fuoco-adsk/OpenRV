#
# Copyright (C) 2026  Autodesk, Inc. All Rights Reserved.
#
# SPDX-License-Identifier: Apache-2.0
#

# pthreads4w only ships nmake/GNU makefiles. Its 'install' target also copies static libraries we don't build, so the DLL, import library and public headers are
# copied by hand.
IF(CMAKE_BUILD_TYPE MATCHES "^Debug$")
  SET(_pthreads4w_nmake_target
      "VC-debug"
  )
ELSE()
  SET(_pthreads4w_nmake_target
      "VC"
  )
ENDIF()

EXTERNALPROJECT_ADD(
  ${_target}
  URL ${_download_url}
  URL_MD5 ${_download_hash}
  DOWNLOAD_NAME ${_target}_${_version}.zip
  DOWNLOAD_DIR ${RV_DEPS_DOWNLOAD_DIR}
  DOWNLOAD_EXTRACT_TIMESTAMP TRUE
  SOURCE_DIR ${_source_dir}
  INSTALL_DIR ${_install_dir}
  CONFIGURE_COMMAND ""
  BUILD_COMMAND nmake /nologo ${_pthreads4w_nmake_target}
  INSTALL_COMMAND ${CMAKE_COMMAND} -E make_directory ${_bin_dir} ${_lib_dir} ${_include_dir}
  COMMAND ${CMAKE_COMMAND} -E copy ${_source_dir}/${_libname} ${_bin_dir}
  COMMAND ${CMAKE_COMMAND} -E copy ${_source_dir}/${_implibname} ${_lib_dir}
  COMMAND ${CMAKE_COMMAND} -E copy ${_source_dir}/_ptw32.h ${_source_dir}/pthread.h ${_source_dir}/sched.h ${_source_dir}/semaphore.h ${_include_dir}
  BUILD_IN_SOURCE TRUE
  BUILD_ALWAYS FALSE
  BUILD_BYPRODUCTS ${_libpath} ${_implibpath}
  USES_TERMINAL_BUILD TRUE
)
