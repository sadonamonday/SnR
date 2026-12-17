from pathlib import Path
from datetime import datetime
from collections import defaultdict,Counter
import gzip,json,hashlib
import numpy as np
P=Path(__file__).resolve().parent;ROOT=P.parents[1]
assert hashlib.sha256((P/'frozen-matches.json').read_bytes()).hexdigest()==(P/'match-freeze.sha256').read_text()
ms=json.loads((P/'frozen-matches.json').read_text());features={f['id']:f for f in (json.loads(l) for l in gzip.open(P/'covariates.jsonl.gz','rt'))}
rows={r['opportunity_id']:r for r in (json.loads(l) for l in gzip.open(ROOT/'results/entry-edge-study/opportunity-grid.jsonl.gz','rt'))}
B=20000;rng=np.random.default_rng(20261206)
def groupkey(day,weekly):
 dt=datetime.fromisoformat(day)
 return f'{dt.isocalendar().year}-{dt.isocalendar().week:02}' if weekly else day

def bootstrap(valid,weekly=False):
 if len(valid)<2:return None
 groups=defaultdict(list)
 for x in valid:groups[groupkey(x['day'],weekly)].append(x)
 data=np.array([[sum(x['gross_difference'] for x in xs),sum(x['net_difference'] for x in xs),len(xs)] for xs in groups.values()])
 n=len(data);means=[]
 for _ in range(B//1000):
  ix=rng.integers(0,n,size=(1000,n));total=data[ix].sum(axis=1);means.append(total[:,:2]/total[:,2,None])
 means=np.concatenate(means)
 return {'blocks':n,'replicates':B,'gross_95CI':np.quantile(means[:,0],[.025,.975]).tolist(),'net_95CI':np.quantile(means[:,1],[.025,.975]).tolist(),'net_family4_98_75CI':np.quantile(means[:,1],[.00625,.99375]).tolist()}

def stats(valid):
 if not valid:return {'n':0}
 return {'n':len(valid),'treatment_gross_mean':float(np.mean([x['treatment_gross'] for x in valid])),'control_gross_mean':float(np.mean([x['control_gross'] for x in valid])),'treatment_net_mean':float(np.mean([x['treatment_net'] for x in valid])),'control_net_mean':float(np.mean([x['control_net'] for x in valid])),'gross_difference':float(np.mean([x['gross_difference'] for x in valid])),'net_difference':float(np.mean([x['net_difference'] for x in valid]))}

def thin(matches,h):
 retained=[];end_by_pair={}
 for m in sorted(matches,key=lambda m:(features[m['treatment']]['confirmation_utc'],m['treatment'])):
  t=features[m['treatment']];c=features[m['control']];start=min(t['entry_quote_utc_ms'],c['entry_quote_utc_ms'])
  if h=='EOD':end=max(t['flatten_utc'],c['flatten_utc'])*1000
  else:end=max(t['entry_quote_utc_ms'],c['entry_quote_utc_ms'])+int(h[0])*3600000
  if start<end_by_pair.get(t['pair'],-1):continue
  retained.append(m);end_by_pair[t['pair']]=end
 return retained

def outcomes(matches,h):
 valid=[];status=Counter();details=[]
 for m in matches:
  t=rows[m['treatment']];c=rows[m['control']];a=t.get('returns',{}).get(h,{'status':t['entry_status']});b=c.get('returns',{}).get(h,{'status':c['entry_status']})
  ta=a['status']=='OK';cb=b['status']=='OK'
  if not ta:status['treatment_'+a['status']]+=1
  if not cb:status['control_'+b['status']]+=1
  if not ta or not cb:
   status['both_missing' if not ta and not cb else 'treatment_only_missing' if not ta else 'control_only_missing']+=1
   continue
  grossT=a['gross_mid_ATR'];netT=a['net_executable_ATR']
  if m.get('random_direction_expectation'):
   # Averaging fair long/short controls exactly: directional midpoint gain cancels; spread does not.
   drag=grossT-netT;grossC=0.;netC=-drag
   reverse_net=-grossT-drag
  else:grossC=b['gross_mid_ATR'];netC=b['net_executable_ATR'];reverse_net=None
  x={'treatment':m['treatment'],'control':m['control'],'day':features[m['treatment']]['ny_day'],'pair':t['pair'],'treatment_gross':grossT,'treatment_net':netT,'control_gross':grossC,'control_net':netC,'gross_difference':grossT-grossC,'net_difference':netT-netC,'random_reverse_net':reverse_net}
  if m.get('random_direction_expectation'):
   assert abs(x['gross_difference']-x['net_difference'])<1e-10
   x['random_reverse_gross']=-grossT;x['random_same_direction_probability']=.5
   same={'gross':grossT,'net':netT};reverse={'gross':-grossT,'net':reverse_net}
   x['random_long']=same if t['direction']=='buy' else reverse;x['random_short']=reverse if t['direction']=='buy' else same
  valid.append(x)
 status['both_valid']=len(valid)
 return valid,dict(status)

results={};records=[]
for comparison in ms:
 name=comparison['name'];result={'matched_before_outcomes':comparison['matched'],'horizons':{}}
 for h in ['1h','2h','4h','EOD']:
  valid,coverage=outcomes(comparison['matches'],h);d=stats(valid);d.update(coverage=coverage,day_bootstrap=bootstrap(valid),week_bootstrap=bootstrap(valid,True))
  d['annual']={year:stats([v for v in valid if v['day'].startswith(year)]) for year in ['2023','2024']}
  d['pairs']={pair:stats([v for v in valid if v['pair']==pair]) for pair in ['EURUSD','GBPUSD','USDJPY','USDCHF','USDCAD','AUDUSD','NZDUSD']}
  selected=thin(comparison['matches'],h);sv,sc=outcomes(selected,h);s=stats(sv);s.update(selected_before_outcomes=len(selected),coverage=sc,day_bootstrap=bootstrap(sv),week_bootstrap=bootstrap(sv,True));d['nonoverlap_sensitivity']=s
  result['horizons'][h]=d;records.extend(dict(comparison=name,horizon=h,**v) for v in valid)
 results[name]=result
 p=result['horizons']['2h'];print(name,'2h',stats([v for v in records if v['comparison']==name and v['horizon']=='2h']),'dayCI',p['day_bootstrap']['net_95CI'],'weekCI',p['week_bootstrap']['net_95CI'],'nonoverlap',p['nonoverlap_sensitivity']['n'],p['nonoverlap_sensitivity']['net_difference'],flush=True)
# Raw filter cohorts are descriptive, not an additional optimized or matched comparison.
raw={}
for flag in ['PASS','FAIL']:
 selected=[rows[k] for k,f in features.items() if f['is_sr'] and f['spread_status']==flag];raw[flag]={}
 for h in ['1h','2h','4h','EOD']:
  valid=[r for r in selected if r['entry_status']=='OK' and r['returns'][h]['status']=='OK'];n=len(valid)
  raw[flag][h]={'candidate_n':len(selected),'valid_n':n,'gross_mean':float(np.mean([r['returns'][h]['gross_mid_ATR'] for r in valid])),'net_mean':float(np.mean([r['returns'][h]['net_executable_ATR'] for r in valid])),'annual':{year:{'n':sum(str(r['confirmation_time_utc']).startswith(year) for r in valid),'gross_mean':float(np.mean([r['returns'][h]['gross_mid_ATR'] for r in valid if str(r['confirmation_time_utc']).startswith(year)])),'net_mean':float(np.mean([r['returns'][h]['net_executable_ATR'] for r in valid if str(r['confirmation_time_utc']).startswith(year)]))} for year in ['2023','2024']},'status':dict(Counter(r['returns'][h]['status'] if r['entry_status']=='OK' else r['entry_status'] for r in selected))}
(P/'results.json').write_text(json.dumps(results,indent=2));(P/'raw-spread-cohorts.json').write_text(json.dumps(raw,indent=2))
with gzip.open(P/'paired-outcomes.jsonl.gz','wt') as f:
 for r in records:f.write(json.dumps(r)+'\n')
print('RAW',json.dumps({flag:hs['2h'] for flag,hs in raw.items()},indent=2))
