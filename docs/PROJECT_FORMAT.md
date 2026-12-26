# Project directory format

Each phone/distro port lives in its own top-level directory named
`<codename>-<distro>/` (for example `lavender-kupfer/`). The directory is a
self-contained workspace so a future agent or contributor can work on one port
without discovering hidden root-level files.

## Recommended layout

```text
<codename>-<distro>/
├── README.md          overview, target hardware, quick start, status
├── AGENTS.md          port-specific agent rules and pitfalls
├── PLAN.md            checkpointed plan and verified hardware status
├── docs/
│   ├── README.md      index of general port docs
│   ├── FLASHING.md    safe install/flash procedure for this device
│   ├── CAMERA.md      camera/kernel/userspace notes (if applicable)
│   ├── HARDWARE.md    verified matrix + known open issues
│   ├── TESTING.md     validation, UART and on-device tests
│   ├── ADDING_DEVICES.md / PORTING.md   reuse for similar devices
│   └── ATTRIBUTION.md upstream sources and licenses
├── fixes/             one subdirectory per fix, each with a README.md
│   ├── README.md      index/status of fixes
│   └── <fix-slug>/
│       └── README.md  problem, files changed, verification, caveats
├── scripts/           validation, build wrapper, flashing/UART helpers
├── reference/         pinned upstream reference files/commit
├── pkgbuilds/ or packages/   distro package changes and patches
├── kupferbootstrap.toml / build config   (as appropriate for distro)
└── .gitignore         ignore caches, build trees, archives, generated files
```

A different distro may use different package formats (APKBUILD, Debian
packaging, etc.), but the documentation and AI-friendly structure stay the same.

## Required documentation content

Every port's `README.md` must cover:

- target device/codename, SoC, distribution/desktop and default variant;
- current verified status and known open issues;
- repository layout and quick start build/validate commands;
- flashing safety summary and link to `docs/FLASHING.md`;
- links to `PLAN.md`, `AGENTS.md` and detailed docs.

Every port's `AGENTS.md` must cover:

- scope and golden rules (evidence, minimal changes, hardware safety);
- build/validation workflow with exact commands;
- hardware testing/debug channel (UART/SSH/etc.);
- known pitfalls and where to update docs;
- checklist for completing a change.

## General docs vs per-fix docs

Keep the two kinds of documentation separate:

- **General port docs** live in `<port>/docs/` and describe the port as a whole
  (overview, hardware status, flashing, testing, attribution, porting notes).
- **Per-fix docs** live in `<port>/fixes/<fix-slug>/README.md`, one subdirectory
  per fix or workaround. Each fix README must state:
  - the problem/symptom and hardware/software context;
  - the exact files/packages/patches that implement the fix;
  - verification steps and observed evidence (or explicitly "pending");
  - caveats, upstream status and any related open issue;
- `fixes/README.md` is the index/status table for that port, and general docs
  should link to the relevant fix directories instead of duplicating details.
- Put the actual code/patch in its package/reference location; per-fix docs
  should point to it rather than duplicating large patches.

Every port must keep `PLAN.md` / `docs/HARDWARE.md` honest: separate verified
behavior from in-progress and blocked items, and include enough detail (logs,
commands, firmware paths) for another agent to reproduce the result.

## Naming

- Use `<codename>-<distro>` where codename is the device codename (e.g.
  `lavender`, `markw`) and distro is the target (e.g. `kupfer`, `afterparty`).
- Keep directory names unique; put variants (panel revisions) inside the port
  as profiles/packages, not as separate top-level ports.
- Update the root `README.md` table whenever a port is added or its status
  changes.


## AfterpartyOS distribution tree

`afterparty/` is a shared distribution directory (not a phone port) holding the
AfterpartyOS fork of Kupfer's build stack: `kupferbootstrap/`, `pkgbuilds/`,
`config/`, `scripts/`, with `README.md`, `AGENTS.md` and `PLAN.md` documenting
copy-pasteable build/CI commands and hardware evidence status. Per-port
experiments and hardware notes remain in `<codename>-<distro>/`.
