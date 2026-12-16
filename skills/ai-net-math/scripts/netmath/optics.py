"""Optical budgets, BER/FEC, reliability and checkpoint intervals (Math addendum B16-B17)."""
from __future__ import annotations

import math

from .core import Calc, Param, calculator


@calculator(
    "dbm",
    "Convert optical power between mW and dBm (dBm = 10·log10(mW)).",
    "optics",
    [
        Param("mw", "float", "power in mW"),
        Param("dbm", "float", "power in dBm"),
    ],
)
def dbm(mw=None, dbm=None):
    c = Calc("dbm", "dBm conversion")
    if mw is not None:
        c.given("power", mw, "num")
        c.step("dBm", "10 × log10(mW)", 10 * math.log10(mw), "dbm", key="dbm")
    if dbm is not None:
        c.given("dBm", dbm, "dbm")
        c.step("mW", "10^(dBm ÷ 10)", 10 ** (dbm / 10), "num", work="mW", key="mw")
    if mw is None and dbm is None:
        raise ValueError("give --mw or --dbm")
    return c


@calculator(
    "link-budget",
    "Optical margin = (Tx power - Rx sensitivity) - (fiber + connector + splice loss).",
    "optics",
    [
        Param("tx", "float", "transmit power, dBm", required=True),
        Param("rx-sens", "float", "receiver sensitivity, dBm", required=True),
        Param("km", "float", "fiber length, km", default=0.0),
        Param("db-per-km", "float", "fiber loss, dB/km (SMF ≈ 0.4 at 1310 nm, ≈ 0.25 at 1550 nm)", default=0.4),
        Param("connectors", "int", "connector count", default=0),
        Param("db-per-connector", "float", "loss per connector, dB", default=0.5),
        Param("splices", "int", "splice count", default=0),
        Param("db-per-splice", "float", "loss per splice, dB", default=0.1),
        Param("other-db", "float", "other loss (mux/demux, patch panels, penalties), dB", default=0.0),
    ],
)
def link_budget(tx, rx_sens, km, db_per_km, connectors, db_per_connector, splices, db_per_splice, other_db):
    c = Calc("link-budget", "Optical link budget")
    budget = c.step("Power budget", "Tx - Rx sensitivity", tx - rx_sens, "db", work=f"{tx:g} - ({rx_sens:g})")
    f = c.step("Fiber loss", "km × dB/km", km * db_per_km, "db")
    k = c.step("Connector loss", "connectors × dB each", connectors * db_per_connector, "db")
    s = c.step("Splice loss", "splices × dB each", splices * db_per_splice, "db")
    loss = c.step("Total loss", "fiber + connectors + splices + other", f + k + s + other_db, "db", key="loss")
    m = c.step("Margin", "budget - loss", budget - loss, "db", key="margin")
    c.note("Negative margin will not link; under ~3 dB leaves little room for aging and dirty connectors. Use datasheet values.")
    return c


@calculator(
    "ber",
    "Errored bits per second from BER, FEC overhead for RS(544,514) KP4, and margin to the pre-FEC limit.",
    "optics",
    [
        Param("ber", "float", "pre-FEC bit error rate, e.g. 1e-5", required=True),
        Param("rate", "rate", "line rate", default="400Gbps"),
        Param("fec-limit", "float", "pre-FEC BER threshold (KP4 commonly quoted ≈ 2.4e-4)", default=2.4e-4),
    ],
)
def ber(ber, rate, fec_limit):
    c = Calc("ber", "BER and FEC")
    c.given("BER", ber, "num")
    c.given("rate", rate, "rate")
    c.step("Errored bits per second", "BER × bit rate", ber * rate * 8, "per_s", key="errors_per_s")
    c.step("KP4 FEC overhead", "544 ÷ 514 - 1", 544 / 514 - 1, "pct")
    c.step("Headroom to the FEC limit", "log10(limit ÷ BER)", math.log10(fec_limit / ber), "num", work="decades", key="decades")
    c.note("A rising corrected-codeword count is a link failing slowly; watch it before flaps stall a job.")
    return c


@calculator(
    "checkpoint",
    "Cluster MTBF from part count and failure rate, and Young's checkpoint interval τ ≈ √(2·C·MTBF).",
    "optics",
    [
        Param("parts", "count", "number of parts (optics, GPUs, ...)", required=True),
        Param("rate-per-hour", "float", "failure rate per part per hour", required=True),
        Param("checkpoint-time", "time", "C = time to write one checkpoint", default="5min"),
    ],
)
def checkpoint(parts, rate_per_hour, checkpoint_time):
    c = Calc("checkpoint", "Failures and checkpoint interval")
    c.given("parts", parts, "count")
    c.given("rate per part", rate_per_hour, "num")
    c.given("C", checkpoint_time, "time")
    r = c.step("Cluster failure rate (per hour)", "parts × rate", parts * rate_per_hour, "num")
    mtbf = c.step("Cluster MTBF", "1 ÷ cluster rate", 3600 / r, "time", key="mtbf")
    c.step("Checkpoint interval (Young)", "√(2 × C × MTBF)", math.sqrt(2 * checkpoint_time * mtbf), "time", key="interval")
    return c
