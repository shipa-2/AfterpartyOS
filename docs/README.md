# Hub documentation

Shared documentation for the AfterpartyOS porting hub.

- [`DEVICE_FEATURES.md`](DEVICE_FEATURES.md) — standalone per-device feature matrix and evidence links
- [`PROJECT_FORMAT.md`](PROJECT_FORMAT.md) — required layout and documentation
  contract for each `<codename>-<distro>/` directory.
- [`ADDING_A_PROJECT.md`](ADDING_A_PROJECT.md) — checklist for adding another
  phone or distribution port.
- [`SAFETY.md`](SAFETY.md) — hardware, flashing and evidence rules.

Device-specific documentation lives inside each port directory, for example
`lavender-kupfer/docs/` contains flashing, camera, hardware, testing, porting
and attribution notes for the Redmi Note 7 Kupfer port.

## Distribution build tree

- [`../afterparty/README.md`](../afterparty/README.md) — AfterpartyOS distro tree
  (Kupfer-based build stack, CI matrix for `lavender` and `markw`)
- [`../afterparty/docs/CI.md`](../afterparty/docs/CI.md) — self-hosted runner
  prerequisites and copy-paste troubleshooting
