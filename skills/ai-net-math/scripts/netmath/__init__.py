"""netmath: small, tested calculators for AI/GPU networking math.

Importing the package registers every calculator in netmath.core.REGISTRY.
Use netmath.run(name, **params) from Python, or scripts/nmcalc.py from the shell.
"""
from .core import REGISTRY, Calc, run  # noqa: F401
from . import compute, collectives, topology, transport, optics  # noqa: F401  (registers calculators)

__all__ = ["REGISTRY", "Calc", "run"]
