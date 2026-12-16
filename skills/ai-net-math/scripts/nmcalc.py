#!/usr/bin/env python3
"""Command-line front end for the netmath calculators.

  python3 nmcalc.py list                       # every calculator, grouped by topic
  python3 nmcalc.py <calculator> --help        # its parameters, with units and defaults
  python3 nmcalc.py <calculator> --param VALUE ... [--json]

Values take units: 1GB, 64MiB, 400Gbps, 50GB/s, 5us, 100m, 2km, 70B (params), 40%.
Output is Markdown (default) or JSON with every step: label, formula, substituted work, value, unit.
"""
from __future__ import annotations

import argparse
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from netmath import REGISTRY, run  # noqa: E402

TOPIC_ORDER = ["units", "compute", "collectives", "topology", "transport", "optics"]


def list_calcs() -> str:
    out = []
    for topic in TOPIC_ORDER:
        specs = [s for s in REGISTRY.values() if s.topic == topic]
        if not specs:
            continue
        out.append(f"\n[{topic}]")
        for s in specs:
            out.append(f"  {s.name:24s} {s.summary}")
    return "\n".join(out).lstrip("\n")


def build_parser(spec) -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(prog=f"nmcalc.py {spec.name}", description=spec.summary.replace("%", "%%"))
    for prm in spec.params:
        extra = {}
        if prm.choices:
            extra["choices"] = prm.choices
        dflt = "" if prm.default is None else f" (default {prm.default})"
        req = " [required]" if prm.required else ""
        p.add_argument(f"--{prm.name}", dest=prm.name.replace("-", "_"), default=None,
                       help=f"{prm.help} <{prm.kind}>{dflt}{req}".replace("%", "%%"), **extra)
    p.add_argument("--json", action="store_true", help="print JSON instead of Markdown")
    return p


def main(argv=None) -> int:
    argv = list(sys.argv[1:] if argv is None else argv)
    if not argv or argv[0] in ("-h", "--help", "help"):
        print(__doc__)
        print(list_calcs())
        return 0
    if argv[0] == "list":
        print(list_calcs())
        return 0
    name = argv[0]
    if name not in REGISTRY:
        print(f"unknown calculator {name!r}. Run: nmcalc.py list", file=sys.stderr)
        return 2
    spec = REGISTRY[name]
    args = build_parser(spec).parse_args(argv[1:])
    raw = {k: v for k, v in vars(args).items() if k != "json" and v is not None}
    try:
        calc = run(name, **raw)
    except ValueError as e:
        print(f"error: {e}", file=sys.stderr)
        return 2
    print(calc.to_json() if args.json else calc.to_markdown())
    return 0


if __name__ == "__main__":
    sys.exit(main())
