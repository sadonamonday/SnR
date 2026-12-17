from pathlib import Path
from datetime import datetime,timezone
import json,hashlib
import numpy as np
import MetaTrader5 as mt
P=Path(__file__).resolve().parent;ROOT=P.parents[1];UTC=timezone.utc
PAIRS=['EURUSD','GBPUSD','USDJPY','USDCHF','USDCAD','AUDUSD','NZDUSD'];O=[];plans={}
for line in (P/'input/profile.txt').read_text().splitlines():
 x=line.split('\t')
 if x[0]=='O':O.append(tuple(map(int,x[1:4])))
 if x[0]=='B':
  key=(x[1],int(x[2]));plans.setdefault(key,[]).extend(int(x[3])+int(x[2])*i for i in range(int(x[4])))
def toutc(stamp):
 a=[stamp-o for f,u,o in O if f<=stamp-o<u];assert len(a)==1,(stamp,a);return a[0]
START=1672531200;END=1735689600
connected=any(not (P/'input'/f'{pair}-{sec}.npz').exists() for pair in PAIRS for sec in [900,3600,14400])
if connected: assert mt.initialize(path=r'C:\Program Files\MetaTrader 5\terminal64.exe',timeout=15000),mt.last_error()
coverage={};info=[]
try:
 for pair in PAIRS:
  series={}
  for sec,tf in [(900,mt.TIMEFRAME_M15),(3600,mt.TIMEFRAME_H1),(14400,mt.TIMEFRAME_H4)]:
   path=P/'input'/f'{pair}-{sec}.npz'
   if path.exists():bars=np.load(path)['bars']
   else:
    bars=mt.copy_rates_range(pair,tf,datetime(2023,1,1,2,tzinfo=UTC),datetime(2024,12,31,23,59,59,tzinfo=UTC))
    assert bars is not None and len(bars),(pair,sec,mt.last_error());np.savez_compressed(path,bars=bars)
   utcs=np.array([toutc(int(t)) for t in bars['time']]);mask=(utcs>=START)&(utcs+sec<=END);bars=bars[mask];utcs=utcs[mask]
   assert np.all(np.diff(utcs)>=sec)
   expected=np.array([t for t in plans[pair,sec] if START<=t and t+sec<=END])
   assert np.array_equal(utcs,expected),(pair,sec,'profile schedule differs',len(utcs),len(expected),set(utcs)^set(expected))
   series[sec]=(bars,utcs)
  common=set(series[900][1])&set(series[3600][1])&set(series[14400][1]);origin=min(t for t in common if np.any(series[900][1]==t-900))
  previous=float(series[900][0][np.flatnonzero(series[900][1]==origin-900)[0]]['close']);info.append(f'{pair}\t{origin}\t{previous:.10f}')
  coverage[pair]={'origin_utc':int(origin),'predecessor_close':previous,'frames':{}}
  for sec,(bars,utcs) in series.items():
   mask=utcs>=origin;bars=bars[mask];utcs=utcs[mask];lines=[]
   for i,(r,u) in enumerate(zip(bars,utcs)):
    gap=int(i>0 and int(u)!=int(utcs[i-1])+sec)
    lines.append(f"{u}\t{r['time']}\t{r['open']:.10f}\t{r['high']:.10f}\t{r['low']:.10f}\t{r['close']:.10f}\t{r['tick_volume']}\t{r['spread']}\t{r['real_volume']}\t{gap}")
   (P/'input'/f'{pair}-{sec}.txt').write_text('\n'.join(lines)+'\n')
   coverage[pair]['frames'][sec]={'count':len(bars),'first_open_utc':int(utcs[0]),'last_close_utc':int(utcs[-1]+sec)}
  print(pair,'validated all three schedules; origin',datetime.fromtimestamp(origin,UTC).isoformat(),flush=True)
finally:
 if connected:mt.shutdown()
(P/'input/pairs.txt').write_text('\n'.join(info)+'\n');(P/'bar-coverage.json').write_text(json.dumps(coverage,indent=2))
print('READY',flush=True)
