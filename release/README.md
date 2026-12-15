# Building and publishing the pychrono wheel

The turbine design kit installs pychrono from a **GitHub Release asset of this
repository**, pinned by sha256 in its `uv.lock`. The wheel is built once per
change, here, and never committed to any repository.

## Build

From Git Bash, in a clone of this repository:

```
bash release/build_wheel.sh [WORKDIR]
```

- Needs Visual Studio 2022 Build Tools with "Desktop development with C++"
  (found through vswhere), uv, and Git Bash. Everything else comes from
  `build-requirements.txt` into a uv venv on CPython 3.12.
- `WORKDIR` (default `$TMPDIR/pychrono-build`) must be outside this repository.
  A full build from an empty folder takes about 30 minutes on 8 cores.
- Sources are pinned by sha256 in the script: Chrono 10.0.0 (commit 9faf13dd)
  plus `chrono_patches/`, Eigen 5.0.1, Spectra develop (c4775ea4).
- Output: `dist/pychrono-10.0.0-<build>-cp312-cp312-win_amd64.whl`. The Chrono
  DLLs and MSVC runtime are bundled (delvewheel); MKL and Intel OpenMP are
  pip requirements, not bundled. License notices are in the wheel's
  `.dist-info/licenses/` (see `THIRD_PARTY.md`).

## Check

```
uv venv --python 3.12 check && uv pip install --python check dist/pychrono-*.whl
check/Scripts/python release/modal_gate.py      # expects 0.1025 %, GATE PASS
```

## Publish

1. Bump `BUILD_NUMBER` in `build_wheel.sh` for every new binary, commit, and
   build from that commit.
2. `gh release create pychrono-10.0.0-<build> dist/pychrono-10.0.0-<build>-cp312-cp312-win_amd64.whl --target <commit> --title "pychrono 10.0.0 build <build>"`
3. In the kit, point `frame`'s `[tool.uv.sources] pychrono` at the asset URL,
   change the pin to the new build, and run `uv lock`.

A published asset is never replaced: the kit's lock records its hash, so a new
binary is always a new build number and a new release.
