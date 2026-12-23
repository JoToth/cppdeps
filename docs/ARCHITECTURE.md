# Architecture

CppDeps v1 uses a deliberately small pipeline:

```text
manifest -> select -> resolve -> lock -> checkout -> make available
```

## Manifest

A project declares dependencies with `cppdeps_add()`.

The manifest describes:

- dependency identity,
- Git repository,
- selector,
- expected CMake targets,
- build mode,
- CMake options to forward.

## Select

CppDeps records version references while parsing `WHEN` expressions. After
collecting the manifest it evaluates dependency references and registers
active declarations in their original order. Forward and backward references
therefore use the same lock checks.

## Resolve

Selectors are converted into concrete commits.

Exact selectors:

- `TAG`
- `BRANCH`
- `COMMIT`

Floating selectors:

- `HEAD_OF_BRANCH`
- `HIGHEST_TAG`
- `TAG_REGEX`

## Lock

Resolved Git commits are written to `deps.lock.cmake`. Conditional names
and dependencies referenced by `.version` also store a selector fingerprint.
Missing or changed fingerprints trigger a new resolution in normal mode
and an error in strict or offline mode.

The lockfile is intentionally CMake syntax so it can be inspected and included later if needed.

## Checkout

CppDeps keeps checkouts under:

```text
${CMAKE_BINARY_DIR}/_cppdeps/src/<name>/
```

This avoids polluting user-global directories.

## Make available

v1 supports:

- `CMAKE_ADD_SUBDIRECTORY`
- `HEADER_ONLY`
- `NONE`
- [`ISOLATED`](ISOLATED_BUILDS.md)

The default is `CMAKE_ADD_SUBDIRECTORY`.

## Deliberate limitations

CppDeps selects among explicit declarations. Transitive version solving,
simultaneous active versions of one name and binary caching remain outside
this pipeline.
