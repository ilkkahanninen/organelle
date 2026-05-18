# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

A starter framework for building Organelle M synth patches without large Pure Data graphs. Each patch is a folder containing four source files: a minimal Pd host (`main.pd`), Lua control logic (`jam.lua`), a Faust DSP voice (`fsynth.dsp`), and `description.txt` (shown on-device when browsing patches). The Faust → Pd-external compile step lives once in [scripts/compile.sh](scripts/compile.sh) — patches do not carry their own build script.

## Common commands

```bash
# One-time local toolchain install (brew installs faust, pure-data, rsync)
scripts/setup.sh

# Save a default deploy target (used by deploy.sh when no arg is passed)
scripts/setup.sh --organelle-path /Volumes/Organelle/Patches/my-patch

# Build for the current host (fast, but on macOS produces .pd_darwin — NOT Organelle-compatible)
scripts/build.sh examples/simple-synth

# Build inside an ARMv7 Debian container — produces fsynth~.pd_linux that runs on Organelle M.
# First run builds the image (~2 min via QEMU emulation); subsequent runs reuse it.
scripts/build-docker.sh examples/simple-synth

# Deploy a patch via rsync. Target precedence: CLI arg > $ORGANELLE_PATH > .organelle-path file
scripts/deploy.sh examples/simple-synth [/Volumes/Organelle/Patches/simple-synth]
```

Compile-target rule: use `build-docker.sh` for anything that will be deployed to hardware. `build.sh` is only useful for syntax-checking Faust/Pd locally on macOS — its `.pd_darwin` output will not load on the Organelle. The docker variant emits `fsynth~.pd_linux` (ELF 32-bit ARM EABI5) matching the Organelle M's CPU. Override the target via `ORGANELLE_PLATFORM` (e.g. `linux/arm64`) if needed.

## Build output layout

Build artifacts are written **outside the source tree** to `build/<patch-name>/` at the repo root — never into the patch folder. The whole `/build/` tree is gitignored, so a full clean is just `rm -rf build/`. The shared [scripts/compile.sh](scripts/compile.sh) requires `PATCH_DIR` and `BUILD_DIR` env vars (no fallbacks — the wrapper scripts always set them). To compile by hand: `PATCH_DIR=$(pwd)/examples/simple-synth BUILD_DIR=$(pwd)/build/simple-synth scripts/compile.sh`.

`deploy.sh` is build-output-aware: it assembles `main.pd`, `jam.lua`, `description.txt` (from the source patch) plus `fsynth~.pd_linux` (from `build/<patch-name>/`) into a tempdir and rsyncs that to the target. Source files like `fsynth.dsp` and `compile.sh` are intentionally not deployed.

## Architecture

The runtime data flow inside a patch is:

```
Organelle hardware (notes, knobs) → main.pd `receive` objects
  → jam (Lua) `notein` / `msgin`
  → jam.noteout / jam.msgout
  → main.pd `route note msg` → unpack/expr → fsynth~ (Faust)
  → dac~
```

Key conventions baked into `template/main.pd`:

- `jam.lua` is loaded by a `loadbang` → `prepend load` → `jam` chain. The Lua callbacks (`init`, `notein`, `msgin`, `tick`) drive everything.
- Notes from `jam.noteout(note, vel)` are converted in Pd: MIDI → `freq` (`pow(2,($f1-69)/12)*440`), vel → `gain` (`/127`), and `gate` (vel > 0).
- Knob input is wired as `receive knobN` → `prepend msg knobN` → into `jam`, so knob handling is done in Lua (`msgin`), not Pd.
- Lua control messages must use these exact names to reach the Faust sliders via `route cutoff resonance mod shape`: **`cutoff`, `resonance`, `mod`, `shape`** (plus the auto-routed `freq`, `gain`, `gate`).
- Faust sliders in `fsynth.dsp` must declare the matching names with `hslider(...)`; the same standard set (`freq`, `gain`, `gate`, `cutoff`, `resonance`, `mod`, `shape`) is the contract between Pd, Jam, and Faust.

## Creating a new patch

Copy `template/` to a new folder under (or alongside) `examples/`, then edit:
- `jam.lua` — control logic. Use `jam.bpm`/`jam.tpb`, `held` table for held notes, `jam.every(fraction)` inside `tick(jam)` for clocked behaviour (see `examples/arp-synth/jam.lua` for an arpeggiator pattern).
- `fsynth.dsp` — DSP. Keep the standard slider names so the Pd host routes correctly; add new controls only if you also add the matching `prepend <name>` chain in `main.pd` and `jam.msgout("<name>", value)` in Lua.
- `description.txt` — patch description shown on the Organelle.

There is no per-patch `compile.sh` — the shared script in `scripts/compile.sh` handles every patch.

## Hardware-naming caveat

Per README: the Organelle firmware's actual message labels for knobs/buttons may differ from the `knob1..knob4` / `note` names used here. If hardware doesn't respond on a real device, adjust the `receive <name>` objects in `main.pd` (and the `msgin` command strings in `jam.lua`) to match the firmware in use.
