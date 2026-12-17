from pathlib import Path
from datetime import datetime,timezone
import MetaTrader5 as mt
import numpy as np
import json,hashlib,time
OUT=Path(__file__).resolve().parent
trades=json.loads((OUT/'trades.json').read_text())
assert mt.initialize(path=r'C:\Program Files\MetaTrader 5\terminal64.exe',timeout=15000),mt.last_error()
results=[]
try:
 for i,t in enumerate(trades):
  # Probed broker API: epoch fields encode server-wall time, matching report fills.
  a=datetime.strptime(t['entry_server'],'%Y.%m.%d %H:%M:%S').replace(tzinfo=timezone.utc)
  b=datetime.strptime(t['exit_server'],'%Y.%m.%d %H:%M:%S').replace(tzinfo=timezone.utc)
  ams=int(a.timestamp()*1000);bms=int(b.timestamp()*1000)
  data=mt.copy_ticks_range(t['pair'],datetime.fromtimestamp(a.timestamp()-2,timezone.utc),datetime.fromtimestamp(b.timestamp()+1,timezone.utc),mt.COPY_TICKS_ALL)
  r={'intent':t['intent'],'pair':t['pair'],'entry_server':t['entry_server']}
  if data is None or not len(data):
   r['error']=str(mt.last_error());results.append(r);continue
  r['ticks_sha256']=hashlib.sha256(data.tobytes()).hexdigest()
  r['tick_count']=len(data);r['invalid_quotes']=int(((data['bid']<=0)|(data['ask']<data['bid'])).sum())
  data=data[(data['bid']>0)&(data['ask']>=data['bid'])]
  tm=data['time_msc'];prices=data['bid'] if t['side']=='buy' else data['ask']
  entryquotes=data['ask'] if t['side']=='buy' else data['bid']
  r['entry_quote_match']=bool(np.any((tm>=ams)&(tm<ams+1000)&np.isclose(entryquotes,t['entry'],rtol=0,atol=1e-8)))
  r['exit_quote_match']=bool(np.any((tm>=bms-2000)&(tm<bms+1000)&np.isclose(prices,t['exit'],rtol=0,atol=1e-8)))
  interior=(tm>=ams+1000)&(tm<bms)
  full=(tm>=ams)&(tm<bms+1000)
  if not np.any(interior) or not np.any(full):r['error']='no interior ticks';results.append(r);continue
  direction=1 if t['side']=='buy' else -1
  excursions=direction*(prices-t['entry'])/t['price_R']
  exit_r=direction*(t['exit']-t['entry'])/t['price_R']
  r['mfe_lower_R']=float(max(0,excursions[interior].max(),exit_r))
  r['mfe_upper_R']=float(max(r['mfe_lower_R'],excursions[full].max()))
  r['mae_lower_R']=float(max(0,-excursions[interior].min(),-exit_r))
  r['mae_upper_R']=float(max(r['mae_lower_R'],-excursions[full].min()))
  f=tm[full];r['first_tick_delay_ms']=int(f[0]-ams);r['last_tick_to_exit_ms']=int(bms-f[-1]);r['max_gap_ms']=int(np.diff(f).max()) if len(f)>1 else 0
  results.append(r)
  (OUT/'excursions.json').write_text(json.dumps(results,indent=2))
  if (i+1)%20==0:print('Read',i+1,'/',len(trades),'trade windows',flush=True)
finally:mt.shutdown()
(OUT/'excursions.json').write_text(json.dumps(results,indent=2))
print('Done',len(results),'unavailable',sum('error' in r for r in results),'entry matches',sum(r.get('entry_quote_match',False) for r in results),'exit matches',sum(r.get('exit_quote_match',False) for r in results),flush=True)
