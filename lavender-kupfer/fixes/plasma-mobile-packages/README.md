# Plasma Mobile package set fixes

## Problem

The default Plasma Mobile flavour could not be built/installed cleanly for
lavender:

- flavour depended on unavailable `index-fm`;
- `plasma-camera` was missing from the local flavour package set;
- `hfd-service` needed a Qt5 feedback provider (`qt5-feedback`) that was not
  packaged.

## Fix

- `pkgbuilds/plasma_mobile/flavour-plasma-mobile/PKGBUILD` (6.7-3):
  replace `index-fm` with `dolphin` and add `plasma-camera`.
- `pkgbuilds/plasma_mobile/qt5-feedback/PKGBUILD`: local Qt5 feedback package
  satisfying the `hfd-service` dependency.
- Local `plasma_mobile/plasma-camera` package adds the binned preview fix (see
  `../camera-preview-binned/README.md`).

## Verification

Verified on hardware: the Plasma Mobile image boots with the local flavour and
camera app installed; validation passes for the local packages.

## Caveats

- `flavour-plasma-mobile` pkgrel was bumped to 3 for the local changes; keep
  it consistent with the built package version.
- If upstream adds `plasma-camera`/replaces `index-fm`, revisit the local
  flavour patch.
