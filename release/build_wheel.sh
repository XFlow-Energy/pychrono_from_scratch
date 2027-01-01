#!/usr/bin/env bash
# Build the XFlow pychrono wheel from source, from a clean folder, in one command:
#
#   bash release/build_wheel.sh [WORKDIR]
#
# WORKDIR (default: $TMPDIR/pychrono-build, or /tmp) holds the downloads, the
# sources, the build tree and the Python build venv; it is safe to delete after.
# A rerun reuses what is already there (verified downloads, configured tree,
# ninja's incremental build; CONFIGURE_ONLY=1 stops before compiling). The
# finished wheel is written to dist/ at the repository root (gitignored); it is
# published as a GitHub Release asset, never committed.
#
# Needs: Git Bash (or any bash with curl, tar, sha256sum, git), uv, and Visual
# Studio 2022 Build Tools with the x64 C++ toolset (found through vswhere by
# msvc.bat). Every other tool comes from build-requirements.txt into a uv venv on
# a uv-provided CPython 3.12. Windows x64 only: the wheel is cp312-cp312-win_amd64.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK="${1:-${TMPDIR:-/tmp}/pychrono-build}"
JOBS="${JOBS:-$(nproc)}"
mkdir -p "$WORK"; WORK="$(cd "$WORK" && pwd)"
REPO="$(cd "$HERE/.." && pwd)"
case "$WORK/" in "$REPO/"*) echo "build_wheel.sh: WORKDIR must be outside the repository" >&2; exit 1;; esac

# Pinned sources: Chrono 11.0.0-beta.3 as patched by chrono_patches/; Eigen 5.0.1.
# Spectra 1.2.0 and yaml-cpp 0.8.0 come inside Chrono 11 (src/chrono_thirdparty/).
CHRONO_SHA=148ca728a08ccc1216cc1c8cefc5c9518a4551ac
CHRONO_URL=https://github.com/projectchrono/chrono/archive/$CHRONO_SHA.tar.gz
CHRONO_SUM=9b1f99ec48fab24886479674713ffa69c41ab3a99db2cfaf15bd23348af96cab
EIGEN_VER=5.0.1
EIGEN_URL=https://gitlab.com/libeigen/eigen/-/archive/$EIGEN_VER/eigen-$EIGEN_VER.tar.gz
EIGEN_SUM=e9c326dc8c05cd1e044c71f30f1b2e34a6161a3b6ecf445d56b53ff1669e3dec
BUILD_NUMBER=10  # bump for every published binary; the release tag and the kit's URL carry it

w() { cygpath -w "$1" 2>/dev/null || echo "$1"; }
# cmd.exe through Git Bash: without these, MSYS rewrites the /c switch into a
# path and cmd.exe starts interactive, reads EOF and exits 0 having built nothing.
msvc() { MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*' cmd.exe /d /c "$(w "$HERE/msvc.bat")" "$@"; }
step() { echo; echo "=== $* ($(date -u +%H:%M:%SZ))"; }

fetch() {  # name url sha256 -> $WORK/src/<name>
    local name=$1 url=$2 sum=$3 tgz="$WORK/dl/$1.tar.gz"
    mkdir -p "$WORK/dl" "$WORK/src"
    if ! echo "$sum  $tgz" | sha256sum -c --status 2>/dev/null; then
        curl -fsSL -o "$tgz" "$url"
        echo "$sum  $tgz" | sha256sum -c --status || { echo "build_wheel.sh: $name checksum mismatch" >&2; exit 1; }
    fi
    if [ ! -f "$WORK/src/$name.done" ]; then
        rm -rf "${WORK:?}/src/$name"; mkdir -p "$WORK/src/$name"
        tar -xzf "$tgz" -C "$WORK/src/$name" --strip-components=1
        touch "$WORK/src/$name.done"
    fi
}

# Trim the work folder from every source path the compiler records, so that no
# build machine's folder is inside the wheel.
export CL="/d1trimfile:$(w "$WORK")\\ ${CL:-}"

step "build venv (uv, CPython 3.12)"
VENV="$WORK/venv"
[ -x "$VENV/Scripts/python.exe" ] || env -u VIRTUAL_ENV -u CONDA_PREFIX uv venv -q --python 3.12 "$VENV"
env -u CONDA_PREFIX VIRTUAL_ENV="$VENV" uv pip install -q --python "$VENV/Scripts/python.exe" -r "$HERE/build-requirements.txt"
PY="$VENV/Scripts/python.exe"
NUMPY_INC="$("$PY" -c 'import numpy; print(numpy.get_include())')"
export PATH="$VENV/Scripts:$PATH"   # cmake, ninja, swig from the venv

step "sources"
fetch chrono "$CHRONO_URL" "$CHRONO_SUM"
fetch eigen "$EIGEN_URL" "$EIGEN_SUM"
if [ ! -f "$WORK/src/chrono.patched" ]; then
    for p in "$REPO"/chrono_patches/*.patch; do
        echo "  applying $(basename "$p")"
        # A Windows clone with core.autocrlf checks the patches out with CRLF;
        # Chrono's sources are LF, so normalise before applying.
        tr -d '\r' < "$p" | (cd "$WORK/src/chrono" && git apply -)
    done
    touch "$WORK/src/chrono.patched"
fi

step "Eigen $EIGEN_VER (header-only install, for its CMake config)"
if [ ! -f "$WORK/eigen/share/eigen3/cmake/Eigen3Config.cmake" ]; then
    msvc cmake -S "$(w "$WORK/src/eigen")" -B "$(w "$WORK/eigen-build")" -G Ninja \
        -DCMAKE_INSTALL_PREFIX="$(w "$WORK/eigen")" -DBUILD_TESTING=OFF -DEIGEN_BUILD_TESTING=OFF \
        -DEIGEN_BUILD_DOC=OFF -DEIGEN_BUILD_PKGCONFIG=OFF -DEIGEN_BUILD_DEMOS=OFF \
        -DEIGEN_BUILD_BLAS=OFF -DEIGEN_BUILD_LAPACK=OFF >/dev/null
    msvc cmake --install "$(w "$WORK/eigen-build")" >/dev/null
fi

step "configure Chrono (headless: core, fea, modal, PardisoMKL, python)"
BLD="$WORK/build"
if [ ! -f "$BLD/build.ninja" ]; then
    msvc cmake -S "$(w "$WORK/src/chrono")" -B "$(w "$BLD")" -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DCH_ENABLE_MODULE_PYTHON=ON \
        -DCH_ENABLE_MODULE_MODAL=ON \
        -DCH_ENABLE_MODULE_PARDISO_MKL=ON \
        -DCH_ENABLE_MODULE_IRRLICHT=OFF \
        -DCH_ENABLE_MODULE_VSG=OFF \
        -DCH_ENABLE_MODULE_POSTPROCESS=OFF \
        -DBUILD_DEMOS=OFF -DBUILD_TESTING=OFF -DBUILD_BENCHMARKING=OFF \
        -DEigen3_DIR="$(w "$WORK/eigen/share/eigen3/cmake")" \
        -DMKL_DIR="$(w "$VENV/Library/lib/cmake/mkl")" \
        -DPython3_EXECUTABLE="$(w "$PY")" \
        -DSWIG_EXECUTABLE="$(w "$VENV/Scripts/swig.exe")" \
        -DNUMPY_INCLUDE_DIR="$NUMPY_INC"
fi

[ "${CONFIGURE_ONLY:-0}" = 1 ] && { step "configured: $BLD (CONFIGURE_ONLY=1, stopping)"; exit 0; }

step "build ($JOBS jobs)"
msvc cmake --build "$(w "$BLD")" -j "$JOBS"
for m in core fea modal pardisomkl; do
    [ -f "$BLD/bin/pychrono/_$m.pyd" ] || { echo "build_wheel.sh: _$m.pyd was not built" >&2; exit 1; }
done

step "package"
STAGE="$WORK/stage"
rm -rf "${STAGE:?}"; mkdir -p "$STAGE/pychrono"
cp "$BLD"/bin/pychrono/_*.pyd "$BLD"/bin/pychrono/*.py "$STAGE/pychrono/"
cp "$HERE/wheel_stage/pychrono__init__.py" "$STAGE/pychrono/__init__.py"
cp "$HERE/wheel_stage/pyproject.toml" "$HERE/wheel_stage/setup.py" "$STAGE/"
# Redistribution terms: Chrono (BSD-3-Clause), Eigen and Spectra (MPL-2.0,
# compiled in) and yaml-cpp (MIT, bundled as a DLL) require their notices to
# travel with the binary. They land in
# the wheel's .dist-info/licenses/ (pyproject.toml, license-files).
mkdir -p "$STAGE/licenses"
cp "$WORK/src/chrono/LICENSE" "$STAGE/licenses/Chrono-LICENSE"
for f in "$WORK"/src/eigen/COPYING.*; do cp "$f" "$STAGE/licenses/Eigen-$(basename "$f")"; done
cp "$WORK/src/chrono/src/chrono_thirdparty/spectra/LICENSE" "$STAGE/licenses/Spectra-LICENSE"
cp "$WORK/src/chrono/src/chrono_thirdparty/yaml-cpp/LICENSE" "$STAGE/licenses/yaml-cpp-LICENSE"
cp "$HERE/THIRD_PARTY.md" "$STAGE/licenses/THIRD_PARTY.md"
(cd "$STAGE" && "$PY" -m build --wheel --no-isolation -C--build-option=--build-number=$BUILD_NUMBER >/dev/null)
RAW="$(ls "$STAGE"/dist/*.whl)"
# Bundle the Chrono and MSVC runtime DLLs; leave MKL and Intel OpenMP out, they
# are the wheel's pip requirements and __init__.py adds <prefix>/Library/bin.
"$PY" -m delvewheel repair --add-path "$(w "$BLD/bin")" \
    --exclude "mkl_*.dll;libiomp5md.dll" -w "$(w "$STAGE/wheelhouse")" "$(w "$RAW")"
OUT="$(ls "$STAGE"/wheelhouse/*.whl)"
mkdir -p "$REPO/dist"
cp "$OUT" "$REPO/dist/"
step "done: $REPO/dist/$(basename "$OUT")"
sha256sum "$REPO/dist/$(basename "$OUT")"
