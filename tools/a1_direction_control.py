"""Read the archived A1 0.11 evidence, print Markdown tables to stdout.

Run with Python 3 and NumPy. The seven local *-900.txt files are ignored
by Git. Their hashes come from the archived Phase 1 source manifest.
"""
import csv
import hashlib
import io
import json
from pathlib import Path

import numpy as np


ROOT = Path(__file__).resolve().parents[1] / "results"
AUDIT = ROOT / "A1/audit-011/A1-00-AUDIT-011-RESEARCH_PAST_BREACH-1672531200-232"
TRADES_SHA = "ba0af7eadb2ca13cb6d36c0a2b793a2081520503618546c70e116a75a074dc2e"
START, YEAR2, END = 1672531200, 1704067200, 1735689600
RUNS, SEED = 5000, 110024
TP, SL, EOD = range(3)
LABELS = ["Target", "Stop", "Flatten"]
REASONS = {"DEAL_REASON_TP": TP, "DEAL_REASON_SL": SL, "EOD": EOD}


def checked(path, digest):
    data = path.read_bytes()
    if hashlib.sha256(data).hexdigest() != digest:
        raise ValueError(f"Archive hash mismatch {path}")
    return io.StringIO(data.decode("utf-8-sig"))


def points(value, unit):
    raw = float(value) * unit
    if abs(raw - round(raw)) > 1e-6:
        raise ValueError("Off-grid price")
    return round(raw)


def load():
    rows = list(csv.DictReader(checked(AUDIT / "trades.csv", TRADES_SHA)))
    if len(rows) != 620 or len({r["tid"] for r in rows}) != 620:
        raise ValueError("Expected 620 unique trades")
    hashes = json.loads((ROOT / "A1/phase-1-structure-regime/source-hashes.json").read_text())
    data = {}
    for pair in sorted({r["pair"] for r in rows}):
        unit = 1000 if pair.endswith("JPY") else 100000
        key = f"input/{pair}-900.txt"
        source = checked(ROOT / "entry-edge-study" / key, hashes[key])
        bars = {}
        for row in csv.reader(source, delimiter="\t"):
            at = int(row[0])
            if not START <= at < END or at in bars or at % 900:
                raise ValueError(f"Unexpected bar {pair} {at}")
            bars[at] = tuple(points(x, unit) for x in row[2:6])
        data[pair] = unit, bars
    return rows, data


def replay(row, data, flip=False):
    unit, bars = data[row["pair"]]
    entry, sl, tp, spread = (points(row[k], unit) for k in ("fill", "sl", "tp", "spread"))
    side = int(row["dir"])
    risk, reward = side * (entry - sl), side * (tp - entry)
    if (side not in (-1, 1) or min(risk, reward) <= 0 or spread < 0
            or float(row["lots"]) <= 0 or row["model"] != "M0_FIXED"
            or float(row["commission"]) or float(row["swap"])):
        raise ValueError(f"Unexpected trade terms {row['tid']}")
    if flip:
        side = -side
    stop, target = entry - side * risk, entry + side * reward
    # The entry is already an executable fill. Only short exits need ask.
    offset = spread if side == -1 else 0
    sec = int(row["in_ms"]) // 1000
    first = sec - sec % 900
    # left_min truncates (flatten - floor(fill_seconds)) / 60.
    # The original scheduled flatten is a UTC quarter-hour boundary.
    deadline = ((sec + 59) // 60 + int(row["left_min"])) * 60
    if not (START <= first < deadline < END and deadline % 900 == 0
            and sec - first < 60 and int(row["out_ms"]) // 1000 <= deadline):
        raise ValueError(f"Bad timing {row['tid']}")
    if row["exit"] == "EOD" and int(row["out_ms"]) // 1000 != deadline:
        raise ValueError(f"Flatten mismatch {row['tid']}")

    # The fill bar has no intrabar timestamps for its high and low.
    # Exit at touched levels, with stop priority even on a dual touch.
    for at in range(first, deadline, 900):
        _, high, low, _ = bars[at]
        adverse, favorable = (low, high) if side == 1 else (high, low)
        stopped = side * (adverse + offset - stop) <= 0
        reached = side * (favorable + offset - target) >= 0
        if stopped:
            return SL, -1.0, int(reached)
        if reached:
            return TP, reward / risk, 0
    # No use of the flatten bar's later range. Fixed lots cancel in price R.
    return EOD, side * (bars[deadline][0] + offset - entry) / risk, 0


def table(header, rows):
    print("| " + " | ".join(header) + " |")
    print("|" + "---|" * len(header))
    for row in rows:
        print("| " + " | ".join(map(str, row)) + " |")
    print()


def validate(actual, sim):
    lines = []
    for code, name in enumerate(LABELS + ["All"]):
        line = [name]
        for values in (actual, sim):
            rs = values[values[:, 0] == code, 1] if code < 3 else values[:, 1]
            line.extend([len(rs), f"{rs.sum():+.4f}", f"{rs.mean():+.6f}" if len(rs) else "—"])
        lines.append(line)
    table(["Exit", "Actual n", "Actual net R", "Actual mean R", "M15 n",
           "M15 net R", "M15 mean R"], lines)
    gap = sim[:, 1].mean() - actual[:, 1].mean()
    passed = abs(gap) <= 0.03
    table(["Mean difference (M15 − actual)", "Absolute limit", "Dual touches", "Validation"],
          [[f"{gap:+.6f}R", "0.030000R", int(sim[:, 2].sum()), "Pass" if passed else "Stop"]])
    return passed


def controls(rows, actual, sim, opposite):
    groups = {
        "All": [True] * len(rows),
        "Reversal": [r["setup"] == "REVERSAL" for r in rows],
        "Breakout retest": [r["setup"] == "BREAKOUT_RETEST" for r in rows],
        "H1": ["/PERIOD_H1/" in r["lineage"] for r in rows],
        "H4": ["/PERIOD_H4/" in r["lineage"] for r in rows],
        "2023": [int(r["in_ms"]) < YEAR2 * 1000 for r in rows],
        "2024": [int(r["in_ms"]) >= YEAR2 * 1000 for r in rows],
    }
    # Both possible paths are deterministic. Reuse each portfolio's coins
    # across its subsets, preserving the trade order in the archived CSV.
    rng = np.random.Generator(np.random.PCG64(SEED))
    flips = rng.random((RUNS, len(rows))) < 0.5
    outcomes = np.where(flips, opposite[:, 0], sim[:, 0])
    changes = np.where(flips, opposite[:, 1] - sim[:, 1], 0.0)
    comparisons, shares = [], []
    for name, mask in groups.items():
        n = sum(mask)
        a1 = sim[mask, 1].mean()
        delta = changes[:, mask].mean(axis=1)
        means = a1 + delta
        lo, hi = np.percentile(means, [5, 95], method="linear")
        comparisons.append([name, n, f"{means.mean():+.6f}", f"{lo:+.6f}", f"{hi:+.6f}",
                            f"{a1:+.6f}", f"{np.mean(delta >= 0):.2%}",
                            "Yes" if lo <= a1 <= hi else "No",
                            "Yes" if means.min() <= a1 <= means.max() else "No"])
        counts = [name]
        for code in (TP, SL, EOD):
            for exits in (actual[mask, 0], sim[mask, 0], outcomes[:, mask]):
                counts.append(f"{np.mean(exits == code):.2%}")
        shares.append(counts)
    table(["Group", "n", "Random mean R", "P5", "P95", "A1 M15 mean R",
           "Random ≥ A1", "Inside P5–P95", "Inside min–max"], comparisons)
    table(["Group"] + [f"{reason} {model}" for reason in LABELS
                       for model in ("actual", "M15", "random")], shares)


def main():
    rows, data = load()
    actual = np.array([(REASONS[r["exit"]], float(r["r"])) for r in rows])
    sim = np.array([replay(r, data) for r in rows])
    if not validate(actual, sim):
        return
    opposite = np.array([replay(r, data, True) for r in rows])
    controls(rows, actual, sim, opposite)
    table(["Setting", "Value"], [
        ["Coins", f"{RUNS:,} portfolios, independent 50% flips, PCG64 seed {SEED}"],
        ["Timing", "UTC fill bar included in full, flatten at scheduled M15 open"],
        ["Execution", "Same fill and lots, mirrored distances, stop first, long bid / short bid + recorded spread"],
        ["R", "Actual journal net R, replay price P&L / initial stop distance, zero fees and swaps, no FX revaluation"],
    ])


if __name__ == "__main__":
    main()
