#!/usr/bin/env bash
# Build the XFlow pychrono wheel for Linux, WITHOUT MKL, from a clean folder:
#
#   bash release/build_wheel_linux.sh [WORKDIR]
#
# The Linux twin of build_wheel.sh: same pinned sources and patches, PardisoMKL
# off (the kit solves with Chrono's own ChSolverSparseLU), CH_USE_SIMD off (no
# -march=native: the wheel runs on any processor of its kind), gcc from the system,
# auditwheel in place of delvewheel. CONFIGURE_ONLY=1 stops before compiling.
# Needs: bash, curl, tar, sha256sum, git, gcc/g++, uv.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK="${1:-${TMPDIR:-/tmp}/pychrono-build}"
JOBS="${JOBS:-$(nproc)}"
mkdir -p "$WORK"; WORK="$(cd "$WORK" && pwd)"
REPO="$(cd "$HERE/.." && pwd)"
case "$WORK/" in "$REPO/"*) echo "build_wheel_linux.sh: WORKDIR must be outside the repository" >&2; exit 1;; esac

CHRONO_SHA=9faf13dd8f1128dd75ed233a9627027b0422c3f7
CHRONO_URL=https://github.com/projectchrono/chrono/archive/$CHRONO_SHA.tar.gz
CHRONO_SUM=20f35ae6b56830cecfdccabada6a751a79a1ddb5fe3e3a5a009d1762d8beb376
EIGEN_VER=5.0.1
EIGEN_URL=https://gitlab.com/libeigen/eigen/-/archive/$EIGEN_VER/eigen-$EIGEN_VER.tar.gz
EIGEN_SUM=e9c326dc8c05cd1e044c71f30f1b2e34a6161a3b6ecf445d56b53ff1669e3dec
SPECTRA_SHA=c4775ea4f2bbb10f95d4c4c4b7554f6ebcf0e9e7
SPECTRA_URL=https://github.com/yixuan/spectra/archive/$SPECTRA_SHA.tar.gz
SPECTRA_SUM=79ae261f2a8ffa68d924c101d94bc7f092503123295d4845dd51bd12c18d5191
BUILD_NUMBER="${BUILD_NUMBER:-0}"   # 0 = a local build, never published

step() { echo; echo "=== $* ($(date -u +%H:%M:%SZ))"; }

fetch() {  # name url sha256 -> $WORK/src/<name>
    local name=$1 url=$2 sum=$3 tgz="$WORK/dl/$1.tar.gz"
    mkdir -p "$WORK/dl" "$WORK/src"
    if ! echo "$sum  $tgz" | sha256sum -c --status 2>/dev/null; then
        curl -fsSL -o "$tgz" "$url"
        echo "$sum  $tgz" | sha256sum -c --status || { echo "build_wheel_linux.sh: $name checksum mismatch" >&2; exit 1; }
    fi
    if [ ! -f "$WORK/src/$name.done" ]; then
        rm -rf "${WORK:?}/src/$name"; mkdir -p "$WORK/src/$name"
        tar -xzf "$tgz" -C "$WORK/src/$name" --strip-components=1
        touch "$WORK/src/$name.done"
    fi
}

# Trim the work folder from every source path the compiler records, so no build
# machine's folder is inside the wheel (the Linux twin of the Windows build's
# /d1trimfile). CMake reads these into CMAKE_CXX_FLAGS / CMAKE_C_FLAGS.
export CXXFLAGS="-ffile-prefix-map=$WORK/= ${CXXFLAGS:-}"
export CFLAGS="-ffile-prefix-map=$WORK/= ${CFLAGS:-}"

step "build venv (uv, CPython 3.12)"
VENV="$WORK/venv"
[ -x "$VENV/bin/python" ] || env -u VIRTUAL_ENV -u CONDA_PREFIX uv venv -q --python 3.12 "$VENV"
env -u CONDA_PREFIX VIRTUAL_ENV="$VENV" uv pip install -q --python "$VENV/bin/python" -r "$HERE/build-requirements-linux.txt"
PY="$VENV/bin/python"
NUMPY_INC="$("$PY" -c 'import numpy; print(numpy.get_include())')"
export PATH="$VENV/bin:$PATH"   # cmake, ninja, swig, patchelf from the venv

step "sources"
fetch chrono "$CHRONO_URL" "$CHRONO_SUM"
fetch eigen "$EIGEN_URL" "$EIGEN_SUM"
fetch spectra "$SPECTRA_URL" "$SPECTRA_SUM"
if [ ! -f "$WORK/src/chrono.patched" ]; then
    for p in "$REPO"/chrono_patches/*.patch; do
        echo "  applying $(basename "$p")"
        tr -d '\r' < "$p" | (cd "$WORK/src/chrono" && git apply -)
    done
    touch "$WORK/src/chrono.patched"
fi

step "Eigen $EIGEN_VER (header-only install, for its CMake config)"
if [ ! -f "$WORK/eigen/share/eigen3/cmake/Eigen3Config.cmake" ]; then
    cmake -S "$WORK/src/eigen" -B "$WORK/eigen-build" -G Ninja \
        -DCMAKE_INSTALL_PREFIX="$WORK/eigen" -DBUILD_TESTING=OFF -DEIGEN_BUILD_TESTING=OFF \
        -DEIGEN_BUILD_DOC=OFF -DEIGEN_BUILD_PKGCONFIG=OFF -DEIGEN_BUILD_DEMOS=OFF \
        -DEIGEN_BUILD_BLAS=OFF -DEIGEN_BUILD_LAPACK=OFF >/dev/null
    cmake --install "$WORK/eigen-build" >/dev/null
fi

step "configure Chrono (headless: core, fea, modal, python; PardisoMKL OFF)"
BLD="$WORK/build"
if [ ! -f "$BLD/build.ninja" ]; then
    cmake -S "$WORK/src/chrono" -B "$BLD" -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DCH_ENABLE_MODULE_PYTHON=ON \
        -DCH_ENABLE_MODULE_MODAL=ON \
        -DCH_USE_SIMD=OFF \
        -DCH_ENABLE_MODULE_PARDISO_MKL=OFF \
        -DCH_ENABLE_MODULE_MUMPS=OFF \
        -DCH_ENABLE_MODULE_IRRLICHT=OFF \
        -DCH_ENABLE_MODULE_VSG=OFF \
        -DCH_ENABLE_MODULE_POSTPROCESS=OFF \
        -DBUILD_DEMOS=OFF -DBUILD_TESTING=OFF -DBUILD_BENCHMARKING=OFF \
        -DEigen3_DIR="$WORK/eigen/share/eigen3/cmake" \
        -Dspectra_INCLUDE_DIR="$WORK/src/spectra/include" \
        -DPython3_EXECUTABLE="$PY" \
        -DSWIG_EXECUTABLE="$VENV/bin/swig" \
        -DNUMPY_INCLUDE_DIR="$NUMPY_INC" \
        ${EXTRA_CMAKE_ARGS:-}
fi

[ "${CONFIGURE_ONLY:-0}" = 1 ] && { step "configured: $BLD (CONFIGURE_ONLY=1, stopping)"; exit 0; }

step "build ($JOBS jobs)"
cmake --build "$BLD" -j "$JOBS"
PKG="$(dirname "$(find "$BLD" -name '_core*.so' -path '*pychrono*' | head -1)")"
for m in core fea modal; do
    ls "$PKG"/_$m*.so >/dev/null 2>&1 || { echo "build_wheel_linux.sh: _$m.so was not built" >&2; exit 1; }
done

step "package"
STAGE="$WORK/stage"
rm -rf "${STAGE:?}"; mkdir -p "$STAGE/pychrono"
cp "$PKG"/_*.so "$PKG"/*.py "$STAGE/pychrono/"
cp "$HERE/wheel_stage_linux/pychrono__init__.py" "$STAGE/pychrono/__init__.py"
cp "$HERE/wheel_stage_linux/pyproject.toml" "$HERE/wheel_stage/setup.py" "$STAGE/"
mkdir -p "$STAGE/licenses"
cp "$WORK/src/chrono/LICENSE" "$STAGE/licenses/Chrono-LICENSE"
for f in "$WORK"/src/eigen/COPYING.*; do cp "$f" "$STAGE/licenses/Eigen-$(basename "$f")"; done
cp "$WORK/src/spectra/LICENSE" "$STAGE/licenses/Spectra-LICENSE"
cp "$HERE/THIRD_PARTY_linux.md" "$STAGE/licenses/THIRD_PARTY_linux.md"
# libgomp is bundled by auditwheel below; its licence (GPL-3 with the GCC
# Runtime Library Exception) travels with it, from the Debian package.
cp /usr/share/doc/libgomp1/copyright "$STAGE/licenses/libgomp-copyright"
cp /usr/share/common-licenses/GPL-3 "$STAGE/licenses/GPL-3"
(cd "$STAGE" && "$PY" -m build --wheel --no-isolation -C--build-option=--build-number=$BUILD_NUMBER >/dev/null)
RAW="$(ls "$STAGE"/dist/*.whl)"
# Bundle the Chrono shared libraries (and libgomp) into the wheel.
LD_LIBRARY_PATH="$BLD/lib:$BLD/bin:${LD_LIBRARY_PATH:-}" \
    "$PY" -m auditwheel repair -w "$STAGE/wheelhouse" "$RAW"
OUT="$(ls "$STAGE"/wheelhouse/*.whl)"
mkdir -p "$REPO/dist"
cp "$OUT" "$REPO/dist/"
step "done: $REPO/dist/$(basename "$OUT")"
sha256sum "$REPO/dist/$(basename "$OUT")"
