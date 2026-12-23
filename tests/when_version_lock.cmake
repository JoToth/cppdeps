# SPDX-License-Identifier: BSD-3-Clause
cmake_minimum_required(VERSION 3.20)
set(lock "${CMAKE_CURRENT_BINARY_DIR}/tmp/when_version.lock.cmake")

# Each process represents a fresh configure using the same lockfile.
if(DEFINED core_tag)
  set(CPPDEPS_LOCKFILE "${lock}" CACHE FILEPATH "" FORCE)
  include("${CMAKE_CURRENT_LIST_DIR}/../cmake/CppDeps.cmake")
  cppdeps_add(NAME core GIT_REPOSITORY "${repo}" TAG "${core_tag}" BUILD NONE)
  cppdeps_add(NAME adapter GIT_REPOSITORY "${repo}" TAG v1.0.0 WHEN core.version < 2)
  cppdeps_add(NAME adapter GIT_REPOSITORY "${repo}" TAG v2.0.0 WHEN core.version >= 2)
  cppdeps_add(NAME unrelated GIT_REPOSITORY "${repo}" COMMIT 123 BUILD NONE)
  cppdeps_resolve_all(WRITE_LOCKFILE)
  return()
endif()

include("${CMAKE_CURRENT_LIST_DIR}/git_helpers.cmake")
cppdeps_test_make_repo(version_repo v1 v2)
file(REMOVE "${lock}")

function(check_lock tag mode expected)
  set(flags "")
  if(NOT mode STREQUAL "NORMAL")
    list(APPEND flags "-DCPPDEPS_${mode}=ON")
  endif()
  execute_process(
    COMMAND "${CMAKE_COMMAND}" "-Drepo=${version_repo}" "-Dcore_tag=${tag}"
      ${flags} -P "${CMAKE_CURRENT_LIST_FILE}"
    RESULT_VARIABLE rc OUTPUT_VARIABLE out ERROR_VARIABLE err)
  if(expected STREQUAL "reject")
    if(rc EQUAL 0 OR NOT err MATCHES "CORE: lockfile does not match")
      message(FATAL_ERROR "${mode} should reject the stale core lock: ${out}${err}")
    endif()
    return()
  endif()
  if(NOT rc EQUAL 0)
    message(FATAL_ERROR "${mode} failed for ${tag}: ${out}${err}")
  endif()
  include("${lock}")
  if(NOT CPPDEPS_LOCK_CORE_COMMIT STREQUAL expected OR
     NOT CPPDEPS_LOCK_ADAPTER_COMMIT STREQUAL expected OR
     DEFINED CPPDEPS_LOCK_UNRELATED_CHOICE)
    message(FATAL_ERROR "${mode}: expected ${tag} (${expected}) for both dependencies, got core=${CPPDEPS_LOCK_CORE_COMMIT}, adapter=${CPPDEPS_LOCK_ADAPTER_COMMIT}")
  endif()
endfunction()

check_lock(v1.0.0 NORMAL "${v1}")
check_lock(v2.0.0 NORMAL "${v2}")
check_lock(v1.0.0 STRICT_LOCK reject)
check_lock(v1.0.0 OFFLINE reject)
check_lock(v2.0.0 STRICT_LOCK "${v2}")
check_lock(v2.0.0 OFFLINE "${v2}")

# Simulate a v1.2.0 entry without a fingerprint for the unconditional core.
file(STRINGS "${lock}" lines)
list(FILTER lines EXCLUDE REGEX "CPPDEPS_LOCK_CORE_CHOICE")
list(JOIN lines "\n" legacy)
file(WRITE "${lock}" "${legacy}\n")
check_lock(v2.0.0 STRICT_LOCK reject)
check_lock(v2.0.0 OFFLINE reject)
check_lock(v2.0.0 NORMAL "${v2}")
check_lock(v2.0.0 STRICT_LOCK "${v2}")
