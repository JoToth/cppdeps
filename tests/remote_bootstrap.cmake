cmake_minimum_required(VERSION 3.20)

get_filename_component(_root "${CMAKE_CURRENT_LIST_DIR}/.." ABSOLUTE)

# CTest passes the project version independently of the bootstrapped module.
if(NOT DEFINED EXPECTED_VERSION)
  file(STRINGS "${_root}/CMakeLists.txt" project_line REGEX "^project[(]CppDeps VERSION ")
  if(NOT project_line MATCHES "VERSION ([0-9]+[.][0-9]+[.][0-9]+)")
    message(FATAL_ERROR "Could not read the CppDeps project version")
  endif()
  set(EXPECTED_VERSION "${CMAKE_MATCH_1}")
endif()

set(CPPDEPS_BOOTSTRAP_SOURCE_DIR "${_root}" CACHE PATH "" FORCE)
include("${_root}/bootstrap/cppdeps-bootstrap.cmake")

if(NOT COMMAND cppdeps_add)
  message(FATAL_ERROR "standalone bootstrapper did not load cppdeps_add")
endif()

if(NOT CPPDEPS_VERSION STREQUAL EXPECTED_VERSION)
  message(FATAL_ERROR
    "cppdeps version mismatch: expected '${EXPECTED_VERSION}', got '${CPPDEPS_VERSION}'")
endif()
message(STATUS "remote bootstrap test passed")
