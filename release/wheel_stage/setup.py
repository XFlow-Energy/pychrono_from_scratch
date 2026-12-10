"""The package holds compiled CPython 3.12 extension modules (`*.pyd`) that
setuptools does not build itself, so tell it the distribution is binary: the
wheel is then tagged cp312-cp312-win_amd64 with Root-Is-Purelib false, not
py3-none-any."""
from setuptools import Distribution, setup


class BinaryDistribution(Distribution):
    def has_ext_modules(self):
        return True


setup(distclass=BinaryDistribution)
