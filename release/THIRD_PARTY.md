# Third-party components in this wheel

This wheel is ProjectChrono built from source with three patches by XFlow
Energy. It contains, compiled in or bundled, the components below; each one's
license text is in this directory.

| Component | Version | License | Source |
|---|---|---|---|
| ProjectChrono | 10.0.0, commit 9faf13dd8f1128dd75ed233a9627027b0422c3f7, plus the patches in `chrono_patches/` of https://github.com/XFlow-Energy/pychrono_from_scratch | BSD-3-Clause (`Chrono-LICENSE`) | https://github.com/projectchrono/chrono |
| Eigen (header-only, compiled in) | 5.0.1 | MPL-2.0, with some files under BSD, Apache-2.0 and MINPACK terms (`Eigen-COPYING.*`) | https://gitlab.com/libeigen/eigen/-/tree/5.0.1 |
| Spectra (header-only, compiled in) | commit c4775ea4f2bbb10f95d4c4c4b7554f6ebcf0e9e7 | MPL-2.0 (`Spectra-LICENSE`) | https://github.com/yixuan/spectra/tree/c4775ea4f2bbb10f95d4c4c4b7554f6ebcf0e9e7 |
| Microsoft Visual C++ runtime (`msvcp140`, `vcomp140`) | Visual Studio 2022 | Microsoft Visual Studio redistributable code | Visual Studio 2022 redistributables |

Not bundled: Intel MKL and Intel OpenMP. They are this wheel's pip
requirements (`mkl`, `intel-openmp`) and come from PyPI under Intel's license.

The MPL-2.0 components are unmodified; their source is available at the links
above, at the versions listed.
