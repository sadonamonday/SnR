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
