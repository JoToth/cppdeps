# Changelog

## [1.2.0] — Unreleased

### Added

- Optional final `WHEN` clause for CMake predicates, logical groups and numeric comparisons.
- Dependency properties `.declared`, `.enabled` and `.version`, including forward references and cycle diagnostics.
- Numeric version inference from tags and optional `VERSION` metadata for Git selectors.
- Regression tests for option and target visibility, version selection, conflicts and conditional lock reuse.

### Changed

- Only active declarations participate in the dependency pipeline. Multiple active declarations of one name still fail.
- Conditional Git entries record a selector fingerprint. Strict and offline modes require a matching choice.

See the [conditional dependency guide](../CONDITIONAL_DEPENDENCIES.md).
