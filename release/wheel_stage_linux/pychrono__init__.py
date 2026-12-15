"""Modal enabled HEADLESS PyChrono, Linux build without MKL (XFlow Energy build).

ProjectChrono 10.0.0 (commit 9faf13d) with the modal module + a custom SWIG
binding and tapered-Timoshenko force recovery. The linear solver is Chrono's
own ChSolverSparseLU (Eigen); PardisoMKL is NOT built. Ships NO visualization
modules. See https://github.com/XFlow-Energy/pychrono_from_scratch (release/).
"""
from .core import *
from . import core
from . import fea
from . import modal
