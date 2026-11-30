# SPDX-License-Identifier: BSD-3-Clause
# Offline release-readiness test: bootstrap -> isolated multi-artifact consumer.
cmake_minimum_required(VERSION 3.20)

set(root "${CMAKE_CURRENT_LIST_DIR}/..")
set(work "${CMAKE_CURRENT_BINARY_DIR}/tmp/bootstrap_isolated_consumer")
file(REMOVE_RECURSE "${work}")
file(MAKE_DIRECTORY "${work}/dependency" "${work}/consumer" "${work}/local_repo")

# An actual CMake dependency, built and installed by a separate ExternalProject.
file(WRITE "${work}/dependency/CMakeLists.txt" [=[
cmake_minimum_required(VERSION 3.20)
project(offline_dependency LANGUAGES CXX)
add_library(alpha STATIC alpha.cpp)
add_library(beta STATIC beta.cpp)
install(TARGETS alpha beta ARCHIVE DESTINATION "lib/$<CONFIG>")
]=])
file(WRITE "${work}/dependency/alpha.cpp" "int alpha(){return 19;}\n")
file(WRITE "${work}/dependency/beta.cpp" "int beta(){return 23;}\n")
file(WRITE "${work}/consumer/main.cpp" "int alpha(); int beta(); int main(){return alpha()+beta()==42?0:1;}\n")

# A local Git remote exercises the public standalone bootstrapper's FetchContent
# path, without requiring internet access or relying on a published CppDeps tag.
file(COPY "${root}/bootstrap" "${root}/cmake" DESTINATION "${work}/local_repo")
file(COPY_FILE "${root}/CMakeLists.txt" "${work}/local_repo/CMakeLists.txt")
function(run_git)
  execute_process(COMMAND git -C "${work}/local_repo" ${ARGN}
    RESULT_VARIABLE rc OUTPUT_VARIABLE out ERROR_VARIABLE err)
  if(NOT rc EQUAL 0)
    message(FATAL_ERROR "local Git command failed: git ${ARGN}\n${out}\n${err}")
  endif()
endfunction()
run_git(init)
run_git(config user.name "CppDeps Integration Test")
run_git(config user.email "cppdeps-test@example.invalid")
run_git(add .)
run_git(commit -m fixture)
run_git(tag v-test)

file(TO_CMAKE_PATH "${root}/bootstrap/cppdeps-bootstrap.cmake" bootstrap)
file(TO_CMAKE_PATH "${root}" cppdeps_source)
file(TO_CMAKE_PATH "${work}/dependency" dependency_source)
file(TO_CMAKE_PATH "${work}/local_repo" local_repo)

set(consumer_cmake [=[
cmake_minimum_required(VERSION 3.20)
project(cppdeps_release_consumer LANGUAGES CXX)
include(CTest)
set(DEP_EXAMPLE_SOURCE_DIR "@dependency_source@")
include("@bootstrap@")
cppdeps_add(
  NAME example
  GIT_REPOSITORY https://invalid.invalid/not-used.git
  TAG v1
  ISOLATED
  PROVIDES alpha::alpha beta::beta
  CONFIG_ARTIFACTS
    "Coverage:alpha::alpha=lib/<CONFIG>/libalpha.a"
    "Coverage:beta::beta=lib/<CONFIG>/libbeta.a"
)
cppdeps_install_all()
add_executable(consumer main.cpp)
target_link_libraries(consumer PRIVATE alpha::alpha beta::beta)
add_test(NAME consumer_runs COMMAND "$<TARGET_FILE:consumer>")
]=])
string(CONFIGURE "${consumer_cmake}" consumer_cmake @ONLY)
file(WRITE "${work}/consumer/CMakeLists.txt" "${consumer_cmake}")

# Both tests are offline: one directly loads an existing CppDeps tree, the other
# exercises the local-Git FetchContent path and verifies consumer CTest isolation.
foreach(mode IN ITEMS source_override fetchcontent)
  set(build "${work}/${mode}")
  set(args
    -G "Ninja Multi-Config"
    "-DCMAKE_CONFIGURATION_TYPES:STRING=Coverage"
    "-DBUILD_TESTING:BOOL=ON")
  if(DEFINED ENV{CXX} AND NOT "$ENV{CXX}" STREQUAL "")
    list(APPEND args "-DCMAKE_CXX_COMPILER:FILEPATH=$ENV{CXX}")
  endif()
  if(mode STREQUAL "source_override")
    list(APPEND args "-DCPPDEPS_BOOTSTRAP_SOURCE_DIR:PATH=${cppdeps_source}")
  else()
    list(APPEND args
      "-DCPPDEPS_BOOTSTRAP_GIT_REPOSITORY:STRING=${local_repo}"
      "-DCPPDEPS_BOOTSTRAP_GIT_TAG:STRING=v-test")
  endif()
  execute_process(
    COMMAND "${CMAKE_COMMAND}" ${args} -S "${work}/consumer" -B "${build}"
    RESULT_VARIABLE rc OUTPUT_VARIABLE out ERROR_VARIABLE err)
  if(NOT rc EQUAL 0)
    message(FATAL_ERROR "${mode}: configure failed:\n${out}\n${err}")
  endif()
  execute_process(
    COMMAND "${CMAKE_COMMAND}" --build "${build}" --config Coverage --parallel 2
    RESULT_VARIABLE rc OUTPUT_VARIABLE out ERROR_VARIABLE err)
  if(NOT rc EQUAL 0)
    message(FATAL_ERROR "${mode}: build failed:\n${out}\n${err}")
  endif()
  foreach(lib IN ITEMS alpha beta)
    set(artifact "${build}/_cppdeps/isolated/install/example/lib/Coverage/lib${lib}.a")
    if(NOT EXISTS "${artifact}")
      message(FATAL_ERROR "${mode}: missing isolated artifact '${artifact}'")
    endif()
  endforeach()
  execute_process(
    COMMAND "${CMAKE_CTEST_COMMAND}" --test-dir "${build}" -C Coverage --output-on-failure
    RESULT_VARIABLE rc OUTPUT_VARIABLE out ERROR_VARIABLE err)
  if(NOT rc EQUAL 0)
    message(FATAL_ERROR "${mode}: consumer CTest failed:\n${out}\n${err}")
  endif()
  # CTest's human-readable summary varies by version. Inspect its stable JSON
  # test inventory instead, and require exactly the consumer's own test.
  execute_process(
    COMMAND "${CMAKE_CTEST_COMMAND}" --test-dir "${build}" -C Coverage --show-only=json-v1
    RESULT_VARIABLE list_rc OUTPUT_VARIABLE tests_json ERROR_VARIABLE list_err)
  if(NOT list_rc EQUAL 0)
    message(FATAL_ERROR "${mode}: could not inspect consumer CTest tests:\n${list_err}")
  endif()
  string(JSON test_count ERROR_VARIABLE json_error LENGTH "${tests_json}" tests)
  if(json_error OR NOT test_count EQUAL 1)
    message(FATAL_ERROR
      "${mode}: expected exactly one consumer test, got ${test_count}:\n${tests_json}\n${json_error}")
  endif()
  string(JSON test_name ERROR_VARIABLE json_error GET "${tests_json}" tests 0 name)
  if(json_error OR NOT test_name STREQUAL "consumer_runs")
    message(FATAL_ERROR
      "${mode}: expected only 'consumer_runs', got '${test_name}':\n${tests_json}\n${json_error}")
  endif()
endforeach()

file(REMOVE_RECURSE "${work}")
message(STATUS "bootstrap isolated consumer passed (local override and local Git FetchContent)")
