#!/usr/bin/env python3
"""Python ports of four pure-Luau algorithms, used as an independent sanity check of their maths.

Run: python3 tests/algorithm_ports.py
This does NOT execute the Luau modules. It re-implements analytical Spring integration, WeightedRandom
selection, NumberFormat.abbreviate and ProgressionCurves.maxAffordable to confirm that the expectations
written in the Luau specs are mathematically right. Fails with exit code 1 if any assertion fails.
"""
import math

# --- Spring (closed-form analytical damped harmonic oscillator, dt clamp 0.1) ---
def spring_step(x, v, target, omega, damping, dt):
    if math.isnan(dt) or dt <= 0:
        return x, v
    t = min(dt, 0.1)
    x0 = x - target
    v0 = v
    if abs(damping - 1.0) <= 1e-5:
        decay = math.exp(-omega * t)
        c2 = v0 + omega * x0
        nx = decay * (x0 + c2 * t)
        nv = decay * (v0 - c2 * omega * t)
    elif damping < 1.0:
        wd = omega * math.sqrt(1.0 - damping * damping)
        decay = math.exp(-damping * omega * t)
        ct = math.cos(wd * t)
        st = math.sin(wd * t)
        b = (v0 + damping * omega * x0) / wd
        nx = decay * (x0 * ct + b * st)
        nv = decay * (v0 * ct - ((omega * omega * x0 + damping * omega * v0) / wd) * st)
    else:
        alpha = omega * math.sqrt(damping * damping - 1.0)
        r1 = -damping * omega + alpha
        r2 = -damping * omega - alpha
        c1 = (v0 - r2 * x0) / (2.0 * alpha)
        c2 = x0 - c1
        e1 = math.exp(r1 * t)
        e2 = math.exp(r2 * t)
        nx = c1 * e1 + c2 * e2
        nv = c1 * r1 * e1 + c2 * r2 * e2
    return target + nx, nv


def spring_run(freq, damping, seconds, dt):
    omega = 2 * math.pi * freq
    x, v, target = 0.0, 0.0, 1.0
    peak = -1e9
    t = 0.0
    while t < seconds:
        x, v = spring_step(x, v, target, omega, damping, dt)
        peak = max(peak, x)
        t += dt
    return x, v, peak


crit_x, crit_v, crit_peak = spring_run(4, 1.0, 3.0, 1 / 60)
under_x, under_v, under_peak = spring_run(4, 0.3, 2.0, 1 / 60)
stiff_x, stiff_v = spring_step(0.0, 0.0, 1.0, 2 * math.pi * 240, 10.0, 0.1)
assert abs(crit_x - 1.0) < 1e-3 and abs(crit_v) < 1e-3, f"critically damped failed: {(crit_x, crit_v)}"
assert crit_peak <= 1.0 + 1e-12, f"critically damped overshot: {crit_peak}"
assert under_peak > 1.1, f"underdamped did not overshoot: {under_peak}"
assert math.isfinite(stiff_x) and 0.99 < stiff_x <= 1.0 + 1e-9, f"stiff overdamped failed: {(stiff_x, stiff_v)}"
print(f"spring ok: crit_peak={crit_peak:.6f}, under_peak={under_peak:.4f}, stiff={stiff_x:.6f}")

# --- WeightedRandom frequency with Park-Miller ---
def seeded(seed):
    state = [seed]

    def rng():
        state[0] = (state[0] * 16807) % 2147483647
        return state[0] / 2147483647

    return rng


entries = [("common", 600), ("rare", 300), ("epic", 95), ("legendary", 5)]
total = sum(w for _, w in entries)
rng = seeded(12345)
counts = {}
for _ in range(200000):
    target = rng() * total
    cum = 0
    for eid, w in entries:
        cum += w
        if target < cum:
            counts[eid] = counts.get(eid, 0) + 1
            break
max_err = max(abs(counts[e] / 200000 - w / total) for e, w in entries)
assert max_err < 0.006, f"WeightedRandom frequency error too high: {max_err}"
print("freq ok:", {k: round(v / 200000, 4) for k, v in counts.items()}, f"max err={max_err:.5f}")

# --- NumberFormat.abbreviate port ---
SUF = [
    "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "De",
    "UDe", "DDe", "TDe", "QaDe", "QiDe", "SxDe", "SpDe", "OcDe", "NoDe", "Vg",
]


def round_to(v, d):
    f = 10 ** d
    return math.floor(v * f + 0.5) / f if v >= 0 else -math.floor(-v * f + 0.5) / f


def fixed(v, d, trim):
    s = "%.*f" % (d, v)
    if trim and d > 0:
        s = s.rstrip("0")
        if s.endswith("."):
            s = s[:-1]
    return s


def abbreviate(value, d=2, trim=True):
    if value != value:
        return "NaN"
    if value == math.inf:
        return "inf"
    if value == -math.inf:
        return "-inf"
    sign = "-" if value < 0 else ""
    mag = abs(value)
    if mag < 1000:
        r = round_to(mag, d)
        if r == 0:
            return fixed(0, d, trim)
        if r < 1000:
            return sign + fixed(r, d, trim)
        mag = r
    tier = math.floor(math.log10(mag) / 3)
    man = round_to(mag / 10 ** (tier * 3), d)
    if man >= 1000:
        tier += 1
        man = round_to(man / 1000, d)
    if tier + 1 > len(SUF):
        e = math.floor(math.log10(mag))
        c = round_to(mag / 10 ** e, d)
        if c >= 10:
            e += 1
            c = round_to(c / 10, d)
        return sign + fixed(c, d, trim) + "e" + str(e)
    return sign + fixed(man, d, trim) + SUF[tier]


cases = {
    0: "0",
    -0.001: "0",
    950: "950",
    1000: "1K",
    1234: "1.23K",
    -2500: "-2.5K",
    1.5e15: "1.5Qa",
    999.999: "1K",
    999950: "999.95K",
    999999: "1M",
    1e66: "1e66",
}
bad = {k: (abbreviate(k), v) for k, v in cases.items() if abbreviate(k) != v}
assert not bad, f"NumberFormat mismatches: {bad}"
print(f"numberformat ok: {len(cases)} cases")

# --- ProgressionCurves maxAffordable (bracket + binary search) vs brute ---
def geo(b, g, o, c):
    if c == 0:
        return 0
    if g == 1:
        return b * c
    return b * (g ** o) * (g ** c - 1) / (g - 1)


def maxaff(b, g, o, m):
    if m <= 0:
        return 0
    limit = (2 ** 53) - 1 - o
    low, high = 0, min(1, limit)
    while high < limit and geo(b, g, o, high) <= m:
        low = high
        high = min(limit, high * 2)
    while low < high:
        mid = low + math.ceil((high - low) / 2)
        if geo(b, g, o, mid) <= m:
            low = mid
        else:
            high = mid - 1
    return low


def brute(b, g, o, m):
    c = 0
    s = 0
    while True:
        n = b * (g ** (o + c))
        if s + n > m:
            return c
        s += n
        c += 1


mism = []
for g in [1, 1.07, 1.15, 1.5]:
    for o in range(0, 31, 6):
        for m in [0, 1, 24.99, 25, 100, 1234.5, 98765, 1e7]:
            got, want = maxaff(25, g, o, m), brute(25, g, o, m)
            if got != want:
                mism.append((g, o, m, got, want))
assert not mism, f"maxAffordable mismatches: {mism}"
assert maxaff(1, 1, 0, 1e20) == (2 ** 53) - 1
print("maxAffordable ok: all grid and safe-integer cap checks passed")
