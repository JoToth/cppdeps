# CppDeps v1.2.0 — Conditional dependencies

Draft for the next release.

Keep production and test dependencies together in one manifest. With CTest
configured before the manifest, this declaration follows `BUILD_TESTING`.

```cmake
cppdeps_add(NAME googletest GIT_REPOSITORY https://github.com/google/googletest.git
  TAG v1.16.0 WHEN BUILD_TESTING)
```

Choose compatible Git selectors with expressions such as
`WHEN core.version >= 2.0.0`. The referenced declaration may appear later.
CppDeps reports cycles and overlapping active alternatives before Git resolution.

## Upgrading

Place `WHEN` last. Keep the existing Git selector. For nonnumeric tags or
commits, add `VERSION` if another dependency needs to compare the version.
The comparison uses declared metadata, independent of the resolved commit.

Regenerate conditional lock entries with `cppdeps_install_all(WRITE_LOCKFILE)`
in normal mode before running strict or offline builds. Keep separate lockfiles
for configurations with different active dependency sets.

See the [guide](../CONDITIONAL_DEPENDENCIES.md) and [changelog](../ChangeLogs/CHANGELOG_v1.2.0.md).
