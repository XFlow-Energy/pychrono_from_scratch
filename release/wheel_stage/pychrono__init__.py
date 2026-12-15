"""Modal + PardisoMKL enabled HEADLESS PyChrono (XFlow Energy build).

ProjectChrono 10.0.0 (commit 9faf13d) with the modal module + a custom SWIG
binding, tapered-Timoshenko force recovery, and PardisoMKL (a direct sparse
solver for the indefinite saddle-point / KKT systems rigid constraints produce).
Ships NO visualization modules. MKL is a pip dependency (not bundled); see
https://github.com/XFlow-Energy/pychrono_from_scratch (release/).
"""
import os as _os, sys as _sys, pathlib as _pathlib
_idir = _pathlib.Path(__file__).parent.resolve()
if _sys.platform == "win32":
    for _d in (_idir, _pathlib.Path(_sys.prefix) / "Library" / "bin"):
        try:
            _os.add_dll_directory(str(_d))
        except Exception:
            pass
from .core import *
from . import core
from . import fea
from . import modal
