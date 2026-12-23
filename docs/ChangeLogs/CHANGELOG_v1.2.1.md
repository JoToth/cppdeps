# Changelog

## [1.2.1] — Unreleased

### Fixed

- Track lockfile selector fingerprints for dependencies referenced by `WHEN name.version`, including unconditional declarations.
- Refresh stale entries in normal mode and reject stale or missing fingerprints in strict and offline modes.
- Align project, exported module and lockfile header versions.
- Restore top-level test discovery and the isolated consumer fixture on CMake 3.20.

### Validation

- Test version switches and migration from v1.2.0 lockfiles with a local Git repository.
- Compare the bootstrapped module version with the project version.
- Fail Linux and MSYS2 CI when CTest discovers no tests.

See the [upgrade instructions](../ReleaseNotes/RELEASE_NOTES_v1.2.1.md).
