# AfterpartyOS CI/build troubleshooting

The workflow is `.github/workflows/afterparty-build.yml`. It runs on a
`self-hosted` runner with **no sudo** and uses `docker` (or rootless `podman` via
a generated `docker` shim). `scripts/ci-build.sh` refreshes the local builder image
`afterparty-builder:local` from `afterparty/kupferbootstrap/Dockerfile` on each
run (Docker layer cache keeps it fast) and caches chroots/packages/images under `$HOME/.cache/afterparty/`.

## Quick local reproduction

```sh
# From the repo root, no sudo:
./afterparty/scripts/ci-build.sh lavender
./afterparty/scripts/ci-build.sh markw
ls -lh dist/<profile>/
```

Offline validation inside the builder image:

```sh
docker run --rm   -v "$PWD/afterparty:/afterparty:rw" -w /afterparty   -e HOME=/tmp -e GIT_CONFIG_COUNT=1   -e GIT_CONFIG_KEY_0=safe.directory -e GIT_CONFIG_VALUE_0='*'   -e KUPFERBOOTSTRAP=/app/bin/kupferbootstrap   -e AFTERPARTY_CACHE_DIR=/tmp/afterparty-validate-cache   afterparty-builder:local ./scripts/validate.sh
```

## Common failures

- **`BuildKit is enabled but the buildx component is missing`** — the workflow
  sets `DOCKER_BUILDKIT=0` and `ci-build.sh` defaults to the legacy builder. For
  manual `docker build`, use:
  ```sh
  DOCKER_BUILDKIT=0 docker build -t afterparty-builder:local afterparty/kupferbootstrap
  ```
- **No `docker` command but `podman` exists** — `ci-build.sh` creates
  `$HOME/.cache/afterparty/bin/docker -> podman` automatically.
- **`docker` permission denied** — the runner user must be in the `docker`
  group (or have rootless podman); the workflow intentionally does not use sudo.
- **`We leaked the mount for /packages` (local developer builds only)** — usually
  from interrupting a build. Stop stale `kupferbootstrap`/`makepkg` processes and
  unmount the cache chroots as your local admin user:
  ```sh
  sudo umount -R -l ~/.cache/afterparty/<profile>/chroots
  ```
- **`qemu-user-static-bin` download 404** — Debian rotates its pool versions.
  Update `pkgbuilds/cross/qemu-user-static-bin/PKGBUILD` to the current
  `qemu-user_<version>+ds-..._<arch>.deb` from
  `https://deb.debian.org/debian/pool/main/q/qemu/` and refresh the
  `sha256sums_<arch>` from `curl -fsSL <url> | sha256sum`. Note this package is
  only Kupfer's foreign-chroot infrastructure; target packages are
  cross-compiled (`_mode=cross`) in the native x86_64 build chroot.
- **`markw` hardware/firmware** — `firmware-msm8953-xiaomi-markw` is a
  placeholder; copy the phone's own `a506_zap.mdt`, `.b00`, `.b01`, `.b02` from
  the stock `cust`/vendor partition into
  `/lib/firmware/qcom/msm8953/xiaomi/markw/` before testing GPU acceleration.
  markw boots a plain `aboot.img` directly (no lk2nd/aboot.bin). See
  `markw-kupfer/docs/TESTING.md` and record new hardware evidence in
  `markw-kupfer/PLAN.md`.
- **Release upload size** — `ci-build.sh` splits compressed sparse userdata at
  1900 MB (`userdata.rawsparse.img.zst.part-00`, `part-01`, ...). Concatenate
  with `cat ...part-* > userdata.rawsparse.img.zst` before `zstd -d`.
