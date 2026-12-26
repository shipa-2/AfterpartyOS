# AGENTS.md — AfterpartyOS hub

This repository is a hub of phone Linux porting workspaces. Root holds shared
documentation; each port lives in a top-level `<codename>-<distro>/` directory.

Read `README.md` and the files in `docs/` first. Then enter the relevant port
directory and read its `AGENTS.md`, `README.md` and `PLAN.md` before editing.

## Hub rules

1. **Root is for documentation and the project index.** Do not place package
   trees, device source, build outputs or caches directly at the root. Shared
   distribution build code lives inside `afterparty/`; per-port docs/patches
   live inside `<codename>-<distro>/`. Never commit `.cache/`, `dist/`,
   `src/`, `pkg/`, downloaded tarballs or image artifacts.
2. **Use the standard project layout** described in `docs/PROJECT_FORMAT.md`:
   each port is self-contained with its own README, AGENTS, PLAN, docs,
   packages/patches, scripts, reference files and build config.
3. **Keep the index current.** When adding or changing the status of a port,
   update the root `README.md` projects table and link its documentation.
4. **Do not silently modify another port.** Treat each `<codename>-<distro>/`
   directory as an independent project; only touch what the task requires.
5. **AI-friendly documentation is mandatory.** Every port must state verified
   hardware behavior, known issues, build/test commands and hardware-only
   checkpoints in plain, current, copy-pasteable form.
6. **Evidence over claims.** Never mark hardware as working without on-device
   evidence. Keep unverified items open in the port's `PLAN.md` and
   `docs/HARDWARE.md`.
7. **Hardware safety.** Flashing bootloaders/partitions can brick devices. Follow
   `docs/SAFETY.md` and the port's own flashing guide exactly.
8. **No build artifacts in git.** Each port ignores its caches, source
   checkouts, build directories and package archives. Commit sources, patches,
   configs, helper scripts and docs only.
9. **Attribution and licenses.** Preserve upstream headers, SPDX tags and
   attribution in patches/packages. Document sources in the port's
   `docs/ATTRIBUTION.md`.
10. **Prefer reusable fixes.** If a fix applies to a whole SoC or distro family,
    place it in shared/common packages or helpers so other phones can reuse it.

## Repository map

| Path | Purpose |
| --- | --- |
| `README.md` | Hub overview and index of ports |
| `AGENTS.md` | This file, hub-level agent instructions |
| `docs/README.md` | Index of shared hub docs |
| `docs/PROJECT_FORMAT.md` | Required layout (general docs + per-fix `fixes/<slug>/README.md`) |
| `docs/ADDING_A_PROJECT.md` | Checklist for adding another phone/distro port |
| `docs/SAFETY.md` | Shared hardware and flashing safety rules |
| `afterparty/` | AfterpartyOS distro tree (Kupfer fork, package recipes, profiles, CI build scripts) |
| `.github/workflows/afterparty-build.yml` | Self-hosted no-sudo cross-compile workflow for `lavender` and `markw` |
| `<codename>-<distro>/` | Self-contained port workspace and hardware notes |

## Workflow for agents

1. Read the hub docs and the port's `AGENTS.md` / `PLAN.md`.
2. Inspect the port's current `git status`/files before changes.
3. Make the smallest coherent change in the right port directory.
4. Run the port's validation/build commands; test on hardware where possible.
5. Update the port's docs and, if status/index changed, the root `README.md`.
6. Check that no generated files/caches are staged.
7. Commit with a clear message including verification and remaining caveats.

## Adding a port

Follow `docs/ADDING_A_PROJECT.md`. Name the directory `<codename>-<distro>`
(lowercase codename and distro, hyphen-separated), for example
`lavender-kupfer/` or `markw-kupfer/` (match existing naming or use lowercase
consistently). Include the port in the root projects table.
