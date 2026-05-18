# Organelle M Synth Framework

This repository is a starter framework for building Organelle M patches without relying on large Pure Data patch graphs.

It uses a minimal Pd host patch plus:

- `jam.lua` for control logic and hardware interaction
- `fsynth.dsp` for the Faust DSP synth
- `scripts/compile.sh` (shared across patches) to produce a Pd-compatible Faust external

## Structure

- `template/` — reusable patch scaffold
- `examples/simple-synth/` — a basic playable synth patch
- `examples/arp-synth/` — a second patch with simple arpeggio behavior
- `scripts/setup.sh` — install local development tools on macOS
- `scripts/build.sh` — helper to compile a patch from the repo
- `scripts/deploy.sh` — helper to sync a patch folder to a target Organelle mount or path

## Local setup

1. Install the local toolchain on macOS:

```bash
cd organelle
scripts/setup.sh
```

2. Optionally save a default Organelle deploy path:

```bash
scripts/setup.sh --organelle-path /Volumes/Organelle/Patches/my-patch
```

3. After setup, build and deploy from your Mac using the repository files.

## Recommended VS Code extensions

This repository includes a workspace recommendation file at `.vscode/extensions.json`.
Recommended extensions for Organelle development include:

- `glen-anderson.vscode-faust` — Faust syntax highlighting for DSP source files.
- `timonwong.shellcheck` — Shell script linting for build and setup scripts.
- `foxundermoon.shell-format` — Shell script formatting and file support.
- `ms-vscode.cpptools` — C/C++ support for working with native externals if needed.
- `streetsidesoftware.code-spell-checker` — spelling checks for code and documentation.

## Getting started

1. Run the build script for that patch:

```bash
cd /path/to/organelle
scripts/build.sh examples/simple-synth
```

2. Deploy the patch to the Organelle:

```bash
scripts/deploy.sh examples/simple-synth
```

If you did not save a default Organelle path with `scripts/setup.sh --organelle-path`, pass the target explicitly:

```bash
scripts/deploy.sh examples/simple-synth /Volumes/Organelle/Patches/simple-synth
```

3. Load the patch on the Organelle and verify audio and control behavior.

## Notes

- The Organelle still uses Pd as the patch loader. This framework keeps Pd minimal and uses Faust for DSP plus Lua/Jam for control logic.
- The patch host is intentionally conservative: it routes note and message output from Jam into the synth and exposes knobs/buttons for hardware integration.
- Actual hardware hook-up on Organelle may require adjusting the patch messaging names if your Organelle firmware uses different message labels.

## Recommended workflow

- Edit `template/fsynth.dsp` or example `.dsp` files in a text editor.
- Use the web editor or SSH/VNC on the Organelle for patch deployment and reload.
- Keep the root repo local for version control and development of multiple patch variations.
