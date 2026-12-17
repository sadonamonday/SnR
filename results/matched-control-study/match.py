from pathlib import Path
from collections import defaultdict,Counter
import gzip,json,math,hashlib
import numpy as np
P=Path(__file__).resolve().parent
fs=[json.loads(l) for l in gzip.open(P/'covariates.jsonl.gz','rt')];idx={f['id']:f for f in fs}
all_sr=[f for f in fs if f['is_sr']];qualified=[f for f in all_sr if f['spread_status']=='PASS'];rejected=[f for f in all_sr if f['spread_status']=='FAIL'];trend=[f for f in fs if not f['is_sr']]
def group(f):return f['pair'],f['direction'],f['session'],f['ny_day']
L=math.log(1.25)
def distance(t,c):
 a=math.log(t['relative_volatility']/c['relative_volatility']);b=t['spread_ATR']-c['spread_ATR'];d=t['remaining_confirmation_s']-c['remaining_confirmation_s']
 if abs(a)>L or abs(b)>.05 or abs(d)>3600:return None
 return (a/L)**2+(b/.05)**2+(d/3600)**2

def smd(a,b):
 den=math.sqrt((np.var(a,ddof=1)+np.var(b,ddof=1))/2) if len(a)>1 and len(b)>1 else 0
 return float((np.mean(a)-np.mean(b))/den) if den>0 else None

def quality(matches):
 if not matches:return {}
 treated=[idx[m['treatment']] for m in matches];controls=[idx[m['control']] for m in matches]
 assert all(group(t)==group(c) and distance(t,c) is not None for t,c in zip(treated,controls))
 vals={}
 for field,transform in [('log_relative_volatility',lambda f:math.log(f['relative_volatility'])),('spread_ATR',lambda f:f['spread_ATR']),('remaining_hours',lambda f:f['remaining_confirmation_s']/3600)]:
  a=np.array([transform(f) for f in treated]);b=np.array([transform(f) for f in controls]);vals[field]={'treatment_mean':float(a.mean()),'control_mean':float(b.mean()),'SMD':smd(a,b),'mean_absolute_difference':float(np.abs(a-b).mean()),'max_absolute_difference':float(np.abs(a-b).max())}
 return vals

def match(name,treated,controls):
 pool=defaultdict(list)
 for c in controls:
  if c['covariate_status']=='OK':pool[group(c)].append(c)
 used=set();matches=[];unmatched=[]
 for t in sorted(treated,key=lambda f:(f['confirmation_utc'],f['pair'],f['id'])):
  if t['covariate_status']!='OK':unmatched.append({'id':t['id'],'reason':'MISSING_CONFIRMATION_COVARIATES'});continue
  options=[]
  for c in pool[group(t)]:
   if c['id'] in used:continue
   d=distance(t,c)
   if d is not None:options.append((d,c['id']))
  if not options:unmatched.append({'id':t['id'],'reason':'NO_UNUSED_CONTROL_WITHIN_FROZEN_CALIPERS'});continue
  d,cid=min(options);used.add(cid);matches.append({'treatment':t['id'],'control':cid,'distance':d})
 assert len({m['control'] for m in matches})==len(matches)
 return {'name':name,'treated_total':len(treated),'control_total':len(controls),'matched':len(matches),'unmatched_counts':dict(Counter(x['reason'] for x in unmatched)),'matches':matches,'unmatched':unmatched,'quality':quality(matches)}
results=[match('SR_vs_trend',all_sr,trend),{'name':'SR_vs_random_direction','treated_total':len(all_sr),'control_total':len(all_sr),'matched':len(all_sr),'matches':[{'treatment':f['id'],'control':f['id'],'random_direction_expectation':True} for f in all_sr],'quality':'Exact same timestamps/pair/quotes; fair direction mixture'},match('qualified_SR_vs_trend',qualified,trend),match('qualified_vs_rejected_SR',qualified,rejected)]
(P/'frozen-matches.json').write_text(json.dumps(results,indent=2))
(P/'match-freeze.sha256').write_text(hashlib.sha256((P/'frozen-matches.json').read_bytes()).hexdigest())
for r in results:print(r['name'],'treated',r['treated_total'],'matched',r['matched'],'unmatched',r.get('unmatched_counts'), 'quality',r['quality'])
