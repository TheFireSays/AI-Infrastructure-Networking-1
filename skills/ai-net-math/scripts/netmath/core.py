"""Step recorder and calculator registry.

Every calculator builds a `Calc`. Each `calc.step(...)` records:
  label    what this step finds, in plain words
  formula  the symbolic formula (so the agent can show the algebra)
  work     the formula with numbers substituted
  value    the number (SI base units: bytes, bytes/s, seconds, meters)
  unit     how to format it: bytes | rate | time | count | num | pct | db | dbm | length | text
The agent reads these back and narrates them; it never does the arithmetic itself.
"""
from __future__ import annotations

import json
from dataclasses import dataclass, field, asdict
from typing import Callable

from . import units as U

FORMATTERS: dict[str, Callable[[float], str]] = {
    "bytes": U.fmt_bytes,
    "rate": U.fmt_rate,
    "time": U.fmt_time,
    "count": U.fmt_count,
    "num": U.fmt_num,
    "pct": U.fmt_pct,
    "db": lambda x: f"{U.fmt_num(x)} dB",
    "dbm": lambda x: f"{U.fmt_num(x)} dBm",
    "length": lambda x: f"{U.fmt_num(x / 1000)} km" if abs(x) >= 1000 else f"{U.fmt_num(x)} m",
    "flops": lambda x: f"{x:.3g} FLOPs",
    "flops_rate": lambda x: f"{x:.3g} FLOP/s",
    "ratio": lambda x: f"{U.fmt_num(x)}:1",
    "per_s": lambda x: f"{x:.4g} /s",
    "bits_per_s": lambda x: f"{x:.4g} b/s",
    "text": lambda x: str(x),
}


def fmt(value, unit: str) -> str:
    return FORMATTERS.get(unit, U.fmt_num)(value)


@dataclass
class Step:
    label: str
    formula: str
    work: str
    value: float
    unit: str

    @property
    def shown(self) -> str:
        return fmt(self.value, self.unit)


@dataclass
class Calc:
    name: str
    title: str
    inputs: dict = field(default_factory=dict)       # name -> formatted string
    assumptions: list = field(default_factory=list)
    steps: list = field(default_factory=list)
    answer: dict = field(default_factory=dict)        # key -> Step (the headline numbers)
    notes: list = field(default_factory=list)

    def given(self, name: str, value, unit: str):
        self.inputs[name] = fmt(value, unit)
        return value

    def assume(self, text: str):
        self.assumptions.append(text)

    def step(self, label: str, formula: str, value: float, unit: str, work: str = "", key: str | None = None):
        s = Step(label, formula, work, value, unit)
        self.steps.append(s)
        if key:
            self.answer[key] = s
        return value

    def note(self, text: str):
        self.notes.append(text)

    # ---------------------------------------------------------------- output
    def to_dict(self) -> dict:
        return {
            "calculator": self.name,
            "title": self.title,
            "inputs": self.inputs,
            "assumptions": self.assumptions,
            "steps": [dict(asdict(s), shown=s.shown) for s in self.steps],
            "answer": {k: {"label": s.label, "value": s.value, "unit": s.unit, "shown": s.shown}
                       for k, s in self.answer.items()},
            "notes": self.notes,
        }

    def to_json(self) -> str:
        return json.dumps(self.to_dict(), indent=2, ensure_ascii=False)

    def to_markdown(self) -> str:
        out = [f"### {self.title}", ""]
        if self.inputs:
            out.append("**Given**")
            out += [f"- {k} = {v}" for k, v in self.inputs.items()]
            out.append("")
        if self.assumptions:
            out.append("**Assumptions**")
            out += [f"- {a}" for a in self.assumptions]
            out.append("")
        out.append("**Steps**")
        for i, s in enumerate(self.steps, 1):
            line = f"{i}. {s.label}: `{s.formula}`"
            numeric_work = any(ch.isdigit() for ch in s.work)
            if s.work and numeric_work:
                line += f" = {s.work}"
            line += f" = **{s.shown}**"
            if s.work and not numeric_work:
                line += f" {s.work}"
            out.append(line)
        out.append("")
        if self.answer:
            out.append("**Answer**")
            out += [f"- {s.label}: **{s.shown}**" for s in self.answer.values()]
            out.append("")
        if self.notes:
            out.append("**Notes**")
            out += [f"- {n}" for n in self.notes]
            out.append("")
        return "\n".join(out)


# ------------------------------------------------------------------ registry

@dataclass
class Param:
    name: str
    kind: str            # bytes | rate | time | length | count | int | float | pct | str | choice
    help: str
    default: object = None
    required: bool = False
    choices: tuple = ()


@dataclass
class Spec:
    name: str
    func: Callable
    summary: str
    params: list
    topic: str


REGISTRY: dict[str, Spec] = {}

PARSERS = {
    "bytes": U.parse_bytes,
    "rate": U.parse_rate,
    "time": U.parse_time,
    "length": U.parse_length,
    "count": U.parse_count,
    "int": lambda v: int(U.parse_count(v)),
    "float": float,
    "pct": U.parse_percent,
    "str": str,
    "choice": str,
}


def calculator(name: str, summary: str, topic: str, params: list):
    def wrap(func):
        REGISTRY[name] = Spec(name, func, summary, params, topic)
        return func
    return wrap


def run(name: str, **raw) -> Calc:
    """Run a calculator by name. Values may be strings with units ('400Gbps') or numbers in SI base units."""
    spec = REGISTRY[name]
    kwargs = {}
    for p in spec.params:
        v = raw.get(p.name, raw.get(p.name.replace("-", "_")))
        if v is None:
            if p.required:
                raise ValueError(f"{name}: missing required --{p.name}")
            v = p.default
        if v is not None and not (p.kind in ("bytes", "rate", "time", "length", "count", "float", "pct")
                                  and isinstance(v, (int, float))):
            v = PARSERS[p.kind](v)
        if p.kind == "choice" and v is not None and v not in p.choices:
            raise ValueError(f"{name}: --{p.name} must be one of {', '.join(p.choices)}")
        kwargs[p.name.replace("-", "_")] = v
    return spec.func(**kwargs)
