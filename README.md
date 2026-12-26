# AfterpartyOS

**AI-welcome hub for fixes, patches and porting notes for Linux on phones** —
postmarketOS, Kupfer, Mobian and related mobile Linux distributions.

This repository is a **hub**, not a single device port:

```text
.
├── README.md                  hub overview and project index
├── AGENTS.md                  rules for AI agents and human contributors
├── docs/                      shared hub documentation
│   ├── README.md              index of hub docs
│   ├── PROJECT_FORMAT.md      required layout for each port directory
│   ├── ADDING_A_PROJECT.md    how to add another phone/distro port
│   └── SAFETY.md              hardware/flashing and evidence rules
└── <codename>-<distro>/       self-contained port workspace, e.g.:
    ├── docs/                  general docs for this port
    ├── fixes/<fix-slug>/      one subdir per fix, with its own README.md
    └── lavender-kupfer/       Xiaomi Redmi Note 7 (SDM660) + Kupfer
```

Future directories follow the same naming pattern, for example
`markw-PMOS/` (Xiaomi Redmi 4 Prime + postmarketOS) once uploaded.

## Projects

### AfterpartyOS distribution

| Directory | Purpose | Build targets | CI | Docs |
| --- | --- | --- | --- | --- |
| [`afterparty/`](afterparty/) | AfterpartyOS distro tree: fork of Kupfer's build stack, package recipes, branding and image export scripts | `lavender` (Redmi Note 7, SDM660), `lavender-boe`, `lavender-tianma`, `markw` (Redmi 4 Prime, MSM8953) | Self-hosted GitHub Actions, no-sudo cross-compile via Docker/rootless Podman; artifacts + tag releases | [README](afterparty/README.md), [AGENTS](afterparty/AGENTS.md), [PLAN](afterparty/PLAN.md) |

### Port workspaces and hardware notes

| Directory | Device | SoC | Distribution | Status | Docs |
| --- | --- | --- | --- | --- | --- |
| [`lavender-kupfer/`](lavender-kupfer/) | Xiaomi Redmi Note 7 (`lavender`) | SDM660 | Kupfer / Plasma Mobile (port workspace, builds through `afterparty/` now) | Boots with GPU, touch, UART, RAW sparse flashing, rear/front camera capture and rear flashlight LED (`white:flash`); latest camera/flashlight fixes flashed | [README](lavender-kupfer/README.md), [PLAN](lavender-kupfer/PLAN.md), [general docs](lavender-kupfer/docs/README.md), [fixes](lavender-kupfer/fixes/README.md), [hardware](lavender-kupfer/docs/HARDWARE.md) |
| [`markw-kupfer/`](markw-kupfer/) | Xiaomi Redmi 4 Prime (`markw`) | MSM8953 | AfterpartyOS / Kupfer / Plasma Mobile | Kernel 7.1.3 + PMI8950 torch patches cross-built; device/firmware packages built; hardware validation pending (no UART RX/TX; fastboot/USB only) | [README](markw-kupfer/README.md), [PLAN](markw-kupfer/PLAN.md), [hardware](markw-kupfer/docs/HARDWARE.md), [flashlight fix](markw-kupfer/fixes/flashlight-pmi8950/README.md) |
| `markw-nura/` (sibling workspace, source of imported kernel config/torch patches) | Xiaomi Redmi 4 Prime (`markw`) | MSM8953 | Nura/postmarketOS bring-up source | Used to import MSM8953 7.1.3 config and PMI8950 torch patches | `markw-kupfer/README.md` |

### AfterpartyOS quick start

```sh
# Build one profile (self-hosted runner or local host with docker/podman, no sudo needed)
./afterparty/scripts/ci-build.sh lavender
./afterparty/scripts/ci-build.sh markw

# Offline validation for the distro packages
./afterparty/scripts/validate.sh
```

Artifacts are written to `dist/<profile>/`: `aboot.img`, `boot-partition.img`,
`root.img.zst`, RAW-only sparse `userdata.rawsparse.img.zst` (possibly split in
`.part-*` chunks < 2 GB), `build-info.txt`, and `SHA256SUMS`. The CI workflow
`.github/workflows/afterparty-build.yml` runs the same commands on a
self-hosted runner and publishes tag releases.

Runner/CI troubleshooting is in [`afterparty/docs/CI.md`](afterparty/docs/CI.md).

For AI agents: start with [`afterparty/AGENTS.md`](afterparty/AGENTS.md),
[`afterparty/PLAN.md`](afterparty/PLAN.md) and the port
[`lavender-kupfer/AGENTS.md`](lavender-kupfer/AGENTS.md). Keep commands
copy-pasteable and evidence-backed.

## How this hub is organized

- **Root contains documentation and the project index.** Keep root clean: no
  device-specific source files, package trees or build caches directly in the
  root.
- **Each `<codename>-<distro>/` directory is self-contained.** It holds that
  port's patches, packages, reference files, scripts, build config and its own
  `README.md`, `PLAN.md`, `AGENTS.md` and `docs/`.
- **General docs and per-fix docs are separated.** Port-wide docs live in
  `<port>/docs/`; each individual fix/workaround gets its own subdirectory
  `fixes/<fix-slug>/README.md` with problem, files, verification and caveats.
  The port's `fixes/README.md` indexes them (see
  [`lavender-kupfer/fixes/`](lavender-kupfer/fixes/README.md)).
- **AI-friendly by default.** Every port documents what is verified, what is
  unknown, how to build and how to test on real hardware. Use explicit
  checkpoints and copy-pasteable commands instead of hidden knowledge.
- **Reuse before duplicating.** Shared SoC fixes/scripts should be factored into
  reusable common packages/helpers and referenced by multiple devices.
- **Evidence over assumptions.** Hardware support is only marked verified after
  on-device logs/confirmation; otherwise it stays open in `PLAN.md` and
  `docs/HARDWARE.md`.

See [`docs/PROJECT_FORMAT.md`](docs/PROJECT_FORMAT.md) for the directory
contract and [`docs/ADDING_A_PROJECT.md`](docs/ADDING_A_PROJECT.md) for the
checklist to add another phone or distribution.

## Quick start for a port

```sh
cd lavender-kupfer
# read README.md and AGENTS.md first
./scripts/validate.sh          # offline checks
./scripts/kbs.sh packages build ...   # build changed packages
./scripts/kbs.sh image build          # build image
# flashing/hardware testing: see docs/FLASHING.md and docs/TESTING.md
```

## Safety

Flashing phones can erase data or brick devices. Each port documents its own
verified procedure; start with [`docs/SAFETY.md`](docs/SAFETY.md) and then the
port's `docs/FLASHING.md`. Never flash an unverified partition or a sparse image
that has not been checked.

## Attribution

Upstream projects and licenses are credited in each port's
`docs/ATTRIBUTION.md` and package metadata. The hub itself contains shared
documentation contributed by the AfterpartyOS community.
