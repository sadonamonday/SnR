from pathlib import Path
from datetime import datetime,timezone
from collections import defaultdict
import numpy as np,json,gzip,csv,re,hashlib,time
P=Path(__file__).resolve().parent;ROOT=P.parents[1];UTC=timezone.utc
FIELDS=['opportunity_id','pair','direction','confirmation_utc','trend_h4','trend_h1','atr','is_sr','analytical_reason','zone_id','zone_version','zone_lower','zone_upper','zone_created_utc','zone_snapshot_age_H1_bars','prior_completed_visits','prior_bounces','lineage_age_H1_bars','zone_constituents','session','flatten_utc','cutoff_utc','bar_open','bar_high','bar_low','bar_close']
rows=[]
for values in csv.reader((P/'output/full-features.txt').open(encoding='utf-8-sig'),delimiter='\t'):
 assert len(values)==len(FIELDS)
 r=dict(zip(FIELDS,values))
 for k in ['confirmation_utc','trend_h4','trend_h1','is_sr','zone_version','zone_created_utc','zone_snapshot_age_H1_bars','prior_completed_visits','prior_bounces','lineage_age_H1_bars','zone_constituents','flatten_utc','cutoff_utc']:r[k]=int(r[k])
 for k in ['atr','zone_lower','zone_upper','bar_open','bar_high','bar_low','bar_close']:r[k]=float(r[k])
 r['is_sr']=bool(r['is_sr']);r['signal_id']=r['opportunity_id'] if r['is_sr'] else None
 r['trend_h4']={2:'bullish',3:'bearish'}[r['trend_h4']];r['trend_h1']={2:'bullish',3:'bearish'}[r['trend_h1']]
 rows.append(r)
assert len({r['opportunity_id'] for r in rows})==len(rows)
O=[]
for line in (P/'input/profile.txt').read_text().splitlines():
 x=line.split('\t')
 if x[0]=='O':O.append(tuple(map(int,x[1:4])))
def offset(utc):return next(o for a,b,o in O if a<=utc<b)
def to_utc(server):
 matches=[server-o for a,b,o in O if a<=server-o<b];assert len(matches)==1;return matches[0]
log=(ROOT/'results/snapshots/A0-20261206-pre-research/evidence/20261205.log').read_text(encoding='utf-16');log=log[log.rfind('A0 classification='):]
logs=defaultdict(list)
for line in log.splitlines():
 m=re.search(r'(\d{4}\.\d\d\.\d\d \d\d:\d\d:\d\d)   A0 (decision|rejected|admission) (\w+) (.*)',line)
 if not m:continue
 server=int(datetime.strptime(m[1],'%Y.%m.%d %H:%M:%S').replace(tzinfo=UTC).timestamp());utc=to_utc(server)
 if m[2]=='admission':
  intent=re.search(r'intent=([^ ]+)',m[4])[1];confirmation=int(intent.rsplit('-',1)[1]);logs[(m[3],confirmation)].append({'stage':'admission','reason':'EXECUTED_BASELINE','time_utc':utc,'match':'exact_intent'})
 else:
  confirmation=utc-utc%900
  if 0<=utc-confirmation<=60:logs[(m[3],confirmation)].append({'stage':m[2],'reason':m[4].split()[0],'time_utc':utc,'match':'inferred_unique_M15_close_within_60s'})
for r in rows:
 r['baseline_log_records']=logs.get((r['pair'],r['confirmation_utc']),[])
 r['baseline_execution_rejection_reason']=[x['reason'] for x in r['baseline_log_records'] if x['stage']=='rejected' or (x['stage']=='decision' and x['reason']!='OBSERVATION_ACCEPTED')]
 r['baseline_execution_observed']=any(x['reason']=='EXECUTED_BASELINE' for x in r['baseline_log_records'])
 r['research_lineage_lock_policy']='PRE_EXECUTION_NO_FILL_DEPENDENT_LOCKS'

groups=defaultdict(list)
for r in rows:
 server=r['confirmation_utc']+offset(r['confirmation_utc']);groups[(r['pair'],datetime.fromtimestamp(server,UTC).strftime('%Y-%m-%d'))].append(r)
cache=defaultdict(list);newcache=P/'tick-cache';newcache.mkdir(exist_ok=True)
for folder in [ROOT/'results/retrospective/cache',newcache]:
 for path in folder.glob('*.npz'):
  pair,a,b=path.stem.split('-');cache[pair].append((int(a),int(b),path))
fetchlog=[];connected=False;stats={'groups':len(groups),'new_ranges':0,'existing_cache_windows_used':0,'rows':0,'entry_available':0,'sr':sum(r['is_sr'] for r in rows),'invalid_ticks':0};failed_groups=[]
def fetch(pair,a,b):
 global connected
 import MetaTrader5 as mt
 if not connected:
  assert mt.initialize(path=r'C:\Program Files\MetaTrader 5\terminal64.exe',timeout=15000),mt.last_error();connected=True
 assert 1672531200<=a<=b<1735689600,(a,b)
 data=mt.copy_ticks_range(pair,datetime.fromtimestamp(a,UTC),datetime.fromtimestamp(b,UTC),mt.COPY_TICKS_ALL)
 if data is None:raise RuntimeError(str(mt.last_error()))
 path=newcache/f'{pair}-{a}-{b}.npz';np.savez_compressed(path,ticks=data);stats['new_ranges']+=1
 fetchlog.append({'pair':pair,'from_server':a,'to_server':b,'ticks':len(data),'file':str(path.relative_to(P)),'sha256':hashlib.sha256(path.read_bytes()).hexdigest()})
 return data

def quotes(pair,start,end):
 overlaps=sorted([(max(a,start),min(b,end),path) for a,b,path in cache[pair] if a<=end and b>=start]);chunks=[];cursor=start
 for a,b,path in overlaps:
  if a>cursor:chunks.append(fetch(pair,cursor,a))
  if b>cursor or a==start:
   chunks.append(np.load(path)['ticks']);stats['existing_cache_windows_used']+=1
  cursor=max(cursor,b)
 if cursor<end:chunks.append(fetch(pair,cursor,end))
 if not chunks:chunks.append(fetch(pair,start,end))
 data=np.concatenate(chunks);data=data[(data['time_msc']>=start*1000)&(data['time_msc']<=end*1000)]
 data=data[np.argsort(data['time_msc'],kind='stable')]
 # Identical records may occur at cache/request boundaries. Do not collapse different quotes sharing a millisecond.
 if len(data)>1:
  same=np.zeros(len(data),dtype=bool);same[1:]=np.all(np.column_stack([data[name][1:]==data[name][:-1] for name in data.dtype.names]),axis=1);data=data[~same]
 stats['invalid_ticks']+=int(np.sum((data['bid']<=0)|(data['ask']<data['bid'])))
 return data[(data['bid']>0)&(data['ask']>=data['bid'])]

def attach(r,data):
 off=offset(r['confirmation_utc']);close_ms=(r['confirmation_utc']+off)*1000;end_ms=(r['flatten_utc']+off)*1000;cut_ms=(r['cutoff_utc']+off)*1000
 times=data['time_msc'];j=int(np.searchsorted(times,close_ms,side='right'));r['equal_timestamp_tick_present']=bool(np.any(times==close_ms));r['returns']={}
 if j>=len(data) or times[j]>close_ms+60000:
  r['entry_status']='NO_POST_CLOSE_QUOTE_WITHIN_60S';return
 if times[j]>=cut_ms:r['entry_status']='ENTRY_CUTOFF';return
 q=data[j];entry_ms=int(q['time_msc']);r.update(entry_status='OK',entry_quote_utc_ms=entry_ms-off*1000,entry_bid=float(q['bid']),entry_ask=float(q['ask']),entry_spread=float(q['ask']-q['bid']),entry_wait_ms=entry_ms-close_ms,remaining_seconds=(end_ms-entry_ms)/1000)
 stats['entry_available']+=1
 direction=1 if r['direction']=='buy' else -1;entry_mid=(q['bid']+q['ask'])/2
 for label,hours in [('1h',1),('2h',2),('4h',4),('EOD',None)]:
  target=end_ms if hours is None else entry_ms+hours*3600000
  out={'endpoint_utc_ms':target-off*1000};r['returns'][label]=out
  if target>end_ms:out['status']='HORIZON_EXCEEDS_TRADING_DAY';continue
  k=int(np.searchsorted(times,target,side='right'))-1
  if k<j:out['status']='NO_EXIT_QUOTE';continue
  age=int(target-times[k]);out['exit_quote_age_ms']=age
  if age>5000:out['status']='STALE_EXIT_QUOTE';continue
  x=data[k];gross=float(direction*((x['bid']+x['ask'])/2-entry_mid)/r['atr']);net=float((x['bid']-q['ask'] if direction==1 else q['bid']-x['ask'])/r['atr'])
  assert abs((gross-net)-((q['ask']-q['bid'])+(x['ask']-x['bid']))/(2*r['atr']))<1e-8
  gaps=np.diff(times[j:k+1]);maxgap=int(gaps.max()) if len(gaps) else 0
  out.update(status='OK',exit_quote_utc_ms=int(times[k])-off*1000,exit_bid=float(x['bid']),exit_ask=float(x['ask']),gross_mid_ATR=gross,net_executable_ATR=net,interior_max_tick_gap_ms=maxgap,interior_silence_gt60s=maxgap>60000)

outrows=[];started=time.time()
try:
 for n,((pair,day),observations) in enumerate(sorted(groups.items())):
  # Completed groups survive interrupted runs without reading their tick ranges again.
  daypath=P/'output/day-results'/f'{pair}-{day}.json.gz';daypath.parent.mkdir(exist_ok=True)
  if daypath.exists():
   completed=json.load(gzip.open(daypath,'rt'));outrows.extend(completed);continue
  start=min(r['confirmation_utc']+offset(r['confirmation_utc']) for r in observations)-5
  end=max(r['flatten_utc']+offset(r['flatten_utc']) for r in observations)
  try:
   data=quotes(pair,start,end)
   for r in observations:attach(r,data)
  except Exception as ex:
   # Keep the grid; absent data is not evidence against the signal.
   failed_groups.append({'pair':pair,'day':day,'error':str(ex)})
   for r in observations:r.update(entry_status='PRICE_DATA_UNAVAILABLE',returns={})
  with gzip.open(daypath,'wt') as f:json.dump(observations,f)
  outrows.extend(observations);stats['rows']+=len(observations)
  if (n+1)%50==0:
   print('Groups',n+1,'/',len(groups),'rows',len(outrows),'failures',len(failed_groups),'elapsed_s',round(time.time()-started),flush=True)
   (P/'output/quote-progress.json').write_text(json.dumps(stats,indent=2));(P/'output/fetch-manifest.json').write_text(json.dumps(fetchlog,indent=2))
finally:
 if connected:
  import MetaTrader5 as mt
  mt.shutdown()
(P/'output/failed-price-groups.json').write_text(json.dumps(failed_groups,indent=2));(P/'output/fetch-manifest.json').write_text(json.dumps(fetchlog,indent=2))
# Descriptive overlap flags are attached only after features and outcomes are frozen.
import heapq
for pair in sorted({r['pair'] for r in outrows}):
 pr=sorted([r for r in outrows if r['pair']==pair and r['entry_status']=='OK'],key=lambda r:r['entry_quote_utc_ms'])
 for horizon in ['1h','2h','4h','EOD']:
  grid_heap=[];sr_heap=[]
  for r in pr:
   out=r['returns'][horizon]
   if out['status']!='OK':continue
   now=r['entry_quote_utc_ms']
   for heap in [grid_heap,sr_heap]:
    while heap and heap[0]<=now:heapq.heappop(heap)
   out['overlapping_prior_grid_observations_same_pair']=len(grid_heap);out['overlapping_prior_SR_observations_same_pair']=len(sr_heap)
   heapq.heappush(grid_heap,out['endpoint_utc_ms'])
   if r['is_sr']:heapq.heappush(sr_heap,out['endpoint_utc_ms'])
outrows.sort(key=lambda r:(r['confirmation_utc'],r['pair']))
assert len(outrows)==len(rows) and len({r['opportunity_id'] for r in outrows})==len(rows)
for filename,selected in [('opportunity-grid.jsonl.gz',outrows),('sr-events.jsonl.gz',[r for r in outrows if r['is_sr']])]:
 with gzip.open(P/filename,'wt',encoding='utf-8') as f:
  for r in selected:f.write(json.dumps(r,separators=(',',':'))+'\n')
print('COMPLETE',len(outrows),'grid',sum(r['is_sr'] for r in outrows),'SR','failures',len(failed_groups),flush=True)
