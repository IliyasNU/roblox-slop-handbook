"""Run with python3 examples/economy-simulator/test_progression.py."""
import csv
import json
from pathlib import Path
import unittest

from simulate_progression import analyze, coin_price, simulate

HERE = Path(__file__).parent


class ProgressionTests(unittest.TestCase):
    def setUp(self):
        self.config = json.loads((HERE / "sim-config.example.json").read_text(encoding="utf-8"))

    def test_ledger_prices(self):
        self.assertEqual([coin_price(25, 1.15, i) for i in range(3)], [25, 29, 33])
        self.assertEqual([coin_price(5, 1.5, i) for i in range(3)], [5, 8, 11])
        self.assertEqual(coin_price(1, 1.5, 2), 2)
        for base in (0, 1.5, 2**53):
            with self.assertRaises(ValueError):
                coin_price(base, 1.1, 1)

    def test_unfinished_zone_wait(self):
        run = analyze(self.config, 216)
        self.assertEqual(len(run.rows), 9)
        gap, = run.walls
        self.assertFalse(gap.completed)
        self.assertEqual(gap.purchase, "zone:thunder_coast")
        self.assertAlmostEqual(gap.start + gap.duration, 216)
        self.assertEqual(round(gap.duration, 1), 147.8)

    def test_before_first_purchase_and_no_extra_wall_after_last(self):
        self.config.update(base_actions_per_sec=1, zones=self.config["zones"][:1],
                           upgrades=self.config["upgrades"][:1])
        self.config["upgrades"][0].update(max_level=1)
        self.config["wall_targets"][0].update(max_gap_seconds=10)
        self.assertEqual(analyze(self.config, 10).walls, [])
        self.assertEqual(len(analyze(self.config, 10.01).walls), 1)
        self.assertEqual(len(simulate(self.config, 25)), 1)
        gap, = analyze(self.config, 500).walls
        self.assertTrue(gap.completed)
        self.assertEqual(gap.duration, 25)

    def test_stalled_income_is_distinct_from_exhausted_content(self):
        self.config["base_reward"] = 0
        run = analyze(self.config, 180)
        self.assertEqual(run.rows, [])
        self.assertEqual([w.duration for w in run.walls], [180])
        self.config.update(upgrades=[], zones=self.config["zones"][:1])
        self.assertEqual(analyze(self.config, 180).waits, [])

    def test_phase_is_chosen_at_unrounded_start(self):
        self.config.update(base_actions_per_sec=1, wall_targets=[
            dict(until_seconds=25, max_gap_seconds=10),
            dict(until_seconds=1000, max_gap_seconds=100),
        ])
        run = analyze(self.config, 36)
        self.assertEqual([w.start for w in run.walls], [0, 25])

    def test_strategy_changes_target_without_changing_prices(self):
        def coast(strategy):
            return next(row["t_seconds"] for row in simulate(self.config, 300, strategy)
                        if row["purchase"] == "zone:thunder_coast")
        self.assertEqual(coast("greedy"), 234.8)
        self.assertEqual(coast("upgrade-first"), 211.9)
        self.assertEqual(analyze(self.config, 300, "upgrade-first").walls, [])
        self.assertEqual(analyze(self.config, 300, "zone-first").rows, [])
        self.assertGreater(len(simulate(self.config, 300, "cheapest")), 9)

    def test_two_hour_trace_is_current(self):
        with (HERE / "example-progression.csv").open(encoding="utf-8") as handle:
            expected = list(csv.DictReader(handle))
        actual = simulate(self.config, 7200)
        self.assertEqual([{k: str(v) for k, v in row.items()} for row in actual], expected)


if __name__ == "__main__":
    unittest.main()
