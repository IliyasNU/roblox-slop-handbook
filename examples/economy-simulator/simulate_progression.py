#!/usr/bin/env python3
"""Greedy-player progression simulator for simulator-style economies (stdlib only).

The model:
  reward per action = base_reward * power * zone_multiplier * rebirth_multiplier
  power             = 1 + sum(level * per_level) over "power" upgrades
  actions per sec   = base_actions_per_sec * (1 + sum(level * per_level) over "speed" upgrades)
  upgrade cost      = base_cost * growth ** level
A greedy player always buys the affordable option with the best income gain per unit of cost. If nothing
is affordable, it waits exactly until the best-value option becomes affordable. Time jumps between purchases,
so simulating hours takes milliseconds.

Usage:
  python3 examples/economy-simulator/simulate_progression.py examples/economy-simulator/sim-config.example.json --hours 2 --csv out.csv

The output flags "walls": gaps between purchases longer than the target for that phase of play.
This is a design aid. Real players are not greedy optimizers; validate with funnel data.
"""

from __future__ import annotations

import argparse
import csv
import json
import math
import sys
from dataclasses import dataclass


@dataclass
class State:
    time: float = 0.0
    money: float = 0.0
    zone_index: int = 0
    rebirths: int = 0


def power(config: dict, levels: dict[str, int]) -> float:
    return 1.0 + sum(levels[u["id"]] * u["per_level"] for u in config["upgrades"] if u["effect"] == "power")


def actions_per_sec(config: dict, levels: dict[str, int]) -> float:
    bonus = sum(levels[u["id"]] * u["per_level"] for u in config["upgrades"] if u["effect"] == "speed")
    return config["base_actions_per_sec"] * (1.0 + bonus)


def income_per_sec(config: dict, state: State, levels: dict[str, int]) -> float:
    zone = config["zones"][state.zone_index]
    rebirth_mult = 1.0 + state.rebirths * config.get("rebirth_multiplier_per_rebirth", 0.0)
    return (config["base_reward"] * power(config, levels) * zone["multiplier"] * rebirth_mult
            * actions_per_sec(config, levels))


def options(config: dict, state: State, levels: dict[str, int]) -> list[tuple[str, float, float]]:
    """Return (label, cost, income_gain) for every purchasable option."""
    current = income_per_sec(config, state, levels)
    found = []
    for upgrade in config["upgrades"]:
        level = levels[upgrade["id"]]
        if level >= upgrade["max_level"]:
            continue
        cost = upgrade["base_cost"] * upgrade["growth"] ** level
        levels[upgrade["id"]] += 1
        gain = income_per_sec(config, state, levels) - current
        levels[upgrade["id"]] -= 1
        found.append((f"upgrade:{upgrade['id']}:{level + 1}", cost, gain))
    if state.zone_index + 1 < len(config["zones"]):
        nxt = config["zones"][state.zone_index + 1]
        state.zone_index += 1
        gain = income_per_sec(config, state, levels) - current
        state.zone_index -= 1
        found.append((f"zone:{nxt['id']}", nxt["unlock_cost"], gain))
    return found


def apply(label: str, state: State, levels: dict[str, int]) -> None:
    kind, ident = label.split(":")[0], label.split(":")[1]
    if kind == "upgrade":
        levels[ident] += 1
    elif kind == "zone":
        state.zone_index += 1


def simulate(config: dict, seconds: float) -> list[dict]:
    state = State()
    levels = {u["id"]: 0 for u in config["upgrades"]}
    rows = []
    while state.time < seconds:
        rate = income_per_sec(config, state, levels)
        candidates = [o for o in options(config, state, levels) if o[2] > 0]
        if not candidates or rate <= 0:
            break
        best = max(candidates, key=lambda o: o[2] / o[1])
        label, cost, gain = best
        wait = max(0.0, (cost - state.money) / rate)
        if state.time + wait > seconds:
            break
        state.time += wait
        state.money += rate * wait - cost
        apply(label, state, levels)
        rows.append({
            "t_seconds": round(state.time, 1),
            "purchase": label,
            "cost": round(cost, 2),
            "income_per_sec_after": round(income_per_sec(config, state, levels), 3),
            "wait_seconds": round(wait, 1),
        })
    return rows


def wall_target(config: dict, t: float) -> float:
    for phase in config["wall_targets"]:
        if t <= phase["until_seconds"]:
            return phase["max_gap_seconds"]
    return math.inf


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("config")
    parser.add_argument("--hours", type=float, default=2.0)
    parser.add_argument("--csv", help="write the purchase timeline to this CSV file")
    args = parser.parse_args()

    with open(args.config, encoding="utf-8") as handle:
        config = json.load(handle)
    rows = simulate(config, args.hours * 3600)
    if args.csv:
        with open(args.csv, "w", newline="", encoding="utf-8") as handle:
            writer = csv.DictWriter(handle, fieldnames=list(rows[0].keys()) if rows else ["t_seconds"])
            writer.writeheader()
            writer.writerows(rows)

    print(f"purchases: {len(rows)} in {args.hours} h")
    for row in rows:
        if row["purchase"].startswith("zone:"):
            print(f"  {row['purchase']} at {row['t_seconds'] / 60:.1f} min")
    walls = [r for r in rows if r["wait_seconds"] > wall_target(config, r["t_seconds"] - r["wait_seconds"])]
    print(f"walls (gap longer than the phase target): {len(walls)}")
    for row in walls[:10]:
        start = (row["t_seconds"] - row["wait_seconds"]) / 60
        print(f"  {row['wait_seconds'] / 60:.1f} min gap before {row['purchase']} (starting at {start:.1f} min)")
    longest = max(rows, key=lambda r: r["wait_seconds"]) if rows else None
    if longest:
        print(f"longest gap: {longest['wait_seconds'] / 60:.1f} min before {longest['purchase']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
