"""Tests for the netmath calculators.

Most expected values are the worked examples in the curriculum's Math addendum, so a passing
suite means the code reproduces the hand-worked numbers. The switch-collective tests also check
the closed-form identities from How to Scale Your Model (Quiz 4, Question 1) over many random sizes.

Run from the skill folder:  python3 -m unittest discover -s tests -v
"""
import json
import math
import os
import random
import subprocess
import sys
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPTS = os.path.join(os.path.dirname(HERE), "scripts")
sys.path.insert(0, SCRIPTS)

import netmath  # noqa: E402
from netmath import units as U  # noqa: E402

GB, MB, KB = 1e9, 1e6, 1e3


def ans(calc, key):
    return calc.answer[key].value


class Units(unittest.TestCase):
    def test_rates(self):
        self.assertEqual(U.parse_rate("400Gbps"), 50e9)
        self.assertEqual(U.parse_rate("400Gb/s"), 50e9)
        self.assertEqual(U.parse_rate("50GB/s"), 50e9)
        self.assertEqual(U.parse_rate("3.35TB/s"), 3.35e12)
        self.assertEqual(U.parse_rate("800G"), 800e9)  # bare prefix: bytes/s

    def test_sizes(self):
        self.assertEqual(U.parse_bytes("4KiB"), 4096)
        self.assertEqual(U.parse_bytes("1GB"), 1e9)
        self.assertEqual(U.parse_bytes("16MiB"), 16 * 2**20)
        self.assertEqual(U.parse_bytes("8Gb"), 1e9)

    def test_time_length_count_pct(self):
        self.assertAlmostEqual(U.parse_time("5us"), 5e-6)
        self.assertAlmostEqual(U.parse_time("5min"), 300)
        self.assertEqual(U.parse_length("2km"), 2000)
        self.assertEqual(U.parse_count("70B"), 70e9)
        self.assertEqual(U.parse_percent("40%"), 0.4)
        self.assertEqual(U.parse_percent("0.1%"), 0.001)

    def test_formatting(self):
        self.assertEqual(U.fmt_rate(50e9), "50 GB/s (400 Gb/s)")
        self.assertEqual(U.fmt_time(2.5e-3), "2.5 ms")


class Compute(unittest.TestCase):
    def test_wire_time(self):
        c = netmath.run("wire-time", size="4096B", rate="400Gbps", length="30m")
        self.assertAlmostEqual(ans(c, "serialization"), 81.92e-9)
        self.assertAlmostEqual(ans(c, "propagation"), 150e-9)

    def test_param_bytes(self):
        c = netmath.run("param-bytes", params="70B", dtype="bf16", gpu_memory="80GB")
        self.assertEqual(ans(c, "weights"), 140 * GB)
        self.assertEqual(ans(c, "train_state"), 1.12e12)
        self.assertAlmostEqual(ans(c, "gpus_for_state"), 14.0)

    def test_train_flops(self):
        c = netmath.run("train-flops", params="70B", tokens="1T", gpus=1024, mfu="40%")
        self.assertAlmostEqual(ans(c, "flops"), 4.2e23)
        self.assertAlmostEqual(ans(c, "gpu_hours") / 1e3, 295, delta=5)   # addendum rounds peak to 4e14: ~292k
        self.assertAlmostEqual(ans(c, "wall_clock") / 86400, 12, delta=0.3)

    def test_ridge_and_overlap(self):
        self.assertAlmostEqual(ans(netmath.run("ridge", bandwidth="3.35TB/s"), "ridge"), 295, delta=1)
        self.assertAlmostEqual(ans(netmath.run("ridge", bandwidth="400Gbps"), "ridge"), 19780, delta=1)
        self.assertAlmostEqual(ans(netmath.run("dp-overlap"), "tokens"), 13187, delta=1)

    def test_parallelism(self):
        tp = netmath.run("parallelism-traffic", kind="tp", seq=4096, hidden=8192, layers=80)
        self.assertEqual(tp.steps[0].value, 64 * 2**20)
        self.assertEqual(ans(tp, "bytes"), 20 * 2**30)
        dp = netmath.run("parallelism-traffic", kind="dp", params="8B", ranks=1024)
        self.assertAlmostEqual(ans(dp, "bytes") / GB, 32, delta=0.1)
        fs = netmath.run("parallelism-traffic", kind="fsdp", params="8B", ranks=1024)
        self.assertAlmostEqual(ans(fs, "bytes") / ans(dp, "bytes"), 1.5)
        # Course 1 lab 2, Q11: top-2 over 8 GPUs, h 4,096, 32 layers, 8 x 4,096 tokens: about 60 GB per GPU per step.
        ep = netmath.run("parallelism-traffic", kind="ep", tokens=8 * 4096, top_k=2, hidden=4096, layers=32, ranks=8)
        self.assertAlmostEqual(ans(ep, "bytes") / GB, 60.1, delta=0.1)


class Collectives(unittest.TestCase):
    def test_collective_bytes(self):
        ag = netmath.run("collective-bytes", op="allgather", ranks=8, size="1GB")
        ar = netmath.run("collective-bytes", op="allreduce", ranks=8, size="1GB", rate="400Gbps")
        self.assertAlmostEqual(ans(ag, "bytes_per_rank"), 0.875 * GB)
        self.assertAlmostEqual(ans(ar, "bytes_per_rank"), 1.75 * GB)
        self.assertAlmostEqual(ans(ar, "time"), 35e-3)

    def test_alpha_beta(self):
        c = netmath.run("alpha-beta", size="1MB", rate="50GB/s", alpha="5us")
        self.assertAlmostEqual(ans(c, "n_half"), 250 * KB)
        self.assertAlmostEqual(ans(c, "time"), 25e-6)
        self.assertAlmostEqual(ans(c, "efficiency"), 0.8)
        small = netmath.run("alpha-beta", size="64KB", rate="50GB/s", alpha="5us")
        self.assertAlmostEqual(ans(small, "time"), 6.28e-6)

    def test_ring(self):
        big = netmath.run("ring-allreduce", ranks=8, size="1GB", rate="50GB/s", alpha="5us")
        self.assertAlmostEqual(ans(big, "bandwidth"), 35e-3)
        self.assertAlmostEqual(ans(big, "latency"), 70e-6)
        small = netmath.run("ring-allreduce", ranks=1024, size="1MB", rate="50GB/s", alpha="5us")
        self.assertAlmostEqual(ans(small, "latency"), 2046 * 5e-6)
        self.assertAlmostEqual(ans(small, "bandwidth"), 2 * 1023 / 1024 * MB / 50e9)
        self.assertAlmostEqual(small.steps[-1].value, 100e-6)  # tree latency term

    def test_nccl_bw(self):
        c = netmath.run("nccl-bw", op="allreduce", ranks=8, size="1GB", time="40ms", link_rate="400Gbps")
        self.assertAlmostEqual(ans(c, "algbw"), 25e9)
        self.assertAlmostEqual(ans(c, "busbw"), 43.75e9)
        self.assertAlmostEqual(ans(c, "pct_of_link"), 0.875)

    def test_hierarchical(self):
        c = netmath.run("hierarchical-allreduce", size="1GB", gpus_per_node=8, nodes=128)
        self.assertAlmostEqual(ans(c, "cross_node_bytes") / MB, 248.05, delta=0.01)
        self.assertAlmostEqual(ans(c, "cross_node_time") * 1e3, 4.96, delta=0.01)
        self.assertAlmostEqual(ans(c, "flat_time") * 1e3, 40, delta=0.1)

    def test_switch_allgather_book_identities(self):
        rnd = random.Random(7)
        for _ in range(200):
            M, N = rnd.randint(2, 64), rnd.choice([2, 4, 8, 16, 72])
            B = rnd.uniform(1e3, 1e12)
            c = netmath.run("switch-collective", op="allgather", nodes=M, gpus_per_node=N, size=B)
            self.assertAlmostEqual(ans(c, "node_in") / B, 1)
            self.assertAlmostEqual(ans(c, "node_out") / B, N)
            self.assertAlmostEqual(ans(c, "spine_in") / B, 1)
            self.assertAlmostEqual(ans(c, "spine_out") / B, M - 1)

    def test_switch_allgather_book_times(self):
        B, M, N = 1e9, 32, 8
        c = netmath.run("switch-collective", op="allgather", nodes=M, gpus_per_node=N, size=B)
        self.assertAlmostEqual(ans(c, "t_node_book"), B / 450e9)               # T = BN / W_node = B / 450e9
        self.assertAlmostEqual(ans(c, "t_spine"), B * (M - 1) / (M * 400e9))    # T = B(M-1) / (M * 400e9)
        self.assertAlmostEqual(ans(c, "time"), ans(c, "t_spine"))               # spine is the bottleneck at M = 32

    def test_switch_reducescatter_mirrors_allgather(self):
        for M, N in [(2, 8), (32, 8), (16, 4)]:
            ag = netmath.run("switch-collective", op="allgather", nodes=M, gpus_per_node=N, size="1GB")
            rs = netmath.run("switch-collective", op="reducescatter", nodes=M, gpus_per_node=N, size="1GB")
            self.assertAlmostEqual(ans(rs, "node_in"), ans(ag, "node_out"))
            self.assertAlmostEqual(ans(rs, "node_out"), ans(ag, "node_in"))
            self.assertAlmostEqual(ans(rs, "spine_in"), ans(ag, "spine_out"))
            self.assertAlmostEqual(ans(rs, "spine_out"), ans(ag, "spine_in"))
            self.assertAlmostEqual(ans(rs, "time"), ans(ag, "time"))

    def test_switch_allreduce_is_sum(self):
        M, N, B = 32, 8, 1e9
        ar = netmath.run("switch-collective", op="allreduce", nodes=M, gpus_per_node=N, size=B)
        self.assertAlmostEqual(ans(ar, "node_in"), (N + 1) * B)
        self.assertAlmostEqual(ans(ar, "spine_out"), M * B)

    def test_switch_single_node(self):
        c = netmath.run("switch-collective", op="allgather", nodes=1, gpus_per_node=8, size="1GB")
        self.assertAlmostEqual(ans(c, "node_in"), 1e9)
        self.assertAlmostEqual(ans(c, "node_out"), 7e9)
        self.assertEqual(ans(c, "spine_out"), 0)

    def test_sharp(self):
        c = netmath.run("sharp-allreduce", ranks=8, size="1GB", rate="450GB/s")
        self.assertAlmostEqual(ans(c, "switch_in"), 8e9)
        self.assertAlmostEqual(ans(c, "switch_out"), 8e9)
        self.assertAlmostEqual(ans(c, "per_gpu"), 1e9)
        self.assertAlmostEqual(ans(c, "speedup"), 1.75)


class Topology(unittest.TestCase):
    def test_oversub(self):
        c = netmath.run("oversubscription", down_ports=48, up_ports=16)
        self.assertAlmostEqual(ans(c, "ratio"), 3)
        self.assertAlmostEqual(ans(c, "per_host") * 8 / 1e9, 133.33, delta=0.01)

    def test_bisection(self):
        c = netmath.run("bisection", hosts=2048, rate="400Gbps")
        self.assertAlmostEqual(ans(c, "full") * 8, 409.6e12)

    def test_clos_two_tier(self):
        c = netmath.run("clos", hosts=4096, radix=128, gpus_per_node=8)
        self.assertEqual(ans(c, "tiers"), 2)
        self.assertEqual(ans(c, "leaves"), 64)
        self.assertEqual(ans(c, "spines"), 32)
        self.assertEqual(ans(c, "switches"), 96)
        self.assertEqual(ans(c, "optics"), 8192)
        self.assertEqual(ans(c, "leaves_per_rail"), 8)

    def test_clos_needs_three_tiers_at_k64(self):
        self.assertEqual(ans(netmath.run("clos", hosts=4096, radix=64), "tiers"), 3)

    def test_full_fat_tree(self):
        k = 64
        c = netmath.run("clos", hosts=k ** 3 // 4, radix=k)
        self.assertEqual(ans(c, "super_spines"), k * k // 4)
        self.assertEqual(ans(c, "switches"), 5 * k * k // 4)

    def test_torus(self):
        t2 = netmath.run("torus", k=16, dims=2)
        self.assertEqual(ans(t2, "bisection"), 32)
        self.assertEqual(ans(t2, "diameter"), 16)
        self.assertEqual(ans(netmath.run("torus", k=8, dims=3), "bisection"), 128)


class Transport(unittest.TestCase):
    def test_mm1(self):
        c = netmath.run("mm1", load="90%")
        self.assertAlmostEqual(ans(c, "L"), 9)
        self.assertAlmostEqual(ans(c, "W") * 1e9, 819.2, delta=0.1)

    def test_tail(self):
        self.assertAlmostEqual(ans(netmath.run("tail-prob", flows=1000, p="1%"), "p_any"), 0.99996, places=5)

    def test_incast(self):
        c = netmath.run("incast", senders=8, size="1MB", buffer="1MB")
        self.assertAlmostEqual(ans(c, "peak"), 7 * MB)
        self.assertAlmostEqual(ans(c, "fill") * 1e6, 2.857, delta=0.001)
        self.assertAlmostEqual(ans(c, "drain"), 140e-6)

    def test_ecn(self):
        c = netmath.run("ecn", queue="250KB")
        self.assertAlmostEqual(ans(c, "p"), 0.10)
        self.assertAlmostEqual(ans(c, "kmin_rule"), 100 * KB)
        self.assertEqual(ans(netmath.run("ecn", queue="50KB"), "p"), 0)
        self.assertEqual(ans(netmath.run("ecn", queue="500KB"), "p"), 1)

    def test_pfc(self):
        c = netmath.run("pfc-headroom")
        self.assertAlmostEqual(ans(c, "per_port"), 58.4 * KB)
        self.assertAlmostEqual(ans(c, "total") / MB, 3.74, delta=0.01)

    def test_roce(self):
        self.assertAlmostEqual(ans(netmath.run("roce-efficiency"), "efficiency"), 4096 / 4178)
        self.assertAlmostEqual(ans(netmath.run("roce-efficiency", payload="1024B"), "efficiency"), 1024 / 1106)
        self.assertAlmostEqual(ans(netmath.run("roce-efficiency", loss="0.1%"), "gbn"), 1 / 1.1)
        self.assertAlmostEqual(ans(netmath.run("roce-efficiency", loss="1%"), "gbn"), 0.5)

    def test_bdp_and_latency(self):
        self.assertAlmostEqual(ans(netmath.run("bdp", rate="400Gbps", rtt="10us"), "bdp"), 500 * KB)
        self.assertAlmostEqual(ans(netmath.run("bdp", rate="800Gbps", rtt="10ms"), "bdp"), 1 * GB)
        self.assertAlmostEqual(ans(netmath.run("latency-budget"), "total") * 1e6, 4.782, delta=0.001)


class Optics(unittest.TestCase):
    def test_link_budget(self):
        c = netmath.run("link-budget", tx=-1, rx_sens=-7, km=2, connectors=4)
        self.assertAlmostEqual(ans(c, "loss"), 2.8)
        self.assertAlmostEqual(ans(c, "margin"), 3.2)

    def test_dbm(self):
        self.assertAlmostEqual(ans(netmath.run("dbm", mw=1), "dbm"), 0)
        self.assertAlmostEqual(ans(netmath.run("dbm", dbm=-3), "mw"), 0.501, places=3)

    def test_ber(self):
        self.assertAlmostEqual(ans(netmath.run("ber", ber=1e-5), "errors_per_s"), 4e6)

    def test_checkpoint(self):
        c = netmath.run("checkpoint", parts=20000, rate_per_hour=1e-6, checkpoint_time="5min")
        self.assertAlmostEqual(ans(c, "mtbf") / 3600, 50)
        self.assertAlmostEqual(ans(c, "interval") / 60, 173.2, delta=0.1)


class Cli(unittest.TestCase):
    def cli(self, *args):
        return subprocess.run([sys.executable, os.path.join(SCRIPTS, "nmcalc.py"), *args],
                              capture_output=True, text=True, check=False)

    def test_list_and_every_calculator_has_help(self):
        r = self.cli("list")
        self.assertEqual(r.returncode, 0)
        for name in netmath.REGISTRY:
            self.assertIn(name, r.stdout)
            self.assertEqual(self.cli(name, "--help").returncode, 0, name)

    def test_json_output(self):
        r = self.cli("switch-collective", "--nodes", "32", "--gpus-per-node", "8", "--size", "1GB", "--json")
        self.assertEqual(r.returncode, 0, r.stderr)
        d = json.loads(r.stdout)
        self.assertAlmostEqual(d["answer"]["spine_out"]["value"], 31e9)
        self.assertTrue(all({"label", "formula", "value", "shown"} <= set(s) for s in d["steps"]))

    def test_negative_numbers_and_errors(self):
        r = self.cli("link-budget", "--tx=-1", "--rx-sens=-7", "--km", "2")
        self.assertEqual(r.returncode, 0, r.stderr)
        bad = self.cli("ring-allreduce", "--ranks", "8")
        self.assertEqual(bad.returncode, 2)
        self.assertIn("missing required", bad.stderr)


if __name__ == "__main__":
    unittest.main()
