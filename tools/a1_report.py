"""Read one A1 run. Standard library only. Fail closed on incomplete or inconsistent evidence."""
import argparse
import csv
import math
from collections import Counter, defaultdict
from datetime import datetime, timezone
from html.parser import HTMLParser
from pathlib import Path
from statistics import mean


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def read(root, name):
    with (root / (name + ".csv")).open(encoding="utf-8-sig", newline="") as f:
        reader = csv.DictReader(f, strict=True)
        require(reader.fieldnames and len(set(reader.fieldnames)) == len(reader.fieldnames), name + " header")
        rows = list(reader)
        require(all(None not in r and None not in r.values() for r in rows), name + " malformed row")
        return rows


def unique(rows, key):
    result = {r[key]: r for r in rows}
    require(len(result) == len(rows) and "" not in result, "duplicate or empty " + key)
    return result


def number(x):
    v = float(x.replace(" ", "").replace("\xa0", ""))
    require(math.isfinite(v), "non-finite value")
    return v


def same(a, b, msg, tol=.005):
    require(abs(a - b) < tol, f"{msg} ({a} versus {b})")


# Adapted from results/session-analysis/analyse.py. Avoid its import-time A0 replay.
class TesterTable(HTMLParser):
    def __init__(self):
        super().__init__()
        self.rows, self.row, self.cell = [], [], None

    def handle_starttag(self, tag, attrs):
        if tag == "tr":
            self.row = []
        if tag in ("td", "th"):
            self.cell = ""

    def handle_data(self, data):
        if self.cell is not None:
            self.cell += data

    def handle_endtag(self, tag):
        if tag in ("td", "th") and self.cell is not None:
            self.row.append(self.cell.strip())
            self.cell = None
        if tag == "tr" and self.row:
            self.rows.append(self.row)


def check_html(path, deals):
    parser = TesterTable()
    raw = path.read_bytes()
    parser.feed(raw.decode("utf-16" if raw.startswith((b"\xff\xfe", b"\xfe\xff")) else "utf-8-sig"))
    rows = parser.rows[parser.rows.index(["Deals"]) + 1:]
    actual = unique(deals, "deal")
    for row in rows:
        if len(row) != 13 or row[3].lower() not in ("buy", "sell"):
            continue
        d = actual.pop(row[1], None)
        require(d and row[2] == d["symbol"] and row[7] == d["order"] and
                row[4].upper() == d["leg"].removeprefix("DEAL_ENTRY_") and
                (row[3].lower() == "buy") == (d["side"] == "1"), "MT5 deal identity " + row[1])
        for col, key in [(5, "lots"), (6, "price"), (8, "commission"), (9, "swap"), (10, "gross")]:
            same(number(d[key]), number(row[col]), "MT5 " + key, 1e-8 if col < 7 else .005)
    require(not actual, "missing MT5 deals")


def reconcile(meta, trades, deals):
    unique(deals, "deal")
    unique(trades, "sid")
    positions = unique(trades, "tid")
    by_id = defaultdict(list)
    for deal in deals:
        by_id[deal["tid"]].append(deal)
    require(positions.keys() == by_id.keys(), "unmatched position identifiers")
    for tid, t in positions.items():
        qty = paid = opened = 0.
        legs = by_id[tid]
        for d in legs:
            incoming = d["leg"] == "DEAL_ENTRY_IN"
            require(incoming or d["leg"] == "DEAL_ENTRY_OUT", "unsupported deal entry")
            require(d["symbol"] == meta.get("map." + t["pair"], t["pair"]) and
                    int(d["side"]) == int(t["dir"]) * (1 if incoming else -1), "ownership " + tid)
            lots = number(d["lots"])
            require(lots > 0, "invalid lots")
            if incoming:
                require(d["order"] == t["order"], "entry order " + tid)
                opened += lots
                paid += number(d["price"]) * lots
            qty += lots if incoming else -lots
            require(qty > -1e-9, "overclosed " + tid)
        same(qty, 0, "open residual " + tid, 1e-8)
        same(opened, number(t["lots"]), "entry volume " + tid, 1e-8)
        require(opened > 0, "missing entry")
        same(paid / opened, number(t["fill"]), "fill " + tid, 1e-8)
        total = 0
        for key in ("gross", "commission", "swap"):
            value = sum(number(d[key]) for d in legs)
            same(value, number(t[key]), key + " " + tid)
            total += value
        same(total, number(t["net"]), "net " + tid)
        require(number(t["risk"]) > 0 and number(t["pr"]) > 0, "invalid risk")
        same(total / number(t["risk"]), number(t["r"]), "net R " + tid, 1e-7)
        for key in ("t05", "t1", "t15", "t2", "t3"):
            require(not t[key] or 0 <= number(t[key]) <= number(t["hold_s"]), "milestone outside lifecycle")
    net = sum(number(t["net"]) for t in trades)
    for key in ("balance_change", "tester_profit"):
        if key in meta:
            same(net, number(meta[key]), key)


# Same loss-streak and cash profit factor definitions as statistical-assessment/analyse.py.
def streak(losses):
    longest = current = 0
    for loss in losses:
        current = current + 1 if loss else 0
        longest = max(longest, current)
    return longest


def fmt(x):
    return "n/a" if x is None else f"{x:.2f}"


def avg(xs):
    return mean(xs) if xs else None


def sample(n):
    return str(n) + ("*" if n < 30 else "")


def report(root, mt5=None):
    meta = {k: r["value"] for k, r in unique(read(root, "run"), "key").items()}
    require(meta["valid"] == "true" and not read(root, "errors"), "invalid run, inspect errors.csv")
    trades = sorted(read(root, "trades"), key=lambda t: int(t["out_ms"]))
    deals = read(root, "deals")
    counts = {k: int(r["n"]) for k, r in unique(read(root, "counts"), "reason").items()}
    require(len(trades) == int(meta["trades"]), "trade count mismatch")
    require(all(r["run"] == meta["run"] for r in trades + deals), "mixed runs")
    require(meta["reconciliation"] in ("TOTAL_MATCH", "NO_EXECUTION"), "account status")
    detail = (root / "signals.csv").exists()
    if meta.get("input.ResearchJournalLevel", "").endswith(("RESEARCH", "DEBUG")):
        require(detail, "signals missing")
    if detail:
        signals = read(root, "signals")
        events = read(root, "management")
        index = unique(signals, "sid")
        require(len(index) == int(meta["candidates"]), "candidate count mismatch")
        require(all(s["run"] == meta["run"] for s in signals + events), "mixed evidence")
        require(all(t["sid"] in index and index[t["sid"]]["order"] == t["order"] and
                    index[t["sid"]]["outcome"] == "ADMITTED" for t in trades), "trade linkage")
        observed = Counter(s["outcome"] + "." + s["reason"] for s in signals)
        if "peak_shutdown_utc" in meta:
            stop = int(meta["peak_shutdown_utc"] or 0)
            for signal in signals:
                phase = "POST_PEAK" if stop and int(signal["utc"]) >= stop else "PRE_PEAK"
                require(signal["phase"] == phase, "candidate shutdown phase")
                observed["candidates." + phase + "." + signal["setup"]] += 1
        observed.update("event." + e["event"] for e in events)
        require(observed == {k: n for k, n in counts.items() if not k.startswith("path.")}, "event/candidate counters")
    reconcile(meta, trades, deals)
    if mt5:
        check_html(mt5, deals)
    cash = [number(t["net"]) for t in trades]
    rs = [number(t["r"]) for t in trades]
    wins, losses = [v for v in cash if v > 0], [v for v in cash if v < 0]
    n = len(trades)
    balance = peak = number(meta["deposit"])
    dd = 0
    for d in deals:
        balance += sum(number(d[k]) for k in ("gross", "commission", "swap"))
        peak = max(peak, balance)
        dd = max(dd, peak - balance)
    synthetic = meta.get("synthetic") == "true"
    title = "Synthetic fixture" if synthetic else meta["run"]
    out = [f"# A1 | {title}", "", meta.get("limitations", ""), "",
           f"Reconciled {n} lifecycles against {len(deals)} deals" + (" and MT5 HTML." if mt5 else "."),
           "", "Cash in " + meta["currency"] + ". An asterisk marks fewer than 30 observations. Descriptive only.", "",
           "| Trades | Net | Net R | PF | Cash/trade | R/trade | Win % | Avg win | Avg loss | Longest loss streak |",
           "|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|",
           "| " + " | ".join([sample(n), fmt(sum(cash)), fmt(sum(rs)), fmt(sum(wins)/-sum(losses) if losses else None),
              fmt(avg(cash)), fmt(avg(rs)), fmt(100*len(wins)/n if n else None), fmt(avg(wins)), fmt(avg(losses)),
              str(streak(v < 0 for v in cash))]) + " |", "",
           f"Closed-balance max drawdown from booked deals {dd:.2f}. MT5 equity max drawdown {meta.get('equity_dd', 'unavailable')}.",
           "", "## Admission", "",
           f"{meta['candidates']} candidates, {meta['admitted']} admitted, {n} completed.", ""]
    for k, v in sorted(counts.items()):
        if not k.startswith("event.") or k.endswith(("FAILED", "CANCEL", "SAFETY", "PARTIAL_RESULT", "SL_CONFIRMED")):
            out.append(f"- {k} {sample(v)}")
    out += ["", "## Entry path and exits", ""]
    for key, label in [("mfe","MFE R"), ("mae","MAE R"), ("hold_s","holding seconds"), ("t05","+0.5R seconds"),
                       ("t1","+1R seconds"), ("t15","+1.5R seconds"), ("t2","+2R seconds"), ("t3","+3R seconds")]:
        vals = [number(t[key]) for t in trades if t[key]]
        out.append(f"- Mean {label} {fmt(avg(vals))} (n={sample(len(vals))})")
    parts = [t for t in trades if number(t["part_lots"]) > 0]
    out += [f"- Partial exit cash {sum(number(t['part_net']) for t in parts):.2f} (n={sample(len(parts))}), included in net.",
            "", "## Diagnostic groups", "", "Each dimension partitions the same trades. Pattern family counts below overlap.",
            "", "| Dimension | Group | n | Net | Net R | Mean R | Win % |", "|---|---|---:|---:|---:|---:|---:|"]
    groups = defaultdict(list)
    overlap = Counter()
    for t in trades:
        year = datetime.fromtimestamp(int(t["in_ms"])/1000, timezone.utc).year
        masks = int(t["mask"])
        dev, conf = int(t["dev"]), int(t["conf"])
        status = "both" if dev and conf else "developing" if dev else "confirmed" if conf else "none"
        age, b, mins = int(t["age"]), int(t["bounces"]), int(t["left_min"])
        labels = {k:t[k] for k in ("setup","sub","pair","session","reg","src","exit","model","target")}
        if t.get("cut_min"):
            left = int(t["cut_min"])
            labels["entry cutoff"] = "<=60 min" if left <= 60 else "61-180 min" if left <= 180 else ">180 min"
        labels.update(year=str(year), alignment="aligned" if int(t["aligned"]) else "none", state=status,
                      age="0-9" if age < 10 else "10-29" if age < 30 else "30+",
                      bounces=str(b) if b<2 else "2+", partial="yes" if number(t["part_lots"]) else "no",
                      trail="active" if int(t["trail"]) else "inactive",
                      flatten="<=60 min" if mins<=60 else "61-180 min" if mins<=180 else ">180 min")
        for k, v in labels.items():
            groups[k,v].append(t)
        for bit in range(6):
            if masks & (1 << bit):
                overlap["P" + str(bit+1)] += 1
        overlap["Multiple families"] += int(masks.bit_count() > 1)
    for (k,v), rows in sorted(groups.items()):
        x = [number(t["r"]) for t in rows]
        net = sum(number(t["net"]) for t in rows)
        out.append(f"| {k} | {v} | {sample(len(x))} | {net:.2f} | {sum(x):.2f} | {mean(x):.2f} | {100*sum(z>0 for z in x)/len(x):.1f} |")
    out += ["", "Pattern presence across trades (non-additive)", ""]
    out.extend(f"- {k} n={sample(v)}" for k,v in sorted(overlap.items()))
    return "\n".join(out) + "\n"


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("run", type=Path)
    cli.add_argument("--mt5", type=Path, help="optional English MT5 tester HTML report")
    args = cli.parse_args()
    try:
        print(report(args.run, args.mt5), end="")
    except (OSError, ValueError, KeyError, csv.Error) as exc:
        cli.error(str(exc))
