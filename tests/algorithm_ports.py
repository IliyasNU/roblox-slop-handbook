#!/usr/bin/env python3
"""Python ports of four pure-Luau algorithms, used as an independent sanity check of their maths.

Run: python3 tests/algorithm_ports.py
This does NOT execute the Luau modules. It re-implements Spring integration, WeightedRandom selection,
NumberFormat.abbreviate and ProgressionCurves.maxAffordable to confirm that the expectations written in
the Luau specs are mathematically right. Keep it in sync with the modules, or delete it once the Luau
tests run in CI.
"""
import math

# --- Spring (semi-implicit Euler, substeps 1/240, dt clamp 0.1) ---
def spring_run(freq, damping, seconds, dt):
    omega = 2*math.pi*freq; k = omega*omega; c = 2*damping*omega
    x, v, target = 0.0, 0.0, 1.0
    peak = -1e9; t = 0.0
    while t < seconds:
        rem = min(dt, 0.1)
        while rem > 0:
            h = min(rem, 1/240)
            a = -k*(x-target) - c*v
            v += a*h; x += v*h; rem -= h
        peak = max(peak, x); t += dt
    return x, v, peak
print("spring crit:", spring_run(4, 1, 2, 1/60))
print("spring crit 3s:", spring_run(4, 1, 3, 1/60))
print("spring under:", spring_run(4, 0.3, 2, 1/60))

# --- WeightedRandom frequency with Park-Miller ---
def seeded(seed):
    state = [seed]
    def rng():
        state[0] = (state[0]*16807) % 2147483647
        return state[0]/2147483647
    return rng
entries = [("common",600),("rare",300),("epic",95),("legendary",5)]
total = sum(w for _,w in entries)
rng = seeded(12345); counts = {}
for _ in range(200000):
    target = rng()*total; cum = 0
    for eid,w in entries:
        cum += w
        if target < cum:
            counts[eid] = counts.get(eid,0)+1; break
print("freq:", {k: round(v/200000,4) for k,v in counts.items()}, "max err:", max(abs(counts[e]/200000 - w/total) for e,w in entries))

# --- NumberFormat.abbreviate port ---
SUF = ["","K","M","B","T","Qa","Qi","Sx","Sp","Oc","No","De","UDe","DDe","TDe","QaDe","QiDe","SxDe","SpDe","OcDe","NoDe","Vg"]
def round_to(v, d):
    f = 10**d
    return math.floor(v*f+0.5)/f if v >= 0 else -math.floor(-v*f+0.5)/f
def fixed(v, d, trim):
    s = "%.*f" % (d, v)
    if trim and d > 0:
        s = s.rstrip("0")
        if s.endswith("."): s = s[:-1]
    return s
def abbreviate(value, d=2, trim=True):
    if value != value: return "NaN"
    if value == math.inf: return "inf"
    sign = "-" if value < 0 else ""; mag = abs(value)
    if mag < 1000:
        r = round_to(mag, d)
        if r < 1000: return sign + fixed(r, d, trim)
        mag = r
    tier = math.floor(math.log10(mag)/3)
    man = round_to(mag/10**(tier*3), d)
    if man >= 1000:
        tier += 1; man = round_to(man/1000, d)
    if tier+1 > len(SUF):
        e = math.floor(math.log10(mag)); c = round_to(mag/10**e, d)
        if c >= 10: e += 1; c = round_to(c/10, d)
        return sign + fixed(c, d, trim) + "e" + str(e)
    return sign + fixed(man, d, trim) + SUF[tier]
cases = {0:"0",950:"950",1000:"1K",1234:"1.23K",-2500:"-2.5K",1.5e15:"1.5Qa",999.999:"1K",999950:"999.95K",999999:"1M",1e66:"1e66"}
bad = {k:(abbreviate(k),v) for k,v in cases.items() if abbreviate(k)!=v}
print("numberformat mismatches:", bad)

# --- ProgressionCurves maxAffordable vs brute ---
def geo(b,g,o,c):
    if c == 0: return 0
    if g == 1: return b*c
    return b*g**o*(g**c-1)/(g-1)
def maxaff(b,g,o,m):
    if m <= 0: return 0
    if g == 1: c = math.floor(m/b)
    else:
        first = b*g**o; c = max(0, math.floor(math.log(m*(g-1)/first+1)/math.log(g)))
    while c > 0 and geo(b,g,o,c) > m: c -= 1
    while geo(b,g,o,c+1) <= m: c += 1
    return c
def brute(b,g,o,m):
    c=0; s=0
    while True:
        n=b*g**(o+c)
        if s+n>m: return c
        s+=n; c+=1
mism=[]
for g in [1,1.07,1.15,1.5]:
    for o in range(0,31,6):
        for m in [0,1,24.99,25,100,1234.5,98765,1e7]:
            if maxaff(25,g,o,m)!=brute(25,g,o,m): mism.append((g,o,m,maxaff(25,g,o,m),brute(25,g,o,m)))
print("maxAffordable mismatches:", mism)
