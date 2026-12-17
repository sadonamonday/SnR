import MetaTrader5 as mt
from datetime import datetime,timezone,timedelta
from zoneinfo import ZoneInfo
from pathlib import Path
import json
root=Path(__file__).parent
assert mt.initialize(),mt.last_error()
utc=timezone.utc; ny=ZoneInfo('America/New_York'); uk=ZoneInfo('Europe/London')
start=datetime(2022,10,3,tzinfo=utc); end=datetime(2025,1,1,tzinfo=utc)
def broker_offset(t): return int(t.astimezone(ny).utcoffset().total_seconds())+7*3600
def to_utc(n):
 t=datetime.fromtimestamp(int(n),utc)
 return int(n)-broker_offset(t)
rows=[]; intervals=[]; last=None
t=datetime(2022,9,1,tzinfo=utc)
while t<end+timedelta(days=1):
 state=(broker_offset(t),int(t.astimezone(uk).utcoffset().total_seconds()),int(t.astimezone(ny).utcoffset().total_seconds()))
 if state!=last:
  if intervals: intervals[-1][1]=int(t.timestamp())
  intervals.append([int(t.timestamp()),int((end+timedelta(days=1)).timestamp()),*state]);last=state
 t+=timedelta(hours=1)
rows+=['O\t'+'\t'.join(map(str,x)) for x in intervals]
coverage={}
for pair in ['EURUSD','GBPUSD','USDJPY','USDCHF','USDCAD','AUDUSD','NZDUSD']:
 mt.symbol_select(pair,True)
 rows.append(f'P\t{pair}\t{pair}\t0\t0')
 coverage[pair]={}
 for frame,seconds in [(mt.TIMEFRAME_M15,900),(mt.TIMEFRAME_H1,3600),(mt.TIMEFRAME_H4,14400)]:
  rates=mt.copy_rates_range(pair,frame,start,end-timedelta(seconds=1))
  if rates is None or len(rates)==0: raise RuntimeError((pair,seconds,mt.last_error()))
  times=[to_utc(x) for x in rates['time']]
  coverage[pair][seconds]={'count':len(times),'first':times[0],'last':times[-1]}
  run=times[0];count=1;prior=run
  for stamp in times[1:]:
   if stamp==prior+seconds:count+=1
   else:
    rows.append(f'B\t{pair}\t{seconds}\t{run}\t{count}');run=stamp;count=1
   prior=stamp
  rows.append(f'B\t{pair}\t{seconds}\t{run}\t{count}')
 # Diagnostic weekday session assumptions, not claimed historical broker schedule.
 t=start-timedelta(days=1)
 while t<end:
  date=t.replace(hour=0,minute=0,second=0)
  civil=int(date.timestamp())
  if date.weekday()<5:
   opening=int(date.replace(tzinfo=ny).astimezone(utc).timestamp())
   close=int((date.replace(tzinfo=ny)+timedelta(hours=17)).astimezone(utc).timestamp())
   rows.append(f'W\t{pair}\t{civil}\t{opening}\t{close}\t0')
  else: rows.append(f'W\t{pair}\t{civil}\t0\t0\t0')
  t+=timedelta(days=1)
(root/'coverage.json').write_text(json.dumps(coverage,indent=2))
(root/'SnR_XM_ZAR.tsv').write_text('\n'.join(rows)+'\n')
print(json.dumps(coverage,indent=2))
mt.shutdown()
