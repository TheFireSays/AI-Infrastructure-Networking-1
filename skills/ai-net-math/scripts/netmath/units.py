"""Unit parsing and formatting.

Conventions (match the curriculum's Math addendum and nccl-tests):
- Bytes use decimal prefixes (GB = 1e9 bytes) unless written with an "i" (GiB = 2**30).
- Rates written with a lowercase b ("400Gbps", "400Gb/s") are bits per second.
  Rates written with an uppercase B ("50GB/s", "50GBps") are bytes per second.
- Internally every rate is stored in BYTES per second, every size in bytes,
  every time in seconds, every length in meters.
"""
from __future__ import annotations

import math
import re

_DEC = {"": 1, "k": 1e3, "K": 1e3, "M": 1e6, "G": 1e9, "T": 1e12, "P": 1e15, "E": 1e18}
_BIN = {"Ki": 2**10, "Mi": 2**20, "Gi": 2**30, "Ti": 2**40, "Pi": 2**50}

_NUM = r"([-+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][-+]?\d+)?)"


def _num(text: str) -> float:
    return float(text.replace(",", "").replace("_", ""))


def parse_bytes(value) -> float:
    """'1GB' -> 1e9, '4KiB' -> 4096, '64MiB' -> 67108864, '512' -> 512 (bytes)."""
    if isinstance(value, (int, float)):
        return float(value)
    s = str(value).strip().replace(",", "").replace(" ", "")
    m = re.fullmatch(_NUM + r"((?:[KMGTP]i)|[kKMGTPE]?)(B|bytes?|b|bits?)?", s)
    if not m:
        raise ValueError(f"cannot parse size {value!r} (try 1GB, 4KiB, 512B)")
    n, prefix, unit = m.groups()
    mult = _BIN[prefix] if prefix in _BIN else _DEC[prefix]
    val = _num(n) * mult
    if unit in ("b", "bit", "bits"):
        val /= 8
    return val


def parse_rate(value) -> float:
    """Return BYTES per second. '400Gbps' -> 5e10, '50GB/s' -> 5e10, '450GBps' -> 4.5e11.

    A bare number is taken as bytes per second.
    """
    if isinstance(value, (int, float)):
        return float(value)
    s = str(value).strip().replace(",", "").replace(" ", "")
    m = re.fullmatch(_NUM + r"((?:[KMGTP]i)|[kKMGTPE]?)(b|B|bit|bits|byte|bytes)?(?:/s|ps|/sec)?", s)
    if not m:
        raise ValueError(f"cannot parse rate {value!r} (try 400Gbps, 400Gb/s, 50GB/s)")
    n, prefix, unit = m.groups()
    mult = _BIN[prefix] if prefix in _BIN else _DEC[prefix]
    val = _num(n) * mult
    if unit in ("b", "bit", "bits"):
        val /= 8
    return val


_TIME = {"s": 1, "sec": 1, "ms": 1e-3, "us": 1e-6, "µs": 1e-6, "ns": 1e-9,
         "ps": 1e-12, "min": 60, "m": 60, "h": 3600, "hr": 3600, "hours": 3600, "d": 86400}


def parse_time(value) -> float:
    """'5us' -> 5e-6, '10ms' -> 0.01, '5min' -> 300. A bare number is seconds."""
    if isinstance(value, (int, float)):
        return float(value)
    s = str(value).strip().replace(" ", "")
    m = re.fullmatch(_NUM + r"([a-zµ]*)", s)
    if not m or m.group(2) not in _TIME and m.group(2) != "":
        raise ValueError(f"cannot parse time {value!r} (try 5us, 2ms, 5min)")
    return _num(m.group(1)) * _TIME.get(m.group(2) or "s", 1)


_LEN = {"m": 1, "km": 1e3, "cm": 1e-2, "mm": 1e-3}


def parse_length(value) -> float:
    """'100m' -> 100, '2km' -> 2000. A bare number is meters."""
    if isinstance(value, (int, float)):
        return float(value)
    s = str(value).strip().replace(" ", "")
    m = re.fullmatch(_NUM + r"([a-z]*)", s)
    if not m or (m.group(2) and m.group(2) not in _LEN):
        raise ValueError(f"cannot parse length {value!r} (try 100m, 2km)")
    return _num(m.group(1)) * _LEN.get(m.group(2) or "m", 1)


def parse_count(value) -> float:
    """'70B' -> 7e10, '1T' -> 1e12, '4096' -> 4096, '1e12' -> 1e12 (plain counts, e.g. parameters)."""
    if isinstance(value, (int, float)):
        return float(value)
    s = str(value).strip().replace(",", "").replace(" ", "")
    m = re.fullmatch(_NUM + r"([kKMBGT]?)", s)
    if not m:
        raise ValueError(f"cannot parse count {value!r} (try 70B, 1T, 4096)")
    mult = {"": 1, "k": 1e3, "K": 1e3, "M": 1e6, "B": 1e9, "G": 1e9, "T": 1e12}[m.group(2)]
    return _num(m.group(1)) * mult


def parse_percent(value) -> float:
    """'40%' -> 0.4, '0.4' -> 0.4, '40' -> 0.4 (values above 1 are read as percent)."""
    if isinstance(value, (int, float)):
        v = float(value)
    else:
        s = str(value).strip()
        if s.endswith("%"):
            return _num(s[:-1]) / 100
        v = _num(s)
    return v / 100 if v > 1 else v


# ---------------------------------------------------------------- formatting

def _sig(x: float, digits: int = 4) -> str:
    if x == 0:
        return "0"
    if not math.isfinite(x):
        return str(x)
    mag = math.floor(math.log10(abs(x)))
    decimals = max(0, digits - 1 - mag)
    s = f"{x:,.{decimals}f}"
    if "." in s:
        s = s.rstrip("0").rstrip(".")
    return s


def _scaled(x: float, steps, unit: str) -> str:
    for mult, prefix in steps:
        if abs(x) >= mult:
            return f"{_sig(x / mult)} {prefix}{unit}"
    mult, prefix = steps[-1]
    return f"{_sig(x / mult)} {prefix}{unit}"


_BYTE_STEPS = [(1e15, "P"), (1e12, "T"), (1e9, "G"), (1e6, "M"), (1e3, "K"), (1, "")]


def fmt_bytes(x: float) -> str:
    return _scaled(x, _BYTE_STEPS, "B")


def fmt_bits(x_bits: float) -> str:
    return _scaled(x_bits, _BYTE_STEPS, "b")


def fmt_rate(bytes_per_s: float) -> str:
    """Show both forms, because mixing them is the classic slip: '50 GB/s (400 Gb/s)'."""
    return f"{_scaled(bytes_per_s, _BYTE_STEPS, 'B/s')} ({_scaled(bytes_per_s * 8, _BYTE_STEPS, 'b/s')})"


def fmt_time(s: float) -> str:
    a = abs(s)
    if a >= 86400 * 2:
        return f"{_sig(s / 86400)} days"
    if a >= 3600:
        return f"{_sig(s / 3600)} h"
    if a >= 60:
        return f"{_sig(s / 60)} min"
    if a >= 1:
        return f"{_sig(s)} s"
    if a >= 1e-3:
        return f"{_sig(s * 1e3)} ms"
    if a >= 1e-6:
        return f"{_sig(s * 1e6)} µs"
    if a >= 1e-9 or a == 0:
        return f"{_sig(s * 1e9)} ns"
    return f"{_sig(s * 1e12)} ps"


def fmt_num(x: float) -> str:
    return _sig(x)


def fmt_count(x: float) -> str:
    if float(x).is_integer() and abs(x) < 1e15:
        return f"{int(x):,}"
    return _sig(x)


def fmt_pct(x: float) -> str:
    return f"{_sig(x * 100)}%"
