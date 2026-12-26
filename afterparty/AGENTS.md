# AGENTS.md — AfterpartyOS distro tree

This directory is the AfterpartyOS distro stack forked from Kupfer. Read
[`../AGENTS.md`](../AGENTS.md), [`README.md`](README.md) and [`PLAN.md`](PLAN.md)
before changing anything.

Rules:

1. **AfterpartyOS is a Kupfer-based distro.** Keep Kupfer package paths and
   package formats compatible where possible; isolate AfterpartyOS-only changes
   in local packages, config or clearly documented bootstrap patches.
2. **No build artifacts in git.** Never commit `.cache/`, `.cache` chroots,
   package outputs, downloaded tarballs, `pkgbuilds/.git/`, `pkgbuilds/**/src/`,
   `pkgbuilds/**/pkg/`, `.SRCINFO`, images, sparse files or `dist/`.
   `scripts/kbs.sh` creates the local `pkgbuilds/.git` snapshot on demand.
3. **CI is no-sudo safe.** `.github/workflows/afterparty-build.yml` runs on a
   self-hosted runner with docker or rootless podman and no sudo. Keep
   `scripts/ci-build.sh` working under that constraint.
4. **Both targets stay buildable.** `lavender` and `markw` are in the CI
   matrix. Do not mark markw hardware features verified without on-device
   evidence; keep limitations in `PLAN.md` and the port docs.
5. **Vendor firmware is not redistributed.** `firmware-msm8953-xiaomi-markw`
   intentionally contains only a README placeholder; device-specific firmware
   must come from the user's own phone.
6. **Attribution.** Preserve SPDX/license headers in forked Kupfer code and
   patches. Document new imported work in `README.md` and `PLAN.md`.

Useful commands:

```sh
./afterparty/scripts/validate.sh
./afterparty/scripts/ci-build.sh lavender
./afterparty/scripts/ci-build.sh markw
```
