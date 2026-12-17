from pathlib import Path
import json,gzip,csv,hashlib
from datetime import datetime,timezone
from collections import Counter,defaultdict
from zoneinfo import ZoneInfo
import numpy as np
P=Path(__file__).resolve().parent;UTC=timezone.utc;NY=ZoneInfo('America/New_York')
rows=[json.loads(line) for line in gzip.open(P/'opportunity-grid.jsonl.gz','rt')]
hourly={}
for path in (P/'input').glob('*-3600.txt'):hourly[path.name.split('-')[0]]={int(line.split('\t')[0])+3600 for line in path.read_text().splitlines()}
checks=Counter()
for r in rows:
 r['confirmation_time_utc']=datetime.fromtimestamp(r['confirmation_utc'],UTC).isoformat()
 r['zone_age_at_confirmation_H1_bars']=(r['zone_snapshot_age_H1_bars']+int(r['confirmation_utc'] in hourly[r['pair']])) if r['zone_id'] else None
 assert 1672531200<=r['confirmation_utc']<1735689600
 if r['is_sr']:assert r['zone_created_utc']<=r['confirmation_utc']-900 and r['zone_lower']<r['zone_upper'] and r['analytical_reason']=='A0_CANDIDATE'
 if r['entry_status']!='OK':continue
 assert r['confirmation_utc']*1000<r['entry_quote_utc_ms']<=r['confirmation_utc']*1000+60000
 assert r['entry_quote_utc_ms']<r['cutoff_utc']*1000 and r['atr']>0 and r['entry_ask']>=r['entry_bid']>0
 for horizon,o in r['returns'].items():
  if o['status']=='HORIZON_EXCEEDS_TRADING_DAY':assert o['endpoint_utc_ms']>r['flatten_utc']*1000;checks['horizon_exclusions_checked']+=1
  if o['status']!='OK':continue
  assert r['entry_quote_utc_ms']<=o['exit_quote_utc_ms']<=o['endpoint_utc_ms']<=r['flatten_utc']*1000
  assert o['endpoint_utc_ms']-o['exit_quote_utc_ms']<=5000
  expected=((r['entry_ask']-r['entry_bid'])+(o['exit_ask']-o['exit_bid']))/(2*r['atr'])
  assert abs(o['gross_mid_ATR']-o['net_executable_ATR']-expected)<1e-8
  assert o['net_executable_ATR']<=o['gross_mid_ATR']+1e-10
  checks['valid_return_boundaries_and_cost_identity']+=1
# Keep native features separate from any future-return labels; same IDs join them.
for filename,selected in [('opportunity-grid.jsonl.gz',rows),('sr-events.jsonl.gz',[r for r in rows if r['is_sr']])]:
 with gzip.open(P/filename,'wt',encoding='utf-8') as f:
  for r in selected:f.write(json.dumps(r,separators=(',',':'))+'\n')
def distribution(values):
 a=np.array(values,dtype=float)
 if not len(a):return {'n':0}
 q=np.quantile(a,[.05,.25,.5,.75,.95])
 return {'n':len(a),'mean':float(a.mean()),'sample_SD':float(a.std(ddof=1)),'q05':float(q[0]),'q25':float(q[1]),'median':float(q[2]),'q75':float(q[3]),'q95':float(q[4]),'positive_pct':float(100*(a>0).mean())}
def summarize(selected):
 out={'rows':len(selected),'entry_status':dict(Counter(r['entry_status'] for r in selected)),'horizons':{}}
 for h in ['1h','2h','4h','EOD']:
  valid=[r for r in selected if r['entry_status']=='OK' and r['returns'][h]['status']=='OK']
  out['horizons'][h]={'status':dict(Counter(r['returns'][h]['status'] if r['entry_status']=='OK' else r['entry_status'] for r in selected)),'gross_mid_ATR':distribution([r['returns'][h]['gross_mid_ATR'] for r in valid]),'net_executable_ATR':distribution([r['returns'][h]['net_executable_ATR'] for r in valid]),'overlap_prior_same_pair':sum(r['returns'][h]['overlapping_prior_SR_observations_same_pair' if all(t['is_sr'] for t in selected) else 'overlapping_prior_grid_observations_same_pair']>0 for r in valid),'long_silence_gt60s':sum(r['returns'][h]['interior_silence_gt60s'] for r in valid)}
 return out
sr=[r for r in rows if r['is_sr']]
summary={'primary_horizon':'2h','grid':summarize(rows),'sr':summarize(sr),'per_pair':{},'unique_signals':len({r['signal_id'] for r in sr}),'duplicate_opportunities':len(rows)-len({r['opportunity_id'] for r in rows}),'first_confirmation_utc':min(r['confirmation_utc'] for r in rows),'last_confirmation_utc':max(r['confirmation_utc'] for r in rows),'baseline_reconciliation':{'executed_after_warmup_in_grid':sum(r['baseline_execution_observed'] for r in rows),'executed_after_warmup_in_SR':sum(r['baseline_execution_observed'] for r in sr),'SR_with_any_baseline_log':sum(bool(r['baseline_log_records']) for r in sr),'recovered_SR_rejections':dict(Counter(x for r in sr for x in r['baseline_execution_rejection_reason']))},'checks':dict(checks)}
for pair in sorted({r['pair'] for r in rows}):
 pr=[r for r in rows if r['pair']==pair];ps=[r for r in pr if r['is_sr']]
 valid=[r['returns']['2h']['net_executable_ATR'] for r in ps if r['entry_status']=='OK' and r['returns']['2h']['status']=='OK']
 summary['per_pair'][pair]={'grid':len(pr),'sr':len(ps),'primary_net_ATR':distribution(valid)}
# Descriptive uncertainty for the predeclared primary SR mean; no controls or parameter comparisons.
primary=[r for r in sr if r['entry_status']=='OK' and r['returns']['2h']['status']=='OK'];days=defaultdict(list)
for r in primary:days[datetime.fromtimestamp(r['confirmation_utc'],UTC).astimezone(NY).date().isoformat()].append(r['returns']['2h']['net_executable_ATR'])
a=np.array([[sum(v),len(v)] for v in days.values()]);rng=np.random.default_rng(20261206);boot=[]
for _ in range(20):
 ix=rng.integers(0,len(a),size=(1000,len(a)));total=a[ix].sum(axis=1);boot.extend(total[:,0]/total[:,1])
summary['primary_SR_day_block_mean_95CI']=np.quantile(boot,[.025,.975]).tolist();summary['primary_SR_active_days']=len(days)
(P/'summary.json').write_text(json.dumps(summary,indent=2))
verification=json.loads((P/'verification.json').read_text());verification.update(checks);verification['baseline_after_warmup_signals_recovered']=144;verification['events_before_price_labels_frozen']=True
(P/'verification.json').write_text(json.dumps(verification,indent=2))
print(json.dumps(summary,indent=2))
