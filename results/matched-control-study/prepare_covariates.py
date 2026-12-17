from pathlib import Path
from datetime import datetime,timezone
from zoneinfo import ZoneInfo
from collections import defaultdict,Counter
import numpy as np,json,gzip,math,hashlib
ROOT=Path(__file__).resolve().parents[2];P=ROOT/'results/matched-control-study';E=ROOT/'results/entry-edge-study';UTC=timezone.utc;NY=ZoneInfo('America/New_York')
rows=[json.loads(l) for l in gzip.open(E/'opportunity-grid.jsonl.gz','rt')];spec=json.loads((ROOT/'results/baseline/current-symbol-evidence.json').read_text())
O=[]
for line in (E/'input/profile.txt').read_text().splitlines():
 x=line.split('\t')
 if x[0]=='O':O.append(tuple(map(int,x[1:4])))
def off(t):return next(o for a,b,o in O if a<=t<b)
cache=defaultdict(list)
for folder in [ROOT/'results/retrospective/cache',E/'tick-cache']:
 for path in folder.glob('*.npz'):
  pair,a,b=path.stem.split('-');cache[pair].append((int(a),int(b),path))
groups=defaultdict(list)
for r in rows:
 server=r['confirmation_utc']+off(r['confirmation_utc']);groups[(r['pair'],datetime.fromtimestamp(server,UTC).date())].append(r)
def spread_test(r):
 if not r['is_sr']:return {'spread_status':'NOT_APPLICABLE_NO_SR_ZONE'}
 if r['entry_status']!='OK':return {'spread_status':'MISSING_ENTRY_QUOTE'}
 if r['pair'] not in spec:return {'spread_status':'MISSING_BROKER_GRID'}
 point=spec[r['pair']]['point'];tick=int(math.floor(spec[r['pair']]['trade_tick_size']/point+0.5));assert point>0 and tick>0
 bid=int(math.floor(r['entry_bid']/point+.5));ask=int(math.floor(r['entry_ask']/point+.5));spread=ask-bid
 assert bid>0 and ask>=bid and bid%tick==0 and ask%tick==0
 buy=r['direction']=='buy';entry=ask if buy else bid
 raw=r['zone_lower']/point-.5*r['atr']/point if buy else r['zone_upper']/point+.5*r['atr']/point+spread
 def rounded(x):return (math.floor(x/tick) if buy else math.ceil(x/tick))*tick
 stop=rounded(raw);D=entry-stop if buy else stop-entry
 possible=[]
 for v in [raw-1e-6,raw,raw+1e-6]:
  st=rounded(v);dist=entry-st if buy else st-entry;possible.append(dist>0 and 10*spread<=dist)
 status='ROUNDING_AMBIGUOUS' if len(set(possible))>1 else ('PASS' if possible[1] else 'FAIL')
 side_ok=entry>r['zone_upper']/point if buy else entry<r['zone_lower']/point
 return {'spread_status':status,'entry_spread_points':spread,'stop_points':stop,'distance_points':D,'spread_stop_ratio':spread/D if D>0 else None,'point':point,'tick_points':tick,'zone_side_ok':bool(side_ok),'stop_rounding_uncertain':rounded(raw-1e-6)!=rounded(raw+1e-6)}
features=[]
for gn,((pair,day),rr) in enumerate(sorted(groups.items())):
 lo=min(r['confirmation_utc']+off(r['confirmation_utc']) for r in rr)-5;hi=max(r['confirmation_utc']+off(r['confirmation_utc']) for r in rr)
 chunks=[]
 for a,b,path in cache[pair]:
  if a<=hi and b>=lo:
   d=np.load(path)['ticks'];d=d[(d['time_msc']>=lo*1000)&(d['time_msc']<hi*1000)&(d['bid']>0)&(d['ask']>=d['bid'])];chunks.append(d)
 data=np.concatenate(chunks) if chunks else None
 if data is not None:data=data[np.argsort(data['time_msc'],kind='stable')]
 for r in rr:
  t=r['confirmation_utc'];server=t+off(t);mid=None
  f={'id':r['opportunity_id'],'pair':pair,'direction':r['direction'],'session':r['session'],'confirmation_utc':t,'ny_day':datetime.fromtimestamp(t,UTC).astimezone(NY).date().isoformat(),'is_sr':r['is_sr'],'atr':r['atr'],'remaining_confirmation_s':r['flatten_utc']-t,'entry_quote_utc_ms':r.get('entry_quote_utc_ms'),'flatten_utc':r['flatten_utc'],'covariate_status':'NO_FRESH_PRE_CONFIRMATION_QUOTE',**spread_test(r)}
  if data is not None:
   ix=int(np.searchsorted(data['time_msc'],server*1000,side='left'))-1
   if ix>=0:
    q=data[ix];age=server*1000-int(q['time_msc'])
    if 0<age<=5000:
     mid=float((q['bid']+q['ask'])/2);f.update(covariate_status='OK',confirmation_bid=float(q['bid']),confirmation_ask=float(q['ask']),confirmation_quote_age_ms=age,confirmation_quote_utc_ms=int(q['time_msc'])-off(t)*1000,relative_volatility=r['atr']/mid,spread_ATR=float((q['ask']-q['bid'])/r['atr']))
  features.append(f)
 if (gn+1)%250==0:print('Confirmation snapshots',gn+1,'/',len(groups),flush=True)
features.sort(key=lambda f:(f['confirmation_utc'],f['pair'],f['id']))
# Deterministic inclusive-boundary and short-spread-adjustment fixtures, independent of returns.
assert 10*10<=100 and not 10*11<=100
spec['POINT_FIXTURE']={'point':1.0,'trade_tick_size':1.0}
q={'is_sr':True,'entry_status':'OK','pair':'POINT_FIXTURE','direction':'buy','entry_bid':110090.0,'entry_ask':110100.0,'zone_lower':110005.0,'zone_upper':110025.0,'atr':10.0}
a=spread_test(q);assert a['stop_points']==110000 and a['distance_points']==100 and a['spread_status']=='PASS'
q.update(direction='sell',entry_bid=110000.0,entry_ask=110010.0,zone_lower=110030.0,zone_upper=110085.0)
a=spread_test(q);assert a['stop_points']==110100 and a['distance_points']==100 and a['spread_status']=='PASS'
with gzip.open(P/'covariates.jsonl.gz','wt') as f:
 for x in features:f.write(json.dumps(x)+'\n')
summary={'all':dict(Counter(x['covariate_status'] for x in features)),'SR':dict(Counter(x['covariate_status'] for x in features if x['is_sr'])),'spread_SR':dict(Counter(x['spread_status'] for x in features if x['is_sr'])),'zone_side_failures':sum(x.get('zone_side_ok') is False for x in features),'rounding_uncertain_stops':sum(x.get('stop_rounding_uncertain',False) for x in features),'fixtures':'passed long/short outward stop and inclusive spread checks'}
(P/'covariate-coverage.json').write_text(json.dumps(summary,indent=2));print(json.dumps(summary,indent=2))
