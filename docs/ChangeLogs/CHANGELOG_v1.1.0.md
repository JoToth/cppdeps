# Changelog

Notable changes to CppDeps are documented here. Release tags are the canonical
source for published versions.

## [1.1.0] - 2026-12-01

### Added

- Experimental opt-in independent dependency configure/build/install using
  CMake `ExternalProject` (`ISOLATED` or `BUILD ISOLATED`).
- Automatic isolated-mode selection when custom `CONFIGURE_COMMAND`,
  `BUILD_COMMAND`, or `INSTALL_COMMAND` is provided.
- Imported library target contracts through `PROVIDES`, `ARTIFACT`, and
  `INCLUDE_DIRS`, with validation and explicit build dependencies.
- Multiple imported libraries from one isolated build via `ARTIFACTS`
  `target=path` mappings.
- Arbitrary CMake configuration-specific artifact mappings through
  `CONFIG_ARTIFACTS` (`config:target=path`), including custom configuration names.
- Offline, bootstrapped consumer integration coverage for local-source and
  local-Git/FetchContent paths, including consumer CTest isolation.

### Changed

- Normalize declared isolated artifact and include paths and register artifact
  build byproducts for Ninja build ordering.
- Validate missing, duplicate, inconsistent, and unsupported imported-target
  and artifact declarations during configuration.
- Extend regression coverage to 19 CTest cases on Linux and MSYS2 UCRT64.

### Compatibility

- Default `CMAKE_ADD_SUBDIRECTORY` integration is unchanged.
- Existing single-target `ARTIFACT` declarations remain supported.
- Existing bootstrap, Git resolution, checkout and lockfile behavior remains
  compatible with the previous release.
- Isolated builds remain **experimental** and require explicit artifacts;
  transitive static-link requirements and ABI compatibility are not inferred.

## [1.0.5] - 2026-11-15

### Fixed

- Limit CppDeps' own CTest setup and test registration to standalone top-level
  builds, preventing internal CppDeps tests from appearing in consumer test lists.

[1.1.0]: https://github.com/JoToth/cppdeps/compare/v1.0.5...v1.1.0
[1.0.5]: https://github.com/JoToth/cppdeps/releases/tag/v1.0.5
