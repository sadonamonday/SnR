"""Offline regressions for the native A1JournalRunner sample."""
import csv
import shutil
import tempfile
import unittest
from pathlib import Path

from a1_report import read, report


class JournalTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        for source in (Path(__file__).resolve().parents[1] / "docs/A1/example").glob("*.csv"):
            shutil.copyfile(source, self.root / source.name)

    def change(self, name, edit):
        rows = read(self.root, name)
        fields = list(rows[0])
        edit(rows)
        with (self.root / (name + ".csv")).open("w", newline="", encoding="utf-8") as f:
            writer = csv.DictWriter(f, fields)
            writer.writeheader()
            writer.writerows(rows)

    def test_aggregate_and_overlap(self):
        text = report(self.root)
        self.assertIn("2* | 21.00 | 0.42 | 1.40", text)
        self.assertIn("Multiple families n=1*", text)
        self.assertIn("equity max drawdown unavailable", text)
        self.assertIn("booked deals 52.00", text)
        self.assertIn("Partial exit cash 24.50", text)
        self.assertIn("Mean +3R seconds n/a", text)

    def test_missing_partial(self):
        self.change("deals", lambda rows: rows.pop(1))
        with self.assertRaisesRegex(ValueError, "open residual"):
            report(self.root)

    def test_duplicate_deal(self):
        self.change("deals", lambda rows: rows.append(rows[0]))
        with self.assertRaisesRegex(ValueError, "duplicate"):
            report(self.root)

    def test_duplicate_signal(self):
        self.change("signals", lambda rows: rows.append(rows[0]))
        with self.assertRaisesRegex(ValueError, "duplicate"):
            report(self.root)

    def test_wrong_commission(self):
        self.change("deals", lambda rows: rows[2].update(commission="-3"))
        with self.assertRaisesRegex(ValueError, "commission"):
            report(self.root)

    def test_exit_milestone(self):
        self.change("trades", lambda rows: rows[0].update(t3=rows[0]["hold_s"]))
        report(self.root)

    def test_milestone_after_exit(self):
        self.change("trades", lambda rows: rows[0].update(t3=str(float(rows[0]["hold_s"]) + .001)))
        with self.assertRaisesRegex(ValueError, "milestone"):
            report(self.root)

    def test_cross_run(self):
        self.change("trades", lambda rows: rows[1].update(run="other"))
        with self.assertRaisesRegex(ValueError, "mixed"):
            report(self.root)

    def test_summary(self):
        (self.root / "signals.csv").unlink()
        (self.root / "management.csv").unlink()
        self.assertIn("3 candidates, 2 admitted, 2 completed", report(self.root))

    def test_research_breach(self):
        from a1_report import audit_breakdown
        meta = dict(first_peak_breach_utc="1704978121", peak_shutdown_utc="", deposit="10000",
                    equity_dd_relative_pct="11", equity_dd="1100", currency="ZAR",
                    balance_change="21", breach_balance="10073")
        event = dict(utc="1704978121", reason="RESEARCH_PEAK_BREACH", equity="9000",
                     threshold="9000", peak="10000")
        trades = read(self.root, "trades")
        signals = read(self.root, "signals")
        lines = audit_breakdown(meta, trades, signals, [event])
        self.assertTrue(any("Before | BREAKOUT_RETEST | 1 | 100.00 | 73.00" in x for x in lines))
        self.assertTrue(any("At or after | REVERSAL | 1 | 0.00 | -52.00" in x for x in lines))
        self.assertTrue(any("from breach to finish +1021.00" in x for x in lines))
        with self.assertRaisesRegex(ValueError, "research peak evidence"):
            audit_breakdown(meta, trades, signals, [event, event])

    def test_feasibility(self):
        from a1_report import feasibility_table
        trades = [dict(sid=str(i), pair="EURUSD", setup="REVERSAL", exit=why, mfe=mfe)
                  for i, (why, mfe) in enumerate([("DEAL_REASON_TP", "2"), ("EOD", "1.2")])]
        rows = [dict(sid=t["sid"], stage="TRADE", zone_frame="PERIOD_H1", symbol=t["pair"],
                     setup=t["setup"], stop_atr=str(i+1), reach_ratio=str(i+2)) for i, t in enumerate(trades)]
        self.assertIn("2 | 1.50 | 2.50 | 50.00 | 50.00 | 100.00 | 50.00 | 50.00", feasibility_table(trades, rows)[-1])
        with self.assertRaisesRegex(ValueError, "linkage"):
            feasibility_table(trades, rows[:1])

    def test_html(self):
        html = self.root / "tester.html"
        rows = [["Deals"]]
        for d in read(self.root, "deals"):
            rows.append(["", d["deal"], d["symbol"], "buy" if d["side"] == "1" else "sell",
                         d["leg"].split("_")[-1].lower(), d["lots"], d["price"], d["order"],
                         d["commission"], d["swap"], d["gross"], "", ""])
        body = "".join("<tr><td>" + "</td><td>".join(r) + "</td></tr>" for r in rows)
        html.write_text(body, encoding="utf-16")
        self.assertIn("and MT5 HTML", report(self.root, html))
        html.write_text(body.replace("EURUSD", "AUDUSD"), encoding="utf-16")
        with self.assertRaisesRegex(ValueError, "identity"):
            report(self.root, html)


if __name__ == "__main__":
    unittest.main()
