# Known Issues and Limitations — CppDeps v1.2.1

This document describes known limitations and verification boundaries for
CppDeps v1.2.1. A potential risk or untested scenario is **not** a confirmed
failure. Independent isolated dependency builds are available as an
**experimental, opt-in** feature; they do not implement automatic recursive
dependency resolution or guarantee simultaneous multi-version safety.

## 1. Recursive / nested CppDeps use

### Current experience and scope

CppDeps has been used in a multi-level dependency setup (including the Workers
project) without an observed dependency-version collision so far. This is
**not** evidence that arbitrary recursive use, duplicate dependencies, or
multiple versions of the same library are supported.

The current dependency manager maintains a build-wide global registry
(`CPPDEPS_DEPS`) and rejects duplicate active dependency names (`cppdeps_add()` uses
an explicit **FAIL** conflict policy). Its default CMake integration adds
sources to the current configuration using `add_subdirectory()`; this shares
CMake target names and relevant configuration state.

CppDeps modules use `include_guard(GLOBAL)`, but this protects repeated
inclusion of the *same module file*. It is not a cross-checkout, cross-version
singleton guarantee if nested projects load different copies of CppDeps.

### Known limitations / unverified cases

- A nested project may declare a dependency name already registered by a parent
  or sibling. The current implementation deliberately errors on active duplicates,
  even if the declarations happen to refer to the same revision.
- Building two different revisions of a dependency under a shared name in one
  CMake configure is **not supported by the current v1 conflict model**.
- Nested projects that load different CppDeps source trees/versions have not
  been verified for safe shared registry, module API, or target interactions.
- `ISOLATED` / `BUILD ISOLATED` runs dependencies in separate build trees,
  reducing shared CMake configuration collisions. This does **not** permit
  duplicate dependency identities within one CppDeps registry or guarantee
  binary-level multi-version compatibility.
- `PRIVATE` in `target_link_libraries()` does not guarantee binary symbol
  isolation for static libraries. This is a separate C++/linker concern, not a
  claimed CppDeps bug.

### Workarounds / guidance

Use mutually exclusive `WHEN` conditions for alternatives with the same name. Keep
nested dependency selections compatible and verify final linking when multiple
revisions or third-party static libraries are involved. Use isolated builds
when separate configure/build/install environments are needed, but do not assume
automatic multi-version isolation.

**Planned improvements:** dependency graphs, transitive requirements, scoped
dependency identities, automatic artifact discovery and cross-toolchain
verification remain separate future work.

**Status:** architectural limitations; not automatically fixed by isolation.

## 2. Bootstrap version selection and refresh

When `CPPDEPS_BOOTSTRAP_GIT_TAG` is empty, the bootstrapper selects the newest
matching stable numeric Git tag during initial configuration and stores the
resolved tag in the CMake cache. Subsequent configurations reuse it unless
an explicit refresh is requested or relevant selection inputs change.

`CPPDEPS_BOOTSTRAP_REFRESH_TAG=ON` is currently a persistent cache option:
**it does not automatically reset to OFF** after a successful refresh. To avoid
re-querying on every later configure, switch it back OFF explicitly.

Version ordering uses CMake's natural sorting of filtered tag names; it is
not a full Semantic Versioning range solver.

**Status:** documented behavior / usability limitation; non-blocking.

## 3. Bootstrap script URL and compatibility with older releases

The short consumer snippet downloads the standalone bootstrap script from the
`main` branch over HTTPS. TLS authenticates the connection to the remote
endpoint but does not pin script contents to a particular release. A newer
script can therefore be downloaded even if the underlying CppDeps version is
pinned. The default snippet does not implement a hash check or explicit
`file(DOWNLOAD STATUS ...)` error handling; in some failure scenarios diagnosis
may occur at the subsequent `include()` step.

The current bootstrapper expects the fetched CppDeps source tree to contain
`cmake/CppDepsBootstrap.cmake`. Older CppDeps tags without that file are not
compatible with this entry point. Do not assume that pinning an arbitrary
older tag works with the latest bootstrap script.

**Status:** bootstrap compatibility and reproducibility limitations.

## 4. Version comparisons and existing locks

A v1.2.0 lock may lack a selector fingerprint for an unconditional dependency
referenced by `WHEN name.version`. Regenerate affected locks in normal mode
before strict or offline use. For floating selectors, review any new commits
before accepting the lock. See the [upgrade notes](docs/ReleaseNotes/RELEASE_NOTES_v1.2.1.md).

Conditions use declared versions. CppDeps cannot verify that a local source
override, CLI override or floating revision implements the declared version.

## 5. Checks before use

Verify the following in your target environment.

- The bootstrap script is available at the configured HTTPS URL.
- The selected CppDeps release contains the expected internal entry point
  (`cmake/CppDepsBootstrap.cmake`).
- A fresh consumer project configures successfully with the intended CppDeps
  version in your target environment.

MSYS2 UCRT64 is used as a portability regression environment; native
MSVC/Visual Studio integration is not a separately validated target.

**Status:** recommended consumer verification; no confirmed defect implied.

## 6. Experimental isolated builds

- Isolated dependencies configure, build and install at **build time** via
  `ExternalProject`, not during the consumer's configure step.
- Consumers must explicitly declare target-to-artifact mappings using `ARTIFACT`,
  `ARTIFACTS`, or `CONFIG_ARTIFACTS`; automatic artifact discovery is not provided.
- Configuration-specific artifacts require a complete mapping for the consumer's
  active configurations. A custom name such as `ASan` does not automatically
  enable matching compiler or linker instrumentation.
- Static-library transitive link requirements and ABI compatibility are not
  inferred; dependency authors and consumers must supply compatible builds and
  link all required libraries.
- Cross-compilation toolchains, package-config discovery, and unusual
  multi-config build/install layouts need additional integration testing.
- CppDeps' own internal CTest suite is restricted to standalone top-level builds.
  This does not imply that arbitrary third-party in-tree subprojects suppress
  their own tests.

See [docs/ISOLATED_BUILDS.md](docs/ISOLATED_BUILDS.md) for the public contract
and explicit configuration examples.

**Status:** experimental, opt-in functionality with known integration limits.
