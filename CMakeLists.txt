cmake_minimum_required(VERSION 3.20)
project(CppDeps VERSION 1.2.1 LANGUAGES NONE)

if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  include(CTest)
endif()

if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR
   AND BUILD_TESTING)
  add_test(NAME cppdeps_when_version_lock
    COMMAND ${CMAKE_COMMAND} -P ${CMAKE_CURRENT_LIST_DIR}/tests/when_version_lock.cmake
  )
  add_test(NAME cppdeps_when_target COMMAND ${CMAKE_COMMAND}
    -S ${CMAKE_CURRENT_LIST_DIR}/tests/when_target -B ${CMAKE_CURRENT_BINARY_DIR}/tmp/when_target
    -DBUILD_TESTING=ON)
  add_test(NAME cppdeps_when COMMAND ${CMAKE_COMMAND} -P ${CMAKE_CURRENT_LIST_DIR}/tests/when.cmake)
  add_test(NAME cppdeps_syntax
    COMMAND ${CMAKE_COMMAND} -P ${CMAKE_CURRENT_LIST_DIR}/tests/syntax.cmake
  )
  add_test(NAME cppdeps_git_integration
    COMMAND ${CMAKE_COMMAND} -P ${CMAKE_CURRENT_LIST_DIR}/tests/git_integration.cmake
  )
  add_test(NAME cppdeps_lockfile_roundtrip
    COMMAND ${CMAKE_COMMAND} -P ${CMAKE_CURRENT_LIST_DIR}/tests/lockfile_roundtrip.cmake
  )
  add_test(NAME cppdeps_cli_override
    COMMAND ${CMAKE_COMMAND} -P ${CMAKE_CURRENT_LIST_DIR}/tests/cli_override.cmake
  )
  add_test(NAME cppdeps_conflict_fail
    COMMAND ${CMAKE_COMMAND} -P ${CMAKE_CURRENT_LIST_DIR}/tests/conflict_fail.cmake
  )
  add_test(NAME cppdeps_path_normalization
    COMMAND ${CMAKE_COMMAND} -P ${CMAKE_CURRENT_LIST_DIR}/tests/path_normalization.cmake
  )
  add_test(NAME cppdeps_remote_bootstrap
    COMMAND ${CMAKE_COMMAND} "-DEXPECTED_VERSION=${PROJECT_VERSION}"
      -P ${CMAKE_CURRENT_LIST_DIR}/tests/remote_bootstrap.cmake
  )
  add_test(NAME cppdeps_bootstrap_latest_tag
    COMMAND ${CMAKE_COMMAND} -P ${CMAKE_CURRENT_LIST_DIR}/tests/bootstrap_latest_tag.cmake
  )
  add_test(NAME cppdeps_bootstrap_fetch_integration
    COMMAND "${CMAKE_COMMAND}"
      "-DCPPDEPS_TEST_GENERATOR=${CMAKE_GENERATOR}"
      -P "${CMAKE_CURRENT_LIST_DIR}/tests/bootstrap_fetch_integration.cmake"
  )
  add_test(NAME cppdeps_local_override_offline
    COMMAND ${CMAKE_COMMAND} -P ${CMAKE_CURRENT_LIST_DIR}/tests/local_override_offline.cmake
  )
  add_test(NAME cppdeps_dirty_checkout
    COMMAND ${CMAKE_COMMAND} -P ${CMAKE_CURRENT_LIST_DIR}/tests/dirty_checkout.cmake
  )
  add_test(NAME cppdeps_isolated_integration
    COMMAND "${CMAKE_COMMAND}"
      "-DCPPDEPS_TEST_GENERATOR=${CMAKE_GENERATOR}"
      -P "${CMAKE_CURRENT_LIST_DIR}/tests/isolated_integration.cmake"
  )
  add_test(NAME cppdeps_isolated_custom_command
    COMMAND "${CMAKE_COMMAND}"
      "-DCPPDEPS_TEST_GENERATOR=${CMAKE_GENERATOR}"
      -P "${CMAKE_CURRENT_LIST_DIR}/tests/isolated_custom_command.cmake"
  )
  add_test(NAME cppdeps_isolated_artifact_contract
    COMMAND "${CMAKE_COMMAND}"
      -P "${CMAKE_CURRENT_LIST_DIR}/tests/isolated_artifact_contract.cmake"
  )
  add_test(NAME cppdeps_isolated_multi_artifact
    COMMAND "${CMAKE_COMMAND}"
      "-DCPPDEPS_TEST_GENERATOR=${CMAKE_GENERATOR}"
      -P "${CMAKE_CURRENT_LIST_DIR}/tests/isolated_multi_artifact.cmake"
  )
  add_test(NAME cppdeps_isolated_multi_artifact_contract
    COMMAND "${CMAKE_COMMAND}"
      "-DCPPDEPS_TEST_GENERATOR=${CMAKE_GENERATOR}"
      -P "${CMAKE_CURRENT_LIST_DIR}/tests/isolated_multi_artifact_contract.cmake"
  )
  # These two legacy script tests launch nested cmake without -G.
  # Carry the configured parent generator through their process environment.
  set_tests_properties(
    cppdeps_bootstrap_fetch_integration
    cppdeps_isolated_artifact_contract
    PROPERTIES ENVIRONMENT "CMAKE_GENERATOR=${CMAKE_GENERATOR}"
  )
  add_test(NAME cppdeps_isolated_config_artifacts
    COMMAND "${CMAKE_COMMAND}"
      -P "${CMAKE_CURRENT_LIST_DIR}/tests/isolated_config_artifacts.cmake"
  )
  add_test(NAME cppdeps_isolated_config_artifacts_contract
    COMMAND "${CMAKE_COMMAND}"
      -P "${CMAKE_CURRENT_LIST_DIR}/tests/isolated_config_artifacts_contract.cmake"
  )
  add_test(NAME cppdeps_bootstrap_isolated_consumer
    COMMAND "${CMAKE_COMMAND}"
      -P "${CMAKE_CURRENT_LIST_DIR}/tests/bootstrap_isolated_consumer.cmake"
  )
  set_tests_properties(cppdeps_conflict_fail PROPERTIES WILL_FAIL TRUE)
endif()
