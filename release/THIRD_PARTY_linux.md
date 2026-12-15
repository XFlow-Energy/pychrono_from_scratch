# Third-party components in this wheel (Linux)

This wheel is ProjectChrono built from source with three patches by XFlow
Energy, for Linux, without MKL. It contains, compiled in or bundled, the
components below; each one's license text is in this directory.

| Component | Version | License | Source |
|---|---|---|---|
| ProjectChrono | 10.0.0, commit 9faf13dd8f1128dd75ed233a9627027b0422c3f7, plus the patches in `chrono_patches/` of https://github.com/XFlow-Energy/pychrono_from_scratch | BSD-3-Clause (`Chrono-LICENSE`) | https://github.com/projectchrono/chrono |
| Eigen (header-only, compiled in) | 5.0.1 | MPL-2.0, with some files under BSD, Apache-2.0 and MINPACK terms (`Eigen-COPYING.*`) | https://gitlab.com/libeigen/eigen/-/tree/5.0.1 |
| Spectra (header-only, compiled in) | commit c4775ea4f2bbb10f95d4c4c4b7554f6ebcf0e9e7 | MPL-2.0 (`Spectra-LICENSE`) | https://github.com/yixuan/spectra/tree/c4775ea4f2bbb10f95d4c4c4b7554f6ebcf0e9e7 |
| GNU OpenMP runtime, `libgomp` (bundled in `pychrono.libs/`) | GCC 14, Debian 13 package `libgomp1` | GPL-3.0-or-later WITH GCC-exception-3.1 (`libgomp-copyright`, `GPL-3`) | https://gcc.gnu.org, and the Debian source package `gcc-14` |

Not included: Intel MKL and Intel OpenMP (this build has no PardisoMKL), and
no Microsoft runtime. numpy is this wheel's pip requirement and comes from
PyPI under its own license.

The MPL-2.0 components are unmodified; their source is available at the links
above, at the versions listed.
