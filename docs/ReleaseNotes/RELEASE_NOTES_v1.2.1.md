# CppDeps v1.2.1 — Conditional lockfile consistency

## Highlights

In v1.2.0, changing an unconditional core tag from v1 to v2 could select
the v2 adapter through `WHEN core.version >= 2` while the lockfile kept
core at v1. CppDeps now checks the selector fingerprint for core as well.
The module and generated lockfile header report the project version.

## Compatibility

The manifest syntax and bootstrapper are unchanged. CMake 3.20 remains
supported. CTest now discovers the full suite on that version.

## Upgrade

1. After publication, pin `CPPDEPS_BOOTSTRAP_GIT_TAG` to `v1.2.1` if you use the bootstrapper.
2. For manifests using `.version`, configure once with the intended options,
   `CPPDEPS_STRICT_LOCK=OFF` and `CPPDEPS_OFFLINE=OFF`. Use
   `cppdeps_install_all(WRITE_LOCKFILE)` or `cppdeps_resolve_all(WRITE_LOCKFILE)`.
3. Review the updated lockfile before restoring strict or offline settings.
   A missing fingerprint can cause a floating selector to pick a newer commit.
   If your build is offline, prepare the lock on a connected machine first.

A global refresh is unnecessary. Unrelated unconditional entries retain
their existing lock behavior. Version comparisons still use declared metadata.
