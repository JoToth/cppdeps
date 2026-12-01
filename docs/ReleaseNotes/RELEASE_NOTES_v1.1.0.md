# CppDeps v1.1.0 — Experimental Isolated Dependency Builds

CppDeps v1.1.0 introduces opt-in, independent dependency builds while preserving
its existing default in-tree CMake integration.

## Highlights

- **Independent build environments:** `ISOLATED` and `BUILD ISOLATED` configure,
  build, and install a dependency through CMake `ExternalProject`.
- **Custom build phases:** `CONFIGURE_COMMAND`, `BUILD_COMMAND`, and
  `INSTALL_COMMAND` select isolated mode automatically, allowing explicit
  integration of non-CMake build systems.
- **Imported library targets:** declare `PROVIDES`, `ARTIFACT`, and
  `INCLUDE_DIRS` to expose explicitly built libraries to consumers.
- **Multiple libraries:** use `ARTIFACTS` mappings such as
  `example::core=lib/libcore.a` for multiple targets from a single dependency.
- **Custom configurations:** `CONFIG_ARTIFACTS` accepts complete
  `config:target=path` mappings for arbitrary active configurations, including
  `Coverage`, `ASan`, and other user-defined names.
- **Integration tests:** the 19-test regression suite includes a bootstrapped
  consumer that builds and links isolated imported libraries and verifies that
  CppDeps' own tests do not leak into consumer CTest discovery.

## Example

```cmake
cppdeps_add(
  NAME example
  GIT_REPOSITORY https://example.invalid/example.git
  TAG v1.0
  ISOLATED
  PROVIDES example::core example::utils
  ARTIFACTS
    example::core=lib/libcore.a
    example::utils=lib/libutils.a
  INCLUDE_DIRS include
)
cppdeps_install_all()
```

See [Isolated builds](../ISOLATED_BUILDS.md) for complete configuration-specific
examples and the required artifact contract.

## Compatibility

- `CMAKE_ADD_SUBDIRECTORY` remains the default; isolation is opt-in.
- The original one-target `ARTIFACT` API remains supported.
- Git selectors, checkout, lockfiles, and bootstrap selection retain their
  existing behavior.
- Existing consumers do not need to opt into isolated builds.

## Limitations

Isolated builds are **experimental**. CppDeps does not infer library artifacts,
transitive static-link dependencies, compiler flags for custom configuration
names, or binary ABI compatibility. Cross-compilation and complex install
layouts require consumer-side validation. Isolated builds do not provide
arbitrary simultaneous dependency versions within the same CppDeps registry.
See [KNOWN_ISSUES.md](../../KNOWN_ISSUES.md) for details.

## Validation

- Linux: 19/19 CTest cases passed in release-readiness integration testing.
- MSYS2 UCRT64: 19/19 CTest cases passed in the corresponding CI workflow.
- Offline consumer integration covers local-source and local-Git/FetchContent
  bootstrap paths and CTest isolation.

## Upgrade

Pin `CPPDEPS_BOOTSTRAP_GIT_TAG` to `v1.1.0`, or explicitly refresh the
bootstrapper's cached stable release selection using
`CPPDEPS_BOOTSTRAP_REFRESH_TAG=ON` and set it back to `OFF` afterward.
The `v1.1.0` Git tag becomes available after the release PR has merged.

**Full changelog:** https://github.com/JoToth/cppdeps/compare/v1.0.5...v1.1.0
