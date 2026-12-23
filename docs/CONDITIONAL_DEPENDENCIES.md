# Conditional dependencies

Use one manifest for optional features, test libraries and alternative Git
selectors. Place `WHEN` **last** in `cppdeps_add()`. Everything after it belongs
to the condition. A declaration without a condition is always active.

## Keep test libraries in deps.cmake

In the top-level CMakeLists.txt, load CppDeps and set options before reading
the manifest. This example assumes a local copy of the CppDeps module.

```cmake
cmake_minimum_required(VERSION 3.20)
project(example LANGUAGES CXX)
include(CTest)
include(cmake/CppDeps.cmake)
include(deps.cmake)
cppdeps_install_all(WRITE_LOCKFILE)
```

In deps.cmake, guard the test dependency with the option defined by CTest.

```cmake
cppdeps_add(
  NAME googletest
  GIT_REPOSITORY https://github.com/google/googletest.git
  TAG v1.16.0
  WHEN BUILD_TESTING
)
```

```sh
cmake -S . -B build/prod -DBUILD_TESTING=OFF
cmake -S . -B build/tests -DBUILD_TESTING=ON
```

Only the second configuration requests GoogleTest. Guard code that links its
targets with the same option. Separate build directories keep the two lockfiles
independent. Disabling a dependency leaves earlier checkout files on disk.

## Choose a compatible version

This example assumes your project sets `adapter_repo` and `core_repo` and
that both repositories provide the indicated tags.

```cmake
cppdeps_add(NAME adapter GIT_REPOSITORY "${adapter_repo}"
  TAG v1.8.0 WHEN core.version < 2.0.0)
cppdeps_add(NAME adapter GIT_REPOSITORY "${adapter_repo}"
  TAG v2.1.0 WHEN core.version >= 2.0.0)
cppdeps_add(NAME core GIT_REPOSITORY "${core_repo}" TAG v2.0.0)
```

The second adapter is active at the boundary. Forward references work because
CppDeps selects declarations after reading the manifest. Selection preserves
the order of active entries. If the adapter needs an existing core target
during its own configure step, declare core first.

| Predicate | Active dependency | Inactive declaration | Unknown name |
| --- | --- | --- | --- |
| `core.declared` | True | True | False |
| `core.enabled` | True | False | Error |
| `core.version >= 2` | Compare declared version | False | Error |

An inactive dependency makes every version comparison false, including
`!=`. Negating a false comparison with `NOT` makes it true. Use
`core.enabled AND core.version < 2` to require an active older core.
All references are checked, even inside a false AND branch.

### Version sources

- Numeric tags accept an optional lowercase `v` and one to four numeric
  components. CMake version ordering makes `1.10 > 1.9` and `2 == 2.0.0`.
- For a commit, branch, floating selector or nonnumeric tag, supply metadata
  such as `COMMIT "${core_sha}" VERSION 2.1.0`. Keep exactly one Git selector.
  An explicit version must agree with a numeric tag.
- An active dependency without version metadata can still be tested with
  `.enabled`. Reading its unavailable version fails during selection.
- Use `==`, `!=`, `<`, `<=`, `>` or `>=` with a numeric literal on the right.
  Prerelease ordering and comparisons between two dependency properties are
  unsupported. Overrides and lockfile commits do not change declared metadata.

## CMake conditions

Native predicates capture values at the call site. Pass separate tokens and
use parentheses to make grouping explicit. CMake evaluates AND and OR with
equal precedence, from left to right.

| Condition | Meaning |
| --- | --- |
| `WHEN FEATURE` | Feature value is true |
| `WHEN DEFINED CACHE{FEATURE}` | Cache entry exists, even if OFF or cached from a prior run |
| `WHEN TARGET app` | The target already exists when the declaration runs |
| `WHEN CMAKE_CXX_STANDARD >= 20` | Numeric comparison of an explicitly set standard |
| `WHEN BUILD_TESTING AND ( WIN32 OR core.enabled )` | Combine native and deferred predicates |

Read target properties or compute a helper's output before the call.

```cmake
set(needs_logging OFF)
if(TARGET app)
  get_target_property(needs_logging app ENABLE_LOGGING)
endif()
cppdeps_add(NAME spdlog GIT_REPOSITORY https://github.com/gabime/spdlog.git
  TAG v1.15.1 WHEN needs_logging)
```

Use a separate CMake `if()` to reduce quote-sensitive comparisons, empty
strings or list values to a boolean. Direct function calls and generator
expressions are unsupported inside `WHEN`.

### Combine project options, a version check and a target guard

Use this declaration in place of the two adapter alternatives above. Set
`adapter_repo` to the adapter repository URL and declare `core` in the same
manifest. Set `CMAKE_CXX_STANDARD` before including the manifest.

```cmake
cppdeps_add(
    NAME adapter
    GIT_REPOSITORY "${adapter_repo}"
    TAG v2.1.0

    WHEN BUILD_TESTING
         AND CMAKE_CXX_STANDARD >= 20
         AND ( core.version >= 2.0.0 OR ENABLE_EXPERIMENTAL )
         AND NOT TARGET adapter::adapter
)
```

With tests enabled and C++20 or later selected, CppDeps requests the adapter
only if the target is absent and either core is at least 2.0.0 or experimental
support is enabled. The parentheses limit the override to the version check.
For example, `ENABLE_EXPERIMENTAL=ON` allows core 1.9.0, but it cannot override
`BUILD_TESTING=OFF` or an existing target. CppDeps still checks the reference
to `core.version` even when the experimental option is on.

## Troubleshooting

| Symptom | Action |
| --- | --- |
| Multiple active declarations | Make alternatives mutually exclusive. Zero active entries are allowed. |
| Circular WHEN reference | Break the reported chain with a project option or independent declaration. |
| Unknown dependency | Check spelling and include all manifests before resolving. |
| Missing numeric version | Supply VERSION or use a numeric tag. |
| Strict or offline lock mismatch | Regenerate the lock in normal mode using the desired options and `WRITE_LOCKFILE`. |

Only active Git dependencies enter a newly written lockfile. CppDeps records
a selector fingerprint for each conditional name and each dependency referenced
by `.version`. For example, changing an unconditional core tag from v1 to v2
also invalidates its old lock when `adapter` tests `core.version`. References
to `.enabled` or `.declared` alone do not add fingerprints.
A missing or changed fingerprint triggers fresh resolution in normal mode.
An existing repository mismatch can require a fresh lockfile. See the
[selection pipeline](ARCHITECTURE.md) and [regression cases](../tests/when.cmake).
