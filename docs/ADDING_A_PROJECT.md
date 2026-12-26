# Adding another phone/distro port

Use this checklist when creating a new top-level port directory in the hub,
such as `markw-kupfer/`.

1. **Choose the directory name.** Use `<codename>-<distro>/` and follow
   `docs/PROJECT_FORMAT.md`.
2. **Start from the standard docs set:** `README.md`, `AGENTS.md`, `PLAN.md`,
   `fixes/README.md` and `docs/{README,FLASHING,HARDWARE,TESTING,ATTRIBUTION}.md`.
   Add `CAMERA.md`/`ADDING_DEVICES.md` or distro-specific pages as needed.
   Document each individual fix as `fixes/<fix-slug>/README.md` and index it in
   `fixes/README.md`.
3. **Pin upstream references.** Record the upstream distro/device port commit
   and keep small reference files (deviceinfo, kernel config, package recipes)
   under `reference/` so builds are reproducible.
4. **Keep the port self-contained.** Put the distro's package/recipe changes,
   patches and build config inside this directory. Ignore caches, build trees,
   downloaded archives and generated images.
5. **Document reusable vs device-specific changes.** Put shared SoC-family
   fixes in common packages/helpers inside the port (or propose a shared
   project if multiple ports need it) and keep board wiring in device packages.
6. **Add AI-friendly scripts.** Provide validation, build wrapper, flashing
   verification and hardware debug helpers with clear usage comments.
7. **Write the safety procedure before flashing.** Document bootloader quirks,
   partition names, vbmeta/AVB handling, sparse-image requirements and known
   bootloader bugs in `docs/FLASHING.md`.
8. **Establish evidence checkpoints.** Kernel probe logs, device nodes, image
   capture, display/touch/GPU/camera/UART checks, etc. Mark hardware verified
   only after on-device evidence.
9. **Update the hub index.** Add the project row to root `README.md` with links
   to its README/PLAN/hardware docs.
10. **Validate and commit.** Run the port's offline validation, check
    `git status` for generated files and commit documentation together with
    package changes.

## Reusing shared knowledge

- Look at existing projects (e.g. `lavender-kupfer/`) for structure, scripts,
  CI-friendly validation and AI guidance.
- If two ports need the same helper (e.g. sparse image checks, UART console
  wrapper), prefer moving it to a clearly documented shared location instead of
  silently diverging copies. Document the shared origin in each port.
- Record port-specific bootloader/SoC quirks in `docs/HARDWARE.md` so future
  ports on the same SoC can avoid repeating them.
