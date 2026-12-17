from pathlib import Path
from html import escape
import json,gzip,hashlib
P=Path(__file__).resolve().parent;ROOT=P.parents[1]
r=json.loads((P/'results.json').read_text());m=json.loads((P/'frozen-matches.json').read_text());c=json.loads((P/'covariate-coverage.json').read_text());raw=json.loads((P/'raw-spread-cohorts.json').read_text())
labels={'SR_vs_trend':'All SR vs non-SR trend','SR_vs_random_direction':'SR vs fair random direction','qualified_SR_vs_trend':'Spread-pass SR vs non-SR trend','qualified_vs_rejected_SR':'Spread-pass vs spread-fail SR'}
h=['<!doctype html><html><head><meta charset="utf-8"><title>Phase 6.4 matched control study</title><style>body{font:15px system-ui;max-width:1450px;margin:30px auto;padding:0 20px;color:#1e2933}p,li{line-height:1.55}table{border-collapse:collapse;width:100%;margin:15px 0 28px}td,th{padding:8px;border-bottom:1px solid #ddd;text-align:right}td:first-child,th:first-child{text-align:left}th{background:#edf2f6}</style></head><body><h1>Phase 6.4 — matched control experiments</h1><p>6 December 2026. Existing 2023–2024 event data only. No new prices, EA changes, portfolio backtests or parameter searches.</p>']
def para(t):h.append('<p>'+escape(t)+'</p>')
def table(title,heads,rows):
 h.append('<h2>'+escape(title)+'</h2><table><tr>'+''.join('<th>'+escape(str(x))+'</th>' for x in heads)+'</tr>')
 for row in rows:h.append('<tr>'+''.join('<td>'+escape(str(x))+'</td>' for x in row)+'</tr>')
 h.append('</table>')
def f(v,n=3):return '—' if v is None else f'{v:,.{n}f}'
def ci(v):return '['+', '.join(f(x) for x in v)+']'
para('Conclusion: the full matched sample shows a small positive incremental 2h S/R return relative to nearby trend-only opportunities, but both cohorts lose after spread. The advantage is not statistically secure after non-overlap thinning and is absent among spread-qualified S/R candidates. Random-direction comparisons do not show a positive primary directional edge. The spread filter improves raw executable averages, but independent predictive-quality improvement is not established. Further bounded falsification/replication research is defensible; these results do not justify portfolio optimization or a claimed tradable edge.')
para('Rules were written to protocol.json before control outcomes were inspected. The primary horizon remains 2h. Match one-to-one without replacement, within the same pair, direction, session and New York calendar date. Calipers: relative ATR volatility ratio ≤1.25, absolute spread/ATR difference ≤0.05, and remaining-time difference ≤60 minutes. Minimize the sum of squared caliper-scaled differences, process treatments chronologically, break ties by ID, and never relax calipers. All valid S/R events are excluded from trend controls. Each comparison is independently matched, so control reuse between comparisons is possible and their results are dependent.')
para('Confirmation covariates use the last valid cached quote strictly before confirmation, no older than 5 seconds: relative volatility = confirmation ATR / midpoint; spread = quote spread / ATR; remaining time = known flatten deadline minus confirmation. The earlier study’s post-confirmation entry quote was deliberately not used for matching. Fresh confirmation snapshots exist for 26,445/28,040 opportunities and 1,020/1,067 S/R events. Matching is retrospective and may pair an earlier or later same-day opportunity; every covariate is measured at its own observation’s confirmation. No return or endpoint-availability flag entered matching.')
rows=[]
for x in m:
 if isinstance(x['quality'],dict):quality=max(abs(v['SMD']) for v in x['quality'].values() if v['SMD'] is not None)
 else:quality=0
 rows.append([labels[x['name']],x['treated_total'],x['matched'],x.get('unmatched_counts',{}).get('MISSING_CONFIRMATION_COVARIATES',0),x.get('unmatched_counts',{}).get('NO_UNUSED_CONTROL_WITHIN_FROZEN_CALIPERS',0),f(quality)])
table('Sample retention and balance before outcomes',['Comparison','Treatments','Matched timestamps/sets','Missing confirmation features','No caliper match','Maximum absolute matched SMD'],rows)
para('Matched standardized differences for all-S/R trend controls are −0.012 for log relative volatility, +0.009 for spread/ATR and +0.027 for remaining time. Mean absolute time separation is 22.45 minutes; maximum is 60. Exact matching guarantees identical pair/direction/session/date. Qualified/rejected common support is only 51/357 passers, so that contrast represents a narrow boundary population, not the whole filter effect.')
rows=[]
for key,result in r.items():
 d=result['horizons']['2h'];rows.append([labels[key],d['n'],f(d['treatment_gross_mean']),f(d['control_gross_mean']),f(d['gross_difference']),f(d['treatment_net_mean']),f(d['control_net_mean']),f(d['net_difference']),ci(d['day_bootstrap']['net_95CI']),ci(d['week_bootstrap']['net_95CI'])])
table('Primary 2h results — all returns in confirmation ATR',['Comparison','Complete sets','Treatment gross','Control gross','Gross Δ','Treatment net','Control net','Net Δ','Day-block net Δ 95% CI','Week-block net Δ 95% CI'],rows)
rows=[]
for key,result in r.items():
 d=result['horizons']['2h'];rows.append([labels[key],ci(d['day_bootstrap']['gross_95CI']),ci(d['week_bootstrap']['gross_95CI']),ci(d['day_bootstrap']['net_family4_98_75CI']),ci(d['week_bootstrap']['net_family4_98_75CI']),d['day_bootstrap']['blocks'],d['week_bootstrap']['blocks']])
table('Primary uncertainty and four-comparison adjustment',['Comparison','Day gross Δ 95% CI','Week gross Δ 95% CI','Day net Δ 98.75% CI','Week net Δ 98.75% CI','Active NY days','Active weeks'],rows)
para('Intervals use 20,000 resamples of whole active New York dates, or separately whole active ISO weeks, retaining matched sets together and estimating the observation-weighted paired mean difference. Same-day matching keeps both members in the same resampling block. Seed 20261206. The 98.75% intervals are Bonferroni intervals for the four primary 2h net contrasts. Full-sample all-S/R versus trend survives that adjustment, but overlap sensitivity remains important. Bootstrap stationarity and limited historical variation are assumptions; these are not out-of-sample intervals.')
para('Random-direction benchmark: for each S/R timestamp, retain exactly the same pair, entry/exit quotes and ATR and average fair 50/50 long/short outcomes. Gross expected return is zero; executable expected return is negative spread drag. This is the exact fair-coin expectation, not a favourable seed or an independent doubled sample. Treatment minus this benchmark equals the original directional gross return. The 962 complete timestamp comparisons show no primary advantage. This comparison tests direction against chance, not S/R’s incremental contribution beyond trend.')
rows=[]
for key,result in r.items():
 d=result['horizons']['2h']['nonoverlap_sensitivity'];rows.append([labels[key],d['selected_before_outcomes'],d['n'],f(d['gross_difference']),f(d['net_difference']),ci(d['day_bootstrap']['net_95CI']),ci(d['week_bootstrap']['net_95CI'])])
table('Non-overlapping same-pair sensitivity, primary 2h',['Comparison','Sets retained before coverage','Complete sets','Gross Δ','Net Δ','Day net Δ 95% CI','Week net Δ 95% CI'],rows)
para('Thinning keeps the earliest set for each pair, then excludes later sets whose combined treatment/control planned holding intervals overlap retained sets. Selection occurs before endpoint exclusions and does not inspect returns. Members within a set can overlap by design. All-S/R net advantage drops from +0.142 to +0.090 ATR (469 complete sets); its day/week intervals include zero. Thus the full-sample advantage should not be described as robust to overlapping observations.')
rows=[]
for key,result in r.items():
 for year,d in result['horizons']['2h']['annual'].items():rows.append([labels[key],year,d['n'],f(d['treatment_gross_mean']),f(d['control_gross_mean']),f(d['treatment_net_mean']),f(d['control_net_mean']),f(d['net_difference'])])
table('Annual consistency, primary 2h',['Comparison','Year','N','Treatment gross','Control gross','Treatment net','Control net','Net Δ'],rows)
rows=[]
for pair in ['EURUSD','GBPUSD','USDJPY','USDCHF','USDCAD','AUDUSD','NZDUSD']:
 row=[pair]
 for key in labels:
  d=r[key]['horizons']['2h']['pairs'][pair];row.append(f"{d['n']} / {d['net_difference']:+.3f}")
 rows.append(row)
table('Per-pair consistency: count / primary net incremental ATR',['Pair']+list(labels.values()),rows)
para('All-S/R versus trend has positive differences in both years (+0.111 / +0.173 ATR) and six of seven pairs, but absolute treatment net means remain negative in both years. Spread-qualified versus trend changes from +0.034 in 2023 to −0.059 in 2024; only three pairs have positive differences and several cells are very small (NZDUSD N=4). Random-direction contrasts reverse sign between years. Per-pair and annual slices are descriptive, not separately powered confirmations.')
rows=[]
for flag in ['PASS','FAIL']:
 d=raw[flag]['2h'];rows.append([flag,d['candidate_n'],d['valid_n'],f(d['gross_mean']),f(d['net_mean']),f(d['gross_mean']-d['net_mean']),f(d['annual']['2023']['net_mean']),f(d['annual']['2024']['net_mean'])])
table('Unmatched spread cohorts, primary 2h',['A0 spread ratio','Candidates','Valid 2h','Gross mean ATR','Net mean ATR','Mean spread drag ATR','2023 net','2024 net'],rows)
para('Spread classification reproduces the authoritative Sizing.mqh calculation in integer points: buy raw SL = zone lower −0.50×ATR; sell raw SL = zone upper +0.50×ATR + entry spread. Round buy SL down / sell SL up to the saved tick grid, measure D from executable ask/bid, and pass iff D>0 and 10×spread≤D. No 0.10×ATR substitute, generic stop or synthetic control zone is used. All 1,067 candidates classify: 357 pass, 710 fail. A conservative ±1e−6-point perturbation detects possible classification ambiguity from saved 12-decimal features; none were ambiguous. The saved baseline broker point/tick metadata is available but its historical applicability remains unverified. Long/short point-space fixtures based on the native sizing examples, plus inclusive boundary checks, passed. This is the spread rule alone, not full A0 admission: six candidates fail the separate favourable-zone-side check, including one ratio passer.')
para('The raw passing cohort is better by +0.303 ATR net, consisting of about +0.111 gross and 0.192 lower spread drag. That is a useful descriptive cost-quality improvement, but not proof of added predictive skill. After matching costs, volatility, time and calendar, passers have essentially zero advantage over trend controls. The 48 complete passer-versus-rejected pairs have a negative difference, but the comparison loses significance after the four-comparison adjustment and non-overlap thinning. Matching on spread intentionally conditions away much of the filter’s cost channel; limited common support and unbalanced zone geometry prevent interpreting this as evidence that the filter itself causes harm. Non-S/R controls have no S/R zone, so they cannot honestly be assigned an A0 stop or called spread-qualified under that exact rule.')
rows=[]
for key,result in r.items():
 for horizon,d in result['horizons'].items():
  co=d['coverage'];rows.append([labels[key],horizon,result['matched_before_outcomes'],d['n'],co.get('treatment_only_missing',0),co.get('control_only_missing',0),co.get('both_missing',0),co.get('treatment_HORIZON_EXCEEDS_TRADING_DAY',0),co.get('treatment_STALE_EXIT_QUOTE',0),co.get('control_HORIZON_EXCEEDS_TRADING_DAY',0),co.get('control_STALE_EXIT_QUOTE',0)])
table('Endpoint coverage: no rematching after exclusions',['Comparison','Horizon','Frozen sets','Complete','T only missing','C only missing','Both missing','T beyond EOD','T stale','C beyond EOD','C stale'],rows)
para('Main all-S/R 2h analysis retains 798/1,067 original candidates: 47 lack fresh confirmation covariates, 76 have no allowed match, and 146 matched sets lose at least one endpoint. Qualified comparison retains 287/357, with six missing confirmation snapshots, 15 no matches and 49 incomplete pairs. Horizon exclusions and stale-quote exclusions may be nonrandom by time, pair or volatility. Matching quality does not eliminate selection bias from missing outcomes. Existing calendar assumptions, early-2023 warmup and spread-only net returns remain unchanged. No fees, slippage or portfolio constraints are fabricated.')
rows=[]
for key,result in r.items():
 for horizon,d in result['horizons'].items():
  if horizon=='2h':continue
  rows.append([labels[key],horizon,d['n'],f(d['treatment_gross_mean']),f(d['control_gross_mean']),f(d['treatment_net_mean']),f(d['control_net_mean']),f(d['gross_difference']),f(d['net_difference']),ci(d['day_bootstrap']['net_95CI']),ci(d['week_bootstrap']['net_95CI'])])
table('Secondary exploratory horizons',['Comparison','Horizon','N','T gross','C gross','T net','C net','Gross Δ','Net Δ','Day net Δ 95% CI','Week net Δ 95% CI'],rows)
para('Multiple testing: four primary net contrasts receive the stated family adjustment; gross outcomes, 1h/4h/EOD, annual/pair slices and overlap sensitivities are additional dependent diagnostics, not independent confirmations. Previous retrospective strategy screens already used these development years. Matching rules were not optimized against returns, but that does not erase prior research selection or establish validation. Secondary EOD positivity cannot replace the predeclared 2h result.')
para('Research decision: S/R shows a modest conditional relative association in the full matched sample, but no established robust, executable positive 2h edge. The existing spread filter reduces observed friction and improves raw candidate averages; no additional predictive advantage is established for passers. A narrowly predeclared replication/falsification of the overlap-sensitive S/R-versus-trend effect is justified if research continues. Further portfolio optimization, pair selection or new matching-rule searches are not justified by these results. No further experiments were launched.')
para('Reproduction: prepare_covariates.py reads cached quotes only and reconstructs confirmation features/A0 spread classification; match.py reads covariates only and freezes IDs plus SHA256; evaluate.py joins frozen matches to saved forward returns and performs block inference; report.py renders this report. protocol.json, covariates.jsonl.gz, frozen-matches.json, paired-outcomes.jsonl.gz, results.json, raw-spread-cohorts.json and manifests retain the evidence. No MT5/API data reads or order calls are used.')
h.append('</body></html>');(P/'report.html').write_text('\n'.join(h),encoding='utf-8')
print('Saved',P/'report.html')
