#!/usr/bin/env python3
"""Compare deterministic saving rules with continuous income and whole-coin prices.

A wall is an observed wait strictly above the target at its start. A run may
end mid-wait. Only completed purchases enter the CSV. No player data is used.
"""

from __future__ import annotations

import argparse
import csv
import json
import math
from dataclasses import dataclass


@dataclass
class State:
    time: float = 0.0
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


STRATEGIES = ("greedy", "upgrade-first", "zone-first", "cheapest")
FIELDS = ("t_seconds", "purchase", "cost", "income_per_sec_after", "wait_seconds")


def coins(value: int) -> int:
    if type(value) is not int or not 0 < value < 2**53:
        raise ValueError("expected a positive safe integer price")
    return value


def coin_price(base: int, growth: float, owned: int) -> int:
    """Match ProgressionCurves.coinQuote, including multiplication order."""
    raw = float(coins(base))
    if not math.isfinite(growth) or growth < 1 or not 0 <= owned < 10000:
        raise ValueError("invalid growth or level")
    for _ in range(owned):
        raw *= growth
        if raw >= 2**53:
            raise ValueError("unsafe price")
    whole = math.floor(raw)
    return coins(whole + int(raw - whole >= 0.5))


def options(config: dict, state: State, levels: dict[str, int]) -> list[tuple[str, int, float]]:
    """Return (label, cost, income_gain) for every purchasable option."""
    current = income_per_sec(config, state, levels)
    found = []
    for upgrade in config["upgrades"]:
        level = levels[upgrade["id"]]
        if level >= upgrade["max_level"]:
            continue
        cost = coin_price(upgrade["base_cost"], upgrade["growth"], level)
        levels[upgrade["id"]] += 1
        gain = income_per_sec(config, state, levels) - current
        levels[upgrade["id"]] -= 1
        found.append((f"upgrade:{upgrade['id']}:{level + 1}", cost, gain))
    if state.zone_index + 1 < len(config["zones"]):
        nxt = config["zones"][state.zone_index + 1]
        state.zone_index += 1
        gain = income_per_sec(config, state, levels) - current
        state.zone_index -= 1
        found.append((f"zone:{nxt['id']}", coins(nxt["unlock_cost"]), gain))
    return found


def apply(label: str, state: State, levels: dict[str, int]) -> None:
    kind, ident = label.split(":")[0], label.split(":")[1]
    if kind == "upgrade":
        levels[ident] += 1
    elif kind == "zone":
        state.zone_index += 1


def wall_target(config: dict, t: float) -> float:
    for phase in config["wall_targets"]:
        if t <= phase["until_seconds"]:
            return phase["max_gap_seconds"]
    return math.inf


@dataclass(frozen=True)
class Wait:
    start: float
    duration: float
    target: float
    purchase: str
    completed: bool


@dataclass
class Run:
    rows: list[dict]
    waits: list[Wait]

    @property
    def walls(self) -> list[Wait]:
        return [w for w in self.waits if w.duration > w.target]


def analyze(config: dict, seconds: float, strategy: str = "greedy") -> Run:
    if not math.isfinite(seconds) or seconds < 0 or strategy not in STRATEGIES:
        raise ValueError("invalid horizon or strategy")
    state = State()
    levels = {u["id"]: 0 for u in config["upgrades"]}
    result = Run([], [])
    extra = None

    def value(option):
        return option[2] / option[1]

    while state.time < seconds:
        rate = income_per_sec(config, state, levels)
        if not math.isfinite(rate) or rate < 0:
            raise ValueError("income must be finite and nonnegative")
        candidates = [o for o in options(config, state, levels) if o[2] > 0 or rate == 0]
        if not candidates:
            break
        best = max(candidates, key=value)
        zone = next((o for o in candidates if o[0].startswith("zone:")), None)
        if strategy == "cheapest":
            best = min(candidates, key=lambda o: o[1])
        elif strategy == "zone-first" and zone:
            best = zone
        elif strategy == "upgrade-first" and zone:
            if extra is None and best == zone:
                extra = 5
            if extra is not None:
                upgrades = [o for o in candidates if o != zone]
                if extra and upgrades:
                    best = max(upgrades, key=value)
                    extra -= 1
                else:
                    best = zone
                    extra = None

        label, cost, _ = best
        # Exact saving model. Every purchase spends the full balance.
        wait = cost / rate if rate > 0 else math.inf
        end = state.time + wait
        completed = end <= seconds
        duration = wait if completed else seconds - state.time
        result.waits.append(Wait(state.time, duration, wall_target(config, state.time), label, completed))
        if not completed:
            break
        state.time = end
        apply(label, state, levels)
        result.rows.append({
            "t_seconds": round(state.time, 1),
            "purchase": label,
            "cost": cost,
            "income_per_sec_after": round(income_per_sec(config, state, levels), 3),
            "wait_seconds": round(wait, 1),
        })
    return result


def simulate(config: dict, seconds: float, strategy: str = "greedy") -> list[dict]:
    """Compatibility API for callers expecting only completed purchases."""
    return analyze(config, seconds, strategy).rows


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("config")
    horizon = parser.add_mutually_exclusive_group()
    horizon.add_argument("--hours", type=float, default=2.0)
    horizon.add_argument("--seconds", type=float)
    parser.add_argument("--strategy", choices=(*STRATEGIES, "all"), default="greedy")
    parser.add_argument("--csv", help="completed purchases for a single strategy")
    args = parser.parse_args()
    if args.strategy == "all" and args.csv:
        parser.error("choose one strategy for CSV export")
    with open(args.config, encoding="utf-8") as handle:
        config = json.load(handle)
    seconds = args.seconds if args.seconds is not None else args.hours * 3600
    for strategy in STRATEGIES if args.strategy == "all" else [args.strategy]:
        run = analyze(config, seconds, strategy)
        if args.csv:
            with open(args.csv, "w", newline="", encoding="utf-8") as handle:
                writer = csv.DictWriter(handle, fieldnames=FIELDS, lineterminator="\n")
                writer.writeheader()
                writer.writerows(run.rows)
        print(f"{strategy} | purchases: {len(run.rows)} in {seconds:g}s | walls: {len(run.walls)}")
        for row in run.rows:
            if row["purchase"].startswith("zone:"):
                print(f"  {row['purchase']} at {row['t_seconds']}s after {row['wait_seconds']}s")
        for gap in run.walls[:10]:
            status = "completed" if gap.completed else "still waiting"
            print(f"  {gap.duration:.1f}s > {gap.target:g}s from {gap.start:.1f}s for {gap.purchase} ({status})")
        if run.waits:
            longest = max(run.waits, key=lambda w: w.duration)
            print(f"  longest gap: {longest.duration:.1f}s toward {longest.purchase}")


if __name__ == "__main__":
    main()
