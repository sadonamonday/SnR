"""Print the 2023–24 NY-day controls and M15 event tables to stdout.

Run python -B -X utf8 tools/a1_clustered_study.py with NumPy and the local
Phase 1 input archive. No terminal, execution engine or network is used.
"""
import csv
import json
from collections import Counter, defaultdict
from functools import lru_cache

import numpy as np

from a1_direction_control import (
    AUDIT, END, REASONS, ROOT, RUNS, SEED, START, YEAR2, checked, load,
    points, replay, table,
)


SIGNALS_SHA = "660d9a366a7806152897d97b7781d7bf8058b2b53132c0fd461ab9d8d634fdb8"
HORIZONS = (1, 2, 4, 8, 16, 32)
DAY = 86400
FAMILIES = {"REVERSAL": "Reversal", "BREAKOUT_RETEST": "Breakout retest",
            "TREND_CONTINUATION": "Continuation"}


def inputs(name):
    hashes = json.loads((ROOT / "A1/phase-1-structure-regime/source-hashes.json").read_text())
    key = "input/" + name
    return csv.reader(checked(ROOT / "entry-edge-study" / key, hashes[key]), delimiter="\t")


class Calendar:
    """Use the archived A1 dated offsets, broker calendar and NY 17:00 rollover."""

    def __init__(self):
        self.offsets = []
        self.windows = {}
        for row in inputs("profile.txt"):
            if row[0] == "O":
                self.offsets.append(tuple(map(int, row[1:6])))
            elif row[0] == "W":
                self.windows[row[1], int(row[2])] = tuple(map(int, row[3:6]))

    @lru_cache(maxsize=60000)
    def clock(self, utc):
        if not START <= utc < END:
            raise ValueError("Outside the development interval")
        for start, end, _, uk, ny in self.offsets:
            if start <= utc < end:
                local = utc + ny
                date = local - local % DAY
                cluster = (local - 17 * 3600) // DAY
                session = (8 * 3600 <= (utc + uk) % DAY < 17 * 3600 or
                           8 * 3600 <= local % DAY < 16 * 3600)
                return cluster, date, ny, session
        raise ValueError(f"Missing offset {utc}")

    def window(self, pair, utc):
        cluster, date, ny, session = self.clock(utc)
        opening, closing, cutoff = self.windows[pair, date]
        if not closing:
            return cluster, None, False
        # Trading weekdays have the same NY offset at decision and flatten.
        flatten = min(date + 60300 - ny, closing - 900)
        limit = min(date + 57600 - ny, flatten, cutoff or flatten)
        return cluster, flatten, session and opening <= utc < limit


def summary(values, days):
    """Observation-weighted mean and intercept-only cluster sandwich with CR1."""
    x = np.asarray(values, dtype=float)
    _, ids = np.unique(days, return_inverse=True)
    n = len(x)
    if not n or not np.all(np.isfinite(x)):
        raise ValueError("Empty or invalid sample")
    mean = x.mean()
    residuals = np.bincount(ids, weights=x - mean)
    g = len(residuals)
    if g < 2:
        raise ValueError("Need at least two trading days")
    se = np.sqrt(g / (g - 1) * (residuals @ residuals)) / n
    return g, mean, se, "Yes" if abs(mean) > 2 * se else "No"


def control(trades, data, calendar):
    original = np.array([replay(t, data) for t in trades])
    if abs(original[:, 1].mean() - np.mean([float(t["r"]) for t in trades])) > .03:
        raise ValueError("Replay validation failed")
    mirror = np.array([replay(t, data, True) for t in trades])
    actual = np.array([REASONS[t["exit"]] for t in trades])
    seconds = np.array([int(t["in_ms"]) // 1000 for t in trades])
    days = []
    for t, sec in zip(trades, seconds.tolist()):
        day, flat, eligible = calendar.window(t["pair"], sec)
        if not eligible or flat != ((sec + 59) // 60 + int(t["left_min"])) * 60:
            raise ValueError(f"Calendar disagreement for trade {t['tid']}")
        days.append(day)
    days = np.array(days)
    unique, idx = np.unique(days, return_inverse=True)
    rng = np.random.Generator(np.random.PCG64(SEED))
    daily = rng.random((RUNS, len(unique))) < .5
    flips = daily[:, idx]
    changes = np.where(flips, mirror[:, 1] - original[:, 1], 0.)
    exits = np.where(flips, mirror[:, 0], original[:, 0])
    groups = {"All": np.ones(len(trades), dtype=bool)}
    for key in ("REVERSAL", "BREAKOUT_RETEST"):
        groups[FAMILIES[key]] = np.array([t["setup"] == key for t in trades])
    groups.update({"2023": seconds < YEAR2, "2024": seconds >= YEAR2})
    rows, shares = [], []
    for label, mask in groups.items():
        g, mean, se, flag = summary(original[mask, 1], days[mask])
        diff = changes[:, mask].mean(axis=1)
        means = mean + diff
        lo, hi = np.percentile(means, [5, 95], method="linear")
        # Cluster the per-trade mean over draws, not the 5,000 simulations.
        _, random_mean, rse, rflag = summary(
            original[mask, 1] + changes[:, mask].mean(axis=0), days[mask])
        np.testing.assert_allclose(random_mean, means.mean(), atol=1e-12)
        rows.append([label, int(mask.sum()), g, f"{random_mean:+.6f}", f"{lo:+.6f}",
                     f"{hi:+.6f}", f"{mean:+.6f}", f"{np.mean(diff >= 0):.2%}",
                     "Yes" if lo <= mean <= hi else "No",
                     "Yes" if means.min() <= mean <= means.max() else "No",
                     f"{se:.6f}", flag, f"{rse:.6f}", rflag])
        shares.append([label] + [f"{np.mean(x == code):.2%}" for code in range(3)
                                 for x in (actual[mask], original[mask, 0], exits[:, mask])])
    table(["NY day flips", "Trades", "Days", "Random mean R", "P5", "P95", "A1 replay mean R",
           "Random ≥ A1", "Inside P5–P95", "Inside min–max", "A1 SE", "A1 >2 SE",
           "Random SE", "Random >2 SE"], rows)
    table(["Exit shares"] + [f"{reason} {name}" for reason in ("Target", "Stop", "Flatten")
                             for name in ("actual", "M15", "random")], shares)


def collect(out, groups, bars, utc, day, flat, sign, close, atr):
    for h in HORIZONS:
        target = utc + 900 * h
        if target > flat:
            break
        # Keys are UTC opening times. Never roll a missing close into a later day.
        bar = bars.get(target - 900)
        if bar is None:
            continue
        move = sign * (bar[3] - close) / atr
        for group in groups:
            out[group][h].append((day, move))


def event_table(title, out):
    rows = []
    for group, samples in out.items():
        for h in HORIZONS:
            days, values = zip(*samples[h])
            g, mean, se, flag = summary(values, days)
            rows.append([group, h, len(values), g, f"{mean:+.5f}",
                         f"{np.median(values):+.5f}", f"{se:.5f}", flag])
    table([title, "M15 bars", "N", "NY days", "Mean ATR", "Median ATR", "Day SE", ">2 SE"], rows)


def signals(trades, data, calendar):
    ids = {t["sid"] for t in trades}
    unique = {}
    for row in csv.DictReader(checked(AUDIT / "signals.csv", SIGNALS_SHA)):
        if unique.setdefault(row["sid"], row) != row:
            raise ValueError("Conflicting signal records")
    if len(ids) != 620 or ids != {k for k, r in unique.items() if r["outcome"] == "ADMITTED"}:
        raise ValueError("Trade linkage mismatch")
    names = ["All", *FAMILIES.values(), "H1", "H4", "Regime passed", "Regime failed", "Traded"]
    out = {name: defaultdict(list) for name in names}
    counts = Counter()
    for sid, row in unique.items():
        pair, at = row["pair"], int(row["utc"])
        day, flat, _ = calendar.window(pair, at)
        if (None if not row["left_min"] else at + 60 * int(row["left_min"])) != flat:
            raise ValueError(f"Flatten mismatch {sid}")
        if flat is None or flat <= at:
            counts["unscheduled" if flat is None else "expired"] += 1
            continue
        unit, bars = data[pair]
        close = points(row["c"], unit)
        if bars[at - 900][3] != close:
            raise ValueError(f"Signal close mismatch {sid}")
        groups = ["All", FAMILIES[row["setup"]], row["tf"].removeprefix("PERIOD_"),
                  "Regime failed" if row["reason"] == "REGIME" else "Regime passed"]
        if sid in ids:
            groups.append("Traded")
        collect(out, groups, bars, at, day, flat, int(row["dir"]), close, float(row["atr15"]) * unit)
    for h in HORIZONS:
        for partition in (FAMILIES.values(), ("H1", "H4"), ("Regime passed", "Regime failed")):
            if sum(len(out[g][h]) for g in partition) != len(out["All"][h]):
                raise ValueError("Non-exhaustive groups")
    table(["Unique signals", "No scheduled flatten", "At or past flatten", "With ≥1 bar"],
          [[len(unique), counts["unscheduled"], counts["expired"], len(out["All"][1])]])
    event_table("Signal group", out)


def baseline(data, calendar):
    prev = {pair: float(price) for pair, _, price in inputs("pairs.txt")}
    groups = ["Total", *sorted(data)]
    out = {key: {g: defaultdict(list) for g in groups} for key in ("Both", "Long", "Short")}
    for pair, (unit, bars) in data.items():
        previous, atr = round(prev[pair] * unit), 0.
        for n, (start, (o, high, low, close)) in enumerate(sorted(bars.items()), 1):
            true_range = max(high, previous) - min(low, previous)
            atr += (true_range - atr) / min(n, 14)
            previous = close
            width = high - low
            if n < 14 or width <= 0 or atr <= 0 or 2 * abs(close - o) < width:
                continue
            side = 1 if close > o else -1
            wick = high - close if side == 1 else close - low
            if 100 * wick > 35 * width:
                continue
            at = start + 900
            day, flat, session = calendar.window(pair, at)
            if not session:
                continue
            for key in ("Both", "Long" if side == 1 else "Short"):
                collect(out[key], ["Total", pair], bars, at, day, flat, side, close, atr)
    for h in HORIZONS:
        for g in groups:
            if len(out["Both"][g][h]) != sum(len(out[k][g][h]) for k in ("Long", "Short")):
                raise ValueError("Baseline side mismatch")
    for key in out:
        event_table(f"No level · {key}", out[key])


def main():
    trades, data = load()
    calendar = Calendar()
    table(["2023–24 study", "Definition"], [
        ["Control", f"{RUNS:,} draws, PCG64 seed {SEED}, one fair flip per NY trading day across all pairs and subsets"],
        ["Replay", "Same fill, lots and spread, mirrored distances, full fill bar, stop first, scheduled flatten open, price R"],
        ["Events", "Signed bid close change / signal ATR14, M15 horizons through scheduled flatten inclusive"],
        ["Signals", "One per sid including rejections, failed only for REGIME, no session filter"],
        ["Baseline", "A1 session at close, London 08–17 or NY 08–16 local, dated broker windows and cutoff"],
        ["Candle", "Body ≥50%, bullish close in top 35% or bearish in bottom 35%, Wilder ATR14 on all archived bars"],
        ["Day SE", "NY 17:00 rollover, pooled observations, sqrt(G/(G−1) × sum of squared day residual totals) / N"],
        ["Flags", "Yes when absolute unrounded mean > 2 × day SE. Random SE uses each trade's mean over draws."],
    ])
    control(trades, data, calendar)
    signals(trades, data, calendar)
    baseline(data, calendar)


if __name__ == "__main__":
    main()
