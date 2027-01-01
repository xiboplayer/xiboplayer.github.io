# `_repos/` — sources of the repo-config package

**R2 is the source of truth for published packages and repodata** as
of 2026-04-17. This directory holds no packages, only build sources.

## `xiboplayer-release/`

Build sources for the `xiboplayer-release` repo-config package
(ships the `.repo` file + GPG key). Consumed by
`.github/workflows/build-release-pkg.yml`:

- `xiboplayer-release.spec`, `build.sh` — RPM build
- `build-deb.sh`, `debian/` — DEB build
- `xiboplayer.repo`, `xiboplayer.sources`, `copr-keyd.repo` — shipped
  by the built package
- `RPM-GPG-KEY-xiboplayer` — public GPG key for dnf; the apt package takes `deb/DEB-GPG-KEY-xiboplayer.gpg`

This subdir is load-bearing — do not move or rename without updating
`build-release-pkg.yml` paths.

See also: `rpm/README.md` for the top-level `rpm/` directory.
