"""Fabric sizing: oversubscription, bisection, Clos / fat-tree, rails, tori (Math addendum B7-B9)."""
from __future__ import annotations

import math

from .core import Calc, Param, calculator
from . import units as U


@calculator(
    "oversubscription",
    "Oversubscription ratio at a switch tier (downlink ÷ uplink capacity) and the worst-case per-host rate.",
    "topology",
    [
        Param("down-ports", "int", "ports facing hosts", required=True),
        Param("up-ports", "int", "ports facing the next tier", required=True),
        Param("down-rate", "rate", "rate per down port", default="400Gbps"),
        Param("up-rate", "rate", "rate per up port (defaults to down rate)"),
    ],
)
def oversubscription(down_ports, up_ports, down_rate, up_rate=None):
    up_rate = up_rate or down_rate
    c = Calc("oversubscription", "Oversubscription")
    c.given("down ports", down_ports, "count")
    c.given("up ports", up_ports, "count")
    c.given("down rate", down_rate, "rate")
    c.given("up rate", up_rate, "rate")
    d = c.step("Downlink capacity", "down ports × rate", down_ports * down_rate, "rate")
    u = c.step("Uplink capacity", "up ports × rate", up_ports * up_rate, "rate")
    r = c.step("Oversubscription", "down ÷ up", d / u, "ratio", key="ratio")
    c.step("Worst-case per-host rate across the tier", "host rate ÷ ratio", down_rate / max(r, 1), "rate", key="per_host")
    c.note("AI back-ends are built 1:1 because synchronized collectives make every host cross the uplinks at once.")
    return c


@calculator(
    "bisection",
    "Full-bisection bandwidth = hosts ÷ 2 × link rate (optionally divided by an oversubscription ratio).",
    "topology",
    [
        Param("hosts", "int", "endpoints (GPUs/NICs)", required=True),
        Param("rate", "rate", "rate per host", default="400Gbps"),
        Param("oversub", "float", "oversubscription ratio (1 = non-blocking)", default=1.0),
    ],
)
def bisection(hosts, rate, oversub):
    c = Calc("bisection", "Bisection bandwidth")
    c.given("hosts", hosts, "count")
    c.given("rate", rate, "rate")
    c.given("oversubscription", oversub, "ratio")
    b = c.step("Full bisection", "(hosts ÷ 2) × rate", hosts / 2 * rate, "rate", key="full")
    if oversub != 1:
        c.step("Bisection with oversubscription", "full ÷ ratio", b / oversub, "rate", key="effective")
    return c


@calculator(
    "clos",
    "Size a 1:1 (or oversubscribed-leaf) Clos/fat-tree: tiers needed, leaves, spines, super-spines, links, "
    "transceivers, and rail layout.",
    "topology",
    [
        Param("hosts", "int", "GPUs (one NIC port each)", required=True),
        Param("radix", "int", "k = usable ports per switch at host speed (e.g. 51.2T: 128 at 400G, 64 at 800G)", required=True),
        Param("gpus-per-node", "int", "GPUs per node, to lay out rails (0 to skip)", default=0),
        Param("leaf-oversub", "float", "leaf down:up ratio (1 = fat-tree)", default=1.0),
        Param("tiers", "int", "force 2 or 3 tiers (0 = pick the smallest that fits)", default=0),
    ],
)
def clos(hosts, radix, gpus_per_node, leaf_oversub, tiers):
    k, H = radix, hosts
    c = Calc("clos", f"Clos sizing: {H:,} hosts, radix {k}")
    c.given("hosts", H, "count")
    c.given("k (radix)", k, "count")
    down = int(k * leaf_oversub / (leaf_oversub + 1))
    up = k - down
    c.given("leaf down:up", f"{down}:{up}", "text")
    if leaf_oversub == 1:
        c.step("Two-tier limit", "k²/2", k * k / 2, "count")
        c.step("Three-tier limit", "k³/4", k ** 3 / 4, "count")
        two_max = k * k / 2
    else:
        two_max = k * down
        c.step("Two-tier limit", "k × leaf down ports", two_max, "count")
    if tiers == 0:
        tiers = 2 if H <= two_max else 3
    c.step("Tiers needed", "2 if hosts ≤ two-tier limit else 3", tiers, "count", key="tiers")
    leaves = c.step("Leaves", "⌈hosts ÷ leaf down ports⌉", math.ceil(H / down), "count", work=f"⌈{H} ÷ {down}⌉", key="leaves")
    l2s = c.step("Leaf-to-next-tier links", "leaves × leaf up ports", leaves * up, "count", key="leaf_links")
    if tiers == 2:
        spines = c.step("Spines", "⌈links ÷ k⌉", math.ceil(l2s / k), "count", work=f"⌈{l2s} ÷ {k}⌉", key="spines")
        sw = c.step("Switches in all", "leaves + spines", leaves + spines, "count", key="switches")
        fabric_links = l2s
    else:
        c.assume("Three-tier fat-tree: pods of k/2 leaves + k/2 spines; spines use k/2 ports down and k/2 up to super-spines.")
        pod_hosts = down * (k // 2)
        pods = c.step("Pods", "⌈hosts ÷ (leaf down × k/2)⌉", math.ceil(H / pod_hosts), "count", key="pods")
        spines = c.step("Spines (aggregation)", "⌈leaf links ÷ (k/2)⌉", math.ceil(l2s / (k // 2)), "count", key="spines")
        s2ss = c.step("Spine-to-super-spine links", "spines × k/2", spines * (k // 2), "count")
        ss = c.step("Super-spines (core)", "⌈links ÷ k⌉", math.ceil(s2ss / k), "count", key="super_spines")
        sw = c.step("Switches in all", "leaves + spines + super-spines", leaves + spines + ss, "count", key="switches")
        fabric_links = l2s + s2ss
    c.step("Switch-to-switch links", "sum over tiers", fabric_links, "count")
    c.step("Transceivers on switch-to-switch links", "links × 2 ends", fabric_links * 2, "count", key="optics")
    c.step("Host links (often copper/AEC in the rack)", "hosts", H, "count")
    if gpus_per_node:
        rails = gpus_per_node
        c.step("Rails", "GPUs per node", rails, "count")
        c.step("Leaves per rail", "leaves ÷ rails", leaves / rails, "num", key="leaves_per_rail")
        c.step("Nodes per rail group (one leaf from each rail)", "leaf down ports", down, "count")
        if leaves % rails:
            c.note("Leaves don't divide evenly into rails; round up to a whole number of rail groups.")
    c.note("Check the radix at the port speed you plan: a 51.2 Tb/s switch is 128 × 400G or 64 × 800G.")
    return c


@calculator(
    "torus",
    "k-ary 2D or 3D torus: nodes, links per node, diameter and bisection in links, versus a 1:1 fat-tree.",
    "topology",
    [
        Param("k", "int", "nodes per dimension", required=True),
        Param("dims", "int", "2 or 3", default=2),
    ],
)
def torus(k, dims):
    c = Calc("torus", f"{k}-ary {dims}D torus")
    c.given("k", k, "count")
    c.given("dimensions", dims, "count")
    n = c.step("Nodes", "k^d", k ** dims, "count", key="nodes")
    c.step("Links per node", "2d", 2 * dims, "count")
    c.step("Total links", "nodes × d", n * dims, "count")
    c.step("Diameter (hops)", "d × ⌊k/2⌋", dims * (k // 2), "count", key="diameter")
    b = c.step("Bisection (links cut)", "2 × k^(d-1)", 2 * k ** (dims - 1), "count", key="bisection")
    ft = c.step("1:1 fat-tree bisection for the same nodes (links)", "nodes ÷ 2", n / 2, "count")
    c.step("Torus share of fat-tree bisection", "torus ÷ fat-tree", b / ft, "pct")
    c.note("Tori need no switches and short cables but much less bisection: fine for neighbor collectives, weak at all-to-all.")
    return c
