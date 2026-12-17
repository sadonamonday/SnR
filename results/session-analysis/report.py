from pathlib import Path
from html import escape
import json,numpy as np,hashlib
p=Path(__file__).resolve().parent
s=json.loads((p/'summary.json').read_text());ts=json.loads((p/'trades.json').read_text());rs=json.loads((p/'excursions.json').read_text());rm={r['intent']:r for r in rs}
parts=['<!doctype html><html><head><meta charset="utf-8"><title>A0 session analysis</title><style>body{font:15px system-ui;max-width:1200px;margin:35px auto;padding:0 20px;color:#18202a}table{border-collapse:collapse;margin:16px 0 28px;width:100%}td,th{padding:7px 10px;border-bottom:1px solid #ddd;text-align:right}td:first-child,th:first-child{text-align:left}th{background:#eef2f5}p{line-height:1.5}.note{color:#52606e}</style></head><body><h1>A0 exploratory baseline: session and trade behaviour</h1><p>157 trades; net ZAR 6,153.28; profit factor 1.194. No strategy changes, optimisation or new backtest. Analysis date: 6 December 2026.</p>']
def paragraph(text):parts.append('<p>'+escape(text)+'</p>')
def table(title,heads,rows):
 parts.append('<h2>'+escape(title)+'</h2><table><tr>'+''.join('<th>'+escape(str(x))+'</th>' for x in heads)+'</tr>')
 for row in rows:parts.append('<tr>'+''.join('<td>'+escape(str(x))+'</td>' for x in row)+'</tr>')
 parts.append('</table>')
def metric_rows(mapping):
 return [[k,v['n'],f"{v['net']:,.2f}", 'no losses' if v['pf'] is None else f"{v['pf']:.3f}",f"{v['win_pct']:.2f}%",f"{v['expectancy']:.2f}",f"{v['mean_R']:.4f}",v['mean_remaining_h'],v['eod']] for k,v in mapping.items()]
heads=['Group','Trades','Net ZAR','PF','Win rate','Expectancy ZAR','Mean realised R','Mean hours remaining','EOD exits']
paragraph('Session definitions: London 08:00–17:00 Europe/London; New York 08:00–16:00 America/New_York; start inclusive/end exclusive. Overlap requires both to be open; the other groups require only one. Broker report times are mapped using the frozen exploratory offset profile. US/UK DST mismatch weeks are handled separately, not assigned a fixed overlap hour. Broker offsets remain provisional.')
paragraph('Win rate here means strictly positive net P&L: 76 wins / 157 = 48.41%; one flat USDCAD trade is included among MT5’s 77 non-losing trades (49.04%). PF = positive net cash / absolute negative net cash; expectancy = mean net cash. Mean realised R uses logged net P&L / initial planned monetary risk. Small samples are descriptive, not validated edges; all 21 pair/session cells have at most 22 trades.')
table('Session performance',heads,metric_rows(s['sessions']))
table('Entry hour: New York local time (hour beginning)',heads,metric_rows(dict(sorted(s['hours_NY'].items(),key=lambda x:int(x[0])))))
table('Entry hour: London local time (hour beginning)',heads,metric_rows(dict(sorted(s['hours_London'].items(),key=lambda x:int(x[0])))))
table('Currency pair × session',heads,metric_rows(s['pair_sessions']))
table('Time remaining at entry until configured mandatory flatten',heads,metric_rows(s['remaining']))
paragraph('Remaining time uses the trade-specific logged flatten_utc, including Friday/early-close constraints; it is not measured to the actual exit. No entry had less than one hour remaining. With under four hours remaining: 16 trades, net −1,028.41 ZAR. Entries at/after 13:00 New York: 15 trades, net −960.92 ZAR. These are overlapping descriptions, not independent findings.')
rows=[]
for group in ['All trades','London-only','Overlap','NY-only','EOD']:
 a=[rm[t['intent']] for t in ts if group=='All trades' or t['session']==group or t['reason']==group]
 q=np.quantile([r['mfe_lower_R'] for r in a],[.25,.5,.75]);mae=np.quantile([r['mae_lower_R'] for r in a],[.25,.5,.75])
 rows.append([group,len(a),*[f'{v:.3f}' for v in q],*[f'{v:.3f}' for v in mae]])
table('Measured price excursions in initial price R', ['Group','N','MFE Q1','MFE median','MFE Q3','MAE Q1','MAE median','MAE Q3'],rows)
paragraph('Price R = absolute actual entry fill minus initial SL. MFE uses bid for a long’s executable exit and ask for a short’s exit; MAE is the positive adverse magnitude. These price excursions differ from ZAR net R because costs/conversion are not applied at every tick. The report supplies seconds, not fill milliseconds: interior ticks plus actual exit establish lower bounds; all ticks in the boundary seconds establish upper bounds. Displayed quantiles use the lower bounds. Maximum bound widths: MFE 0.059R; MAE 0.121R. For all 82 EOD trades, MFE bounds coincide, so the EOD distribution and threshold counts are unaffected.')
table('EOD MFE distribution',['MFE range','Trades','Percent'],[[label,n,f'{100*n/82:.1f}%'] for label,n in [('[0, 0.5R)',26),('[0.5R, 1R)',28),('[1R, 1.5R)',17),('[1.5R, 2R)',11)]])
rows=[]
for group in ['All EOD','London-only','Overlap','NY-only']:
 a=[t for t in ts if t['reason']=='EOD' and (group=='All EOD' or t['session']==group)]
 rows.append([group,len(a),*[sum(rm[t['intent']]['mfe_lower_R']>=v for t in a) for v in [.5,1,1.5]]])
table('EOD trades reaching thresholds before closure (cumulative)', ['Group','EOD trades','≥0.5R','≥1R','≥1.5R'],rows)
paragraph('EOD MFE: median 0.738R, interquartile range 0.365–1.176R, maximum 1.982R. EOD trades collectively earned 13,861.80 ZAR (mean realised 0.339R): EOD exits are not inherently failures. Of the 55 SL trades, 17 previously reached 0.5R, seven reached 1R and one reached 1.5R. Twenty TP winners would also have their gross target reduced by a lower target. Threshold reach does not establish net profitability for an alternative strategy or account for changed portfolio opportunities.')
rows=[]
for group in ['London-only','Overlap','NY-only']:
 v=s['rejections'][group];rows.append([group,v['eligible_decisions'],v['decision_reasons']['QUOTE_ORDER_UNKNOWN'],f"{v['quote_order_rate_pct']:.2f}%",v['spread_rejections'],f"{v['spread_rate_pct']:.2f}%",f"{v['spread_per_accepted_pct']:.2f}%"])
table('Rejection rates by decision-time session',['Session','Eligible decisions','Quote-order rejects','Quote-order %','Spread rejects','Spread %','Spread % after admission'],rows)
paragraph('Common denominator: 995 logged candidate decisions excluding SESSION_CLOSED, grouped at the logged decision/submission time. The 390 quote-order and 428 spread rejections occur at different stages. Spread is only evaluated after admission: its conditional denominator is OBSERVATION_ACCEPTED (246 London-only, 249 overlap, 95 NY-only). No rate describes all market opportunities or all raw signals. Quote-order logs omit tick milliseconds, so exact-close versus pre-close causes cannot be split retrospectively.')
paragraph('Price-history provenance: read-only MT5 access returned 4,547,550 ticks across the 157 holding windows (including narrow endpoint margins), with no unavailable windows. API epoch fields were matched to broker-wall report timestamps before session conversion. All 157 entries and exits matched current or carried-forward quotes (five entries and 29 exits used the preceding quote). Per-window hashes, tick counts and bounds are saved in excursions.json. Forty windows contain at least one inter-tick gap over 60 seconds; the longest is 76.062 seconds. Silence alone does not prove missing ticks. Complete identity to the original tester tick stream cannot be independently established from this report. No reserved 2025–2026 prices were requested. Calendar and broker-cost assumptions remain exploratory.')
paragraph('Most justified research hypotheses: (1) compare a predeclared 13:00 New York final cutoff against 16:00, leaving target/risk unchanged; alternatively compare London-only versus overlap-only, without choosing individual winning hours. NY-only is only 22 trades, with 20 EOD exits, median MFE 0.322R and no TP exits. (2) separately compare fixed 1.5R and 1R targets against 2R; MFE shows opportunities but not a guaranteed improvement. Keep 2R as control. (3) do not tune pairs or hours yet: overlap profit is concentrated in USDJPY (+3,613.48 ZAR; other overlap pairs combined −488.94 ZAR), and cell sizes are small. Existing evidence does not support raising targets above 2R: observed excursions stop at actual exits. Rejection rates also condition the traded sample; preserve chronology checks.')
parts.append('</body></html>');(p/'report.html').write_text('\n'.join(parts),encoding='utf-8')
files=[p/'analyse.py',p/'measure_excursions.py',p/'trades.json',p/'summary.json',p/'excursions.json',p/'report.html']
(p/'analysis-manifest.json').write_text(json.dumps({str(x.name):hashlib.sha256(x.read_bytes()).hexdigest() for x in files},indent=2))
print('Saved report.html and reproducible analysis artifacts')
