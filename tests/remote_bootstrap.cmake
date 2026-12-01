cmake_minimum_required(VERSION 3.20)

get_filename_component(_root "${CMAKE_CURRENT_LIST_DIR}/.." ABSOLUTE)

# Read the expected version from this source checkout. This verifies the
# bootstrapper's exported version without hardcoding a release number.
file(STRINGS "${_root}/cmake/CppDeps.cmake" _version_line
  REGEX "^set\\(CPPDEPS_VERSION \"[^\"]+\"\\)$")
if(NOT _version_line MATCHES "^set\\(CPPDEPS_VERSION \"([^\"]+)\"\\)$")
  message(FATAL_ERROR "Could not determine expected CPPDEPS_VERSION from module")
endif()
set(_expected_version "${CMAKE_MATCH_1}")

set(CPPDEPS_BOOTSTRAP_SOURCE_DIR "${_root}" CACHE PATH "" FORCE)
include("${_root}/bootstrap/cppdeps-bootstrap.cmake")

if(NOT COMMAND cppdeps_add)
  message(FATAL_ERROR "standalone bootstrapper did not load cppdeps_add")
endif()

if(NOT CPPDEPS_VERSION STREQUAL _expected_version)
  message(FATAL_ERROR
    "cppdeps version mismatch: expected '${_expected_version}', got '${CPPDEPS_VERSION}'")
endif()
message(STATUS "remote bootstrap test passed")
