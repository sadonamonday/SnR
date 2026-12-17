from pathlib import Path
from datetime import datetime,timezone
from decimal import Decimal,ROUND_CEILING,ROUND_FLOOR
import json,numpy as np,MetaTrader5 as mt,hashlib
ROOT=Path(__file__).resolve().parents[2];OUT=ROOT/'results/retrospective';CACHE=OUT/'cache';UTC=timezone.utc
trades=json.loads((ROOT/'results/session-analysis/trades.json').read_text())
spec=json.loads((ROOT/'results/baseline/current-symbol-evidence.json').read_text())
offsets=[]
for line in (ROOT/'results/snapshots/A0-20261206-pre-research/configuration/SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv').read_text().splitlines():
 x=line.split('\t')
 if x[0]=='O':offsets.append(tuple(map(int,x[1:4])))
def server_epoch(utc):
 return utc+next(o for a,b,o in offsets if a<=utc<b)
def utc_epoch(server):
 found=[server-o for a,b,o in offsets if a<=server-o<b];assert len(found)==1;return found[0]
def cache_ticks(pair,a,b):
 path=CACHE/f'{pair}-{a}-{b}.npz'
 if path.exists():return np.load(path)['ticks']
 d=mt.copy_ticks_range(pair,datetime.fromtimestamp(a,UTC),datetime.fromtimestamp(b,UTC),mt.COPY_TICKS_ALL)
 assert d is not None and len(d),(pair,a,b,mt.last_error())
 assert np.all(d['time_msc'][1:]>=d['time_msc'][:-1]);assert np.all((d['bid']>0)&(d['ask']>=d['bid']))
 np.savez_compressed(path,ticks=d);return d

def target(t,rr):
 entry=Decimal(str(t['entry']));sl=Decimal(str(t['sl']));tick=Decimal(str(spec[t['pair']]['trade_tick_size']))
 raw=entry+(1 if t['side']=='buy' else -1)*Decimal(str(rr))*abs(entry-sl)
 return float((raw/tick).to_integral_value(rounding=ROUND_CEILING if t['side']=='buy' else ROUND_FLOOR)*tick)
def cash(t,price,q,fx):
 profit=(price-t['entry'])*(1 if t['side']=='buy' else -1)*spec[t['pair']]['trade_contract_size']*t['volume']
 # USDJPY/USDCHF/USDCAD profits are first converted from quote currency to USD.
 if spec[t['pair']]['currency_profit']!='USD':profit/=float(q['ask'] if profit>=0 else q['bid'])
 return round(profit*float(fx['bid'] if profit>=0 else fx['ask'])+t['entry_cost'],2)
assert mt.initialize(path=r'C:\Program Files\MetaTrader 5\terminal64.exe',timeout=15000),mt.last_error()
results=[];checks=[]
try:
 for i,t in enumerate(trades):
  entry=int(datetime.strptime(t['entry_server'],'%Y.%m.%d %H:%M:%S').replace(tzinfo=UTC).timestamp())
  eu=datetime.fromisoformat(t['entry_utc']).timestamp();deadline=server_epoch(round(eu+t['remaining_hours']*3600))
  assert datetime(2023,1,1,tzinfo=UTC).timestamp()<=entry<deadline<datetime(2025,1,1,tzinfo=UTC).timestamp()
  d=cache_ticks(t['pair'],entry-90,int(deadline)+1);fx=cache_ticks('USDZAR',entry-90,int(deadline)+1)
  tm=d['time_msc'];exitq=d['bid'] if t['side']=='buy' else d['ask'];entq=d['ask'] if t['side']=='buy' else d['bid']
  matches=np.flatnonzero((tm>=entry*1000)&(tm<(entry+1)*1000)&np.isclose(entq,t['entry'],rtol=0,atol=1e-8))
  entry_ms=int(tm[matches[0]]) if len(matches) else entry*1000
  if not len(matches):
   prior=np.searchsorted(tm,entry_ms,side='left')-1;assert abs(entq[prior]-t['entry'])<1e-8
  available=np.flatnonzero((tm>=entry_ms)&(tm<=deadline*1000))
  assert len(available)
  # Both barriers use chronological executable liquidation quotes; no MFE inference.
  for rr in [1,1.5,2,2.5,3]:
   tp=target(t,rr);px=exitq[available]
   stop=px<=t['sl']+1e-10 if t['side']=='buy' else px>=t['sl']-1e-10
   take=px>=tp-1e-10 if t['side']=='buy' else px<=tp+1e-10
   hit=np.flatnonzero(stop|take)
   if len(hit):
    j=int(available[hit[0]]);reason='SL' if stop[hit[0]] else 'TP';ms=int(tm[j])
   else:j=int(available[-1]);reason='EOD';ms=int(deadline*1000)
   fi=np.searchsorted(fx['time_msc'],ms,side='right')-1;assert fi>=0
   price=float(exitq[j]);net=cash(t,price,d[j],fx[fi])
   r={'intent':t['intent'],'pair':t['pair'],'rr':rr,'target':tp,'reason':reason,'exit_server_ms':ms,'exit_utc_ms':round(utc_epoch(ms/1000)*1000),'exit_price':price,'net':net,'R':net/t['initial_risk'],'initial_risk':t['initial_risk'],'conversion_age_ms':int(ms-fx['time_msc'][fi]),'exit_quote_age_ms':int(ms-tm[j]),'entry_boundary_hit':bool(len(hit) and ms<(entry+1)*1000),'extended_beyond_original_exit':ms>int(datetime.strptime(t['exit_server'],'%Y.%m.%d %H:%M:%S').replace(tzinfo=UTC).timestamp()*1000)+999}
   results.append(r)
   if rr==2:
    checks.append({'intent':t['intent'],'original_reason':t['reason'],'replay_reason':reason,'original_net':t['net'],'replay_net':net,'original_exit_price':t['exit'],'replay_exit_price':price,'difference':round(net-t['net'],2),'time_difference_sec':ms/1000-datetime.strptime(t['exit_server'],'%Y.%m.%d %H:%M:%S').replace(tzinfo=UTC).timestamp()})
  if (i+1)%20==0:print('Replayed',i+1,'/157 through EOD for five targets',flush=True)
finally:mt.shutdown()
(OUT/'target-trades.json').write_text(json.dumps(results,indent=2));(OUT/'baseline-reconciliation.json').write_text(json.dumps(checks,indent=2))
print('Done; baseline net',round(sum(c['original_net'] for c in checks),2),'replay',round(sum(c['replay_net'] for c in checks),2),'reason mismatches',sum(c['original_reason']!=c['replay_reason'] for c in checks),'boundary hits',sum(r['entry_boundary_hit'] for r in results),'max conversion age',max(r['conversion_age_ms'] for r in results),flush=True)
print('Largest baseline differences',sorted(checks,key=lambda c:abs(c['difference']),reverse=True)[:6],flush=True)
