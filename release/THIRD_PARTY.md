# Third-party components in this wheel

This wheel is ProjectChrono built from source with three patches by XFlow
Energy. It contains, compiled in or bundled, the components below; each one's
license text is in this directory.

| Component | Version | License | Source |
|---|---|---|---|
| ProjectChrono | 11.0.0-beta.3, commit 148ca728a08ccc1216cc1c8cefc5c9518a4551ac, plus the patches in `chrono_patches/` of https://github.com/XFlow-Energy/pychrono_from_scratch | BSD-3-Clause (`Chrono-LICENSE`) | https://github.com/projectchrono/chrono |
| Eigen (header-only, compiled in) | 5.0.1 | MPL-2.0, with some files under BSD, Apache-2.0 and MINPACK terms (`Eigen-COPYING.*`) | https://gitlab.com/libeigen/eigen/-/tree/5.0.1 |
| Spectra (header-only, compiled in) | 1.2.0, commit 6841bcbacaa0f0a8446210314e682057a084be4e, as shipped inside Chrono (`src/chrono_thirdparty/spectra`) | MPL-2.0 (`Spectra-LICENSE`) | https://github.com/yixuan/spectra/tree/v1.2.0 |
| yaml-cpp (`yaml-cpp.dll`, bundled) | 0.8.0, as shipped inside Chrono (`src/chrono_thirdparty/yaml-cpp`) | MIT (`yaml-cpp-LICENSE`) | https://github.com/jbeder/yaml-cpp |
| Microsoft Visual C++ runtime (`msvcp140`, `vcomp140`) | Visual Studio 2022 | Microsoft Visual Studio redistributable code | Visual Studio 2022 redistributables |

Not bundled: Intel MKL and Intel OpenMP. They are this wheel's pip
requirements (`mkl`, `intel-openmp`) and come from PyPI under Intel's license.

The MPL-2.0 components are unmodified; their source is available at the links
above, at the versions listed.
