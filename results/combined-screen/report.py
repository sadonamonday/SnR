from pathlib import Path
from html import escape
import json,hashlib
p=Path(__file__).resolve().parent;ds=json.loads((p/'results.json').read_text())
html=['<!doctype html><html><head><meta charset="utf-8"><title>A0 combined retrospective screen</title><style>body{font:15px system-ui;max-width:1450px;margin:30px auto;padding:0 20px;color:#1f2933}p{line-height:1.5}table{border-collapse:collapse;width:100%;margin:16px 0 28px}td,th{padding:7px;border-bottom:1px solid #ddd;text-align:right}td:first-child,th:first-child{text-align:left}th{background:#eef2f5}</style></head><body><h1>Combined retrospective fixed-trade estimates</h1><p>6 December 2026. Six owner-specified combinations only; reused saved chronological replay outcomes. No new tick queries, backtests, EA changes or 2025–2026 price access.</p>']
def para(s):html.append('<p>'+escape(s)+'</p>')
def table(title,heads,rows):
 html.append('<h2>'+escape(title)+'</h2><table><tr>'+''.join('<th>'+escape(str(h))+'</th>' for h in heads)+'</tr>')
 for row in rows:html.append('<tr>'+''.join('<td>'+escape(str(v))+'</td>' for v in row)+'</tr>')
 html.append('</table>')
def fmt(v,d=2):return '—' if v is None else f'{v:,.{d}f}'
para('Controls: A0 uses recorded cash outcomes; 2R replay uses the saved chronological executable bid/ask replay. Combinations retain original entries, stops, volumes, initial monetary risk and mandatory EOD deadlines; only target outcome and entry inclusion vary. All six candidates are retrospective estimates, not portfolio backtests. The recorded control is shown for comparison, not re-estimated.')
table('Definitions',['ID','Rule'],[[d['name'],d['label']] for d in ds])
table('Overall performance',['ID','Trades','Net ZAR','PF','Win %','Expectancy R','Max balance DD ZAR','Max balance DD %','Recovery','Max consecutive losses'],[[d['name'],d['n'],fmt(d['net']),fmt(d['pf'],3),fmt(d['win_pct']),fmt(d['expectancy_R'],4),fmt(d['dd_ZAR']),fmt(d['dd_pct']),fmt(d['recovery'],3),d['max_consecutive_losses']] for d in ds])
para('Drawdown follows realised closing balances from R100,000 and excludes floating P&L. Recovery = total net profit / maximum monetary closed-balance drawdown. Absolute and percentage drawdown maxima need not occur at the same peak. Consecutive losses use closure order, with a flat trade breaking the streak. Win rate counts strictly positive net profit. Expectancy uses net ZAR divided by each trade’s original planned monetary risk; position sizes retain the original baseline’s compounding, not a new candidate-specific sizing path.')
annual=[]
for d in ds:
 for y,v in d['annual'].items():annual.append([d['name'],y,v['n'],fmt(v['net']),fmt(v['pf'],3),fmt(v['win_pct']),fmt(v['expectancy_R'],4),fmt(v['dd_ZAR']),fmt(v['dd_pct']),v['max_consecutive_losses']])
table('Annual performance by exit year UTC',['ID','Year','Trades','Net ZAR','PF','Win %','Expectancy R','Within-year balance DD ZAR','Within-year balance DD %','Max losses'],annual)
table('Monthly net ZAR (trade count in parentheses)',['Month']+[d['name'] for d in ds],[[month]+[f"{d['monthly'][month]['net']:,.2f} ({d['monthly'][month]['n']})" for d in ds] for month in ds[0]['monthly']])
monthly=[]
for d in ds:
 best=max(d['monthly'],key=lambda k:d['monthly'][k]['net']);worst=min(d['monthly'],key=lambda k:d['monthly'][k]['net'])
 monthly.append([d['name'],d['positive_months'],d['negative_months'],d['inactive_months'],best,fmt(d['monthly'][best]['net']),worst,fmt(d['monthly'][worst]['net'])])
table('Monthly consistency',['ID','Positive months','Negative months','Inactive months','Best month','Best net ZAR','Worst month','Worst net ZAR'],monthly)
table('Currency-pair net ZAR (trade count in parentheses)',['Pair']+[d['name'] for d in ds],[[pair]+[f"{d['pairs'][pair]['net']:,.2f} ({d['pairs'][pair]['n']})" for d in ds] for pair in ds[0]['pairs']])
table('Profit concentration',['ID','Top pair','Top-pair net ZAR','Share of TOTAL net %','Share of POSITIVE pair net %','Net excluding top pair ZAR'],[[d['name'],d['concentration']['top_pair'],fmt(d['concentration']['top_pair_net']),fmt(d['concentration']['share_of_total_net_pct']),fmt(d['concentration']['share_of_positive_pair_net_pct']),fmt(d['concentration']['net_excluding_top_pair'])] for d in ds])
para('Concentration denominators: share of total net includes offsets from losing pairs; share of positive pair net divides by the sum of profitable pairs’ net profits. Net excluding the top pair is a descriptive subtraction, not a proposed pair-exclusion backtest. C2 retains R5,010.94 without USDJPY; C6 retains only R1,378.93 and derives 75.45% of its total net from USDJPY.')
para('Neighbour comparisons: C2 versus C1 increases total net by R833.14; 2023 improves by R1,372.10 but 2024 worsens by R538.96. C4 versus C3 adds only R39.60 overall; 2023 improves by R1,124.22 but 2024 worsens by R1,084.62. C3 has 12 positive active months versus C4’s 10. C5’s broader London filter supports the 3R hypothesis (135 trades, both years positive), but overlaps heavily with C2 and is not independent corroboration. Existing unfiltered 3R replay was also positive in both years; this is context from the prior requested screen, not a new parameter search.')
para('Recommendations, limited to two portfolio candidates: FIRST C2 (3R, 13:00 NY cutoff): 142 trades, best total profit/recovery, both years positive, lower top-pair concentration than the controls. Its 2023 PF is only 1.05, so consistency is weak rather than conclusive. SECOND C3 (2.5R, London-only), lower confidence: more even annual performance (PF 1.34/1.53), lower balance drawdown and no meaningful total-profit sacrifice versus C4. It has only 35 trades in 2023 and 15 in 2024. Keep A0/2R as controls. C5 is a near-duplicate alternative rather than a third recommendation; C6’s lower drawdown is offset by a negative 2023 and heavy USDJPY concentration.')
para('Limits: rankings are in-sample after multiple related screens; trades and months are correlated, and annual positives are not independent out-of-sample confirmation. Frozen trades omit newly admitted/rejected signals and changes to compounding, aggregate/currency risk, daily/peak breakers, margin and execution. Reduced participation can mechanically lower drawdown. Cash conversion/rounding remain approximate: saved 2R replay is R45.84 below the recorded baseline while matching all exit reasons. Original provisional calendar and zero-commission/swap assumptions remain. Nothing here establishes live profitability or authorizes a strategy-rule change.')
html.append('</body></html>');(p/'report.html').write_text('\n'.join(html),encoding='utf-8')
files=[x for x in p.iterdir() if x.is_file() and x.name!='manifest.json']
(p/'manifest.json').write_text(json.dumps({x.name:hashlib.sha256(x.read_bytes()).hexdigest() for x in files},indent=2))
print('Saved results/combined-screen/report.html')
for d in ds:
 worst=min(d['monthly'],key=lambda k:d['monthly'][k]['net']);print(d['name'],'worst',worst,d['monthly'][worst]['net'])
