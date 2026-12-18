"""Read one A1 run. Standard library only. Fail closed on incomplete or inconsistent evidence."""
import argparse
import csv
import math
from collections import Counter, defaultdict
from datetime import datetime, timezone
from html.parser import HTMLParser
from pathlib import Path
from statistics import mean, median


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


def audit_breakdown(meta, trades, signals, capital):
    breach = int(meta["first_peak_breach_utc"] or 0)
    observed = [e for e in capital if e["reason"] == "RESEARCH_PEAK_BREACH"]
    require(not meta["peak_shutdown_utc"] and bool(observed) == bool(breach) and
            (meta.get("capital_mode") == "RESEARCH_PAST_BREACH" or len(observed) <= 1) and
            all(number(e["equity"]) <= number(e["threshold"]) for e in observed), "research peak evidence")
    out = ["## Research only", "", "The 10% peak stop was observed without enforcement. "
           "Daily protection remained active. No protected comparison was run.", "",
           f"Tester leverage 1:{meta.get('leverage', 'unknown')}.",
           f"Maximum relative equity drawdown {number(meta['equity_dd_relative_pct']):.2f}%. "
           f"Maximum cash equity drawdown {number(meta['equity_dd']):.2f} {meta['currency']}.", ""]
    groups = [("All", trades)]
    if breach:
        e = observed[0]
        require(int(e["utc"]) == breach and number(e["equity"]) <= number(e["threshold"]), "breach threshold")
        start = number(meta["deposit"])
        equity = number(e["equity"])
        end = start + number(meta["balance_change"])
        stamp = datetime.fromtimestamp(breach, timezone.utc).isoformat()
        out += [f"First breach at {stamp}, peak {e['peak']}, threshold {e['threshold']}, "
                f"equity {equity:.2f}, balance {meta['breach_balance']}. "
                f"Equity change through breach {equity-start:+.2f}, from breach to finish {end-equity:+.2f}.",
                "", "Trade groups use UTC exit time. A trade open at the breach contributes its entire "
                "result to the later group. Equity changes above include floating profit and loss.", ""]
        groups += [("Before", [t for t in trades if int(t["out_ms"]) < breach*1000]),
                   ("At or after", [t for t in trades if int(t["out_ms"]) >= breach*1000])]
    else:
        out += ["No 10% breach occurred.", ""]
    setups = ("REVERSAL", "BREAKOUT_RETEST", "TREND_CONTINUATION")
    out += ["| Period | Setup | Trades | Win % | Net | PF | Net R | Mean R | Paths | Mean MFE R | Mean MAE R |",
            "|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|"]
    for period, rows in groups:
        for setup in ("Portfolio", *setups):
            subset = [t for t in rows if setup == "Portfolio" or t["setup"] == setup]
            cash = [number(t["net"]) for t in subset]
            rs = [number(t["r"]) for t in subset]
            loss = -sum(x for x in cash if x < 0)
            paths = [t for t in subset if t["mfe"] and t["mae"]]
            values = [period, setup, str(len(cash)), fmt(avg([100*(x > 0) for x in cash])),
                      fmt(sum(cash)), fmt(sum(x for x in cash if x > 0)/loss if loss else None),
                      fmt(sum(rs)), fmt(avg(rs)), str(len(paths))]
            values.extend(fmt(avg([number(t[k]) for t in paths])) for k in ("mfe", "mae"))
            out.append("| " + " | ".join(values) + " |")
    if signals is not None:
        counts = Counter((s["reason"], s["setup"]) for s in signals if s["outcome"] == "REJECTED")
        out += ["", "### Rejections by entry setup", "",
                "| Reason | Reversal | Breakout retest | Trend continuation | Total |", "|---|---:|---:|---:|---:|"]
        for reason in sorted({r for r, _ in counts}):
            ns = [counts[reason, k] for k in setups]
            out.append("| " + " | ".join([reason, *map(str, ns), str(sum(ns))]) + " |")
    return out + [""]


def feasibility_table(trades, rows):
    groups = defaultdict(list)
    index = unique([r for r in rows if r["stage"] == "TRADE"], "sid")
    require(set(index) == {t["sid"] for t in trades}, "feasibility trade linkage")
    for t in trades:
        r = index[t["sid"]]
        require(r["setup"] == t["setup"] and r["symbol"] == t["pair"], "feasibility identity")
        groups[r["zone_frame"], t["setup"]].append((t, r))
    out = ["", "## Stop and target feasibility", "",
           "Completed trades. Medians and MFE shares use available measurements.", "",
           "| Frame | Setup | Count | Median stop ATR | Median reach ratio | TP % | EOD % | MFE ≥1R % | ≥1.5R % | ≥2R % |",
           "|---|---|---:|---:|---:|---:|---:|---:|---:|---:|"]
    for (frame, setup), group in sorted(groups.items()):
        values = [frame, setup, str(len(group))]
        for key in ("stop_atr", "reach_ratio"):
            measurements = [number(r[key]) for _, r in group if r[key]]
            values.append(fmt(median(measurements) if measurements else None))
        for reason in ("DEAL_REASON_TP", "EOD"):
            values.append(fmt(avg([100*(t["exit"] == reason) for t, _ in group])))
        paths = [number(t["mfe"]) for t, _ in group if t["mfe"]]
        values.extend(fmt(avg([100*(v+1e-10 >= k) for v in paths])) for k in (1, 1.5, 2))
        out.append("| " + " | ".join(values) + " |")
    return out


def audit_tables(root, meta, trades, counts):
    rows = read(root, "feasibility")
    plans = unique([r for r in rows if r["stage"] == "PLAN"], "sid")
    require(all(t["sid"] in plans for t in trades), "missing plan")
    out = feasibility_table(trades, rows)
    quotes = read(root, "first_quotes")
    by_symbol = Counter("quote." + q["symbol"] + "." + q["outcome"] for q in quotes)
    require(by_symbol == {k: v for k, v in counts.items() if k.startswith("quote.")}, "quote counts")
    out += ["", "## First quotes", "", "| Symbol | Evaluated | Success | Superseded | Other rejection |",
            "|---|---:|---:|---:|---:|"]
    for symbol in meta["instruments"].split():
        outcomes = Counter(q["outcome"] for q in quotes if q["symbol"] == symbol)
        total = sum(outcomes.values())
        ok, superseded = outcomes["SUCCESS"], outcomes["FIRST_QUOTE_SUPERSEDED"]
        out.append(f"| {symbol} | {total} | {ok} | {superseded} | {total-ok-superseded} |")
    out += ["", "## P3 evaluations", "", "| Condition | M15 | H1 |", "|---|---:|---:|"]
    for key in sorted(k[7:] for k in meta if k.startswith("P3.M15.")):
        out.append(f"| {key} | {meta['P3.M15.'+key]} | {meta['P3.H1.'+key]} |")
    return out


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
            stop = int(meta.get("first_peak_breach_utc", meta["peak_shutdown_utc"]) or 0)
            for signal in signals:
                phase = "POST_PEAK" if stop and int(signal["utc"]) >= stop else "PRE_PEAK"
                require(signal["phase"] == phase, "candidate shutdown phase")
                observed["candidates." + phase + "." + signal["setup"]] += 1
        observed.update("event." + e["event"] for e in events)
        require(observed == {k: n for k, n in counts.items() if not k.startswith(("path.", "quote.", "swing.", "L1."))}, "event/candidate counters")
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
    if meta.get("capital_mode") in ("RESEARCH_ONLY", "RESEARCH_PAST_BREACH"):
        out[0] += " | " + meta["capital_mode"]
        out[2:2] = audit_breakdown(meta, trades, signals if detail else None, read(root, "capital"))
    for k, v in sorted(counts.items()):
        if not k.startswith("event.") or k.endswith(("FAILED", "CANCEL", "SAFETY", "PARTIAL_RESULT", "SL_CONFIRMED")):
            out.append(f"- {k} {sample(v)}")
    if meta.get("ea") == "SnR_A1-0.11":
        out += audit_tables(root, meta, trades, counts)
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
