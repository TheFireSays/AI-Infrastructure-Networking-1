"""Tests for collectives.py. Run from the lab folder:

    python3 -m unittest discover -s tests
"""

import io
import os
import sys
import unittest

LAB = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, LAB)

import collectives as c  # noqa: E402

NET = c.Net(alpha=5e-6, bw=50e9)


class TestCollectives(unittest.TestCase):
    def test_ring_simulation_gives_every_rank_the_sum(self):
        for n in (2, 3, 4, 8):
            out = c.simulate_ring(n, verbose=False, out=io.StringIO())
            first = out[0]
            for rank in out:
                self.assertEqual(rank, first)
            # rank r starts with 10r + k + 1 in chunk k, so chunk k sums to
            # 10 * n(n-1)/2 + n(k+1)
            self.assertEqual(first, [5 * n * (n - 1) + n * (k + 1) for k in range(n)])

    def test_ring_sends_twice_the_data_almost(self):
        s = 1e9
        t = c.ring_allreduce(16, s, c.Net(alpha=0, bw=1e9))
        self.assertAlmostEqual(t, 2 * 15 / 16)

    def test_reduce_scatter_plus_allgather_is_ring_allreduce(self):
        for n in (2, 4, 16, 64):
            s = 64e6
            self.assertAlmostEqual(
                c.ring_reduce_scatter(n, s, NET) + c.ring_allgather(n, s, NET),
                c.ring_allreduce(n, s, NET))

    def test_small_messages_prefer_recursive_doubling(self):
        self.assertEqual(c.best(16, 8e3, NET), "recursive-doubling")
        self.assertIn(c.best(16, 64e6, NET), ("ring", "rabenseifner"))

    def test_crossover_matches_the_cost_models(self):
        x = c.ring_vs_rd_crossover(16, NET)
        self.assertAlmostEqual(c.ring_allreduce(16, x, NET) / c.recursive_doubling(16, x, NET), 1.0)
        self.assertIsNone(c.ring_vs_rd_crossover(2, NET))

    def test_fit_recovers_alpha_and_bandwidth(self):
        n, alpha, bw = 4, 130e-6, 0.118e9
        pts = [(s, 2 * (n - 1) * alpha + 2 * (n - 1) / n * s / bw)
               for s in (2 ** k for k in range(3, 23))]
        r = c.fit(pts, n, "ring")
        self.assertAlmostEqual(r["alpha"], alpha, delta=1e-9)
        self.assertAlmostEqual(r["bw"] / bw, 1.0, places=6)
        self.assertAlmostEqual(r["r2"], 1.0, places=9)

    def test_sample_files_fit_near_their_answers(self):
        for name, algo in (("allreduce-ring-4.txt", "ring"), ("allreduce-rd-4.txt", "recursive-doubling")):
            pts = c.read_points(os.path.join(LAB, "data", name))
            r = c.fit(pts, 4, algo)
            self.assertAlmostEqual(r["bw"] / 0.118e9, 1.0, delta=0.05)
            self.assertLess(abs(r["alpha"] - 130e-6), 10e-6)

    def test_hierarchy_crosses_the_slow_network_less(self):
        inter = c.Net(alpha=15e-6, bw=50e9)
        intra = c.Net(alpha=5e-6, bw=450e9)
        h = c.hierarchy(4, 8, 1e6, inter, intra)
        self.assertLess(h["hier"], h["multi"])
        self.assertLess(h["multi"], h["single"])
        self.assertAlmostEqual(h["hier"], h["rs"] + h["ar"] + h["ag"])

    def test_parse_size(self):
        self.assertEqual(c.parse_size("64MB"), 64e6)
        self.assertEqual(c.parse_size("64MiB"), 64 * 2 ** 20)
        self.assertEqual(c.parse_size("8"), 8)

    def test_cli_runs(self):
        for argv in (["ring", "--n", "4"], ["cost", "--n", "16", "--size", "64MB"],
                     ["crossover", "--n", "16"], ["hier", "--nodes", "4", "--gpus", "8", "--sharp"],
                     ["alltoall", "--n", "16", "--size", "64MB"],
                     ["fit", os.path.join(LAB, "data", "allreduce-ring-4.txt"), "--n", "4"]):
            buf = io.StringIO()
            old, sys.stdout = sys.stdout, buf
            try:
                self.assertEqual(c.main(argv), 0, argv)
            finally:
                sys.stdout = old
            self.assertTrue(buf.getvalue())


if __name__ == "__main__":
    unittest.main()
