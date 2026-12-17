from pathlib import Path
from datetime import datetime,timezone
from collections import Counter
import json,statistics,hashlib
ROOT=Path(__file__).resolve().parents[2];OUT=ROOT/'results/combined-screen';UTC=timezone.utc
paths=[ROOT/'results/session-analysis/trades.json',ROOT/'results/retrospective/target-trades.json',ROOT/'results/retrospective/experiments.json']
trades=json.loads(paths[0].read_text());replays=json.loads(paths[1].read_text());source={t['intent']:t for t in trades}
def period(r,fmt):return datetime.fromtimestamp(r['exit_utc_ms']/1000,UTC).strftime(fmt)
def metrics(rows,start=100000):
 rows=sorted(rows,key=lambda r:(r['exit_utc_ms'],int(source[r['intent']]['entry_order'])))
 cents=[round(r['net']*100) for r in rows];bal=peak=round(start*100);dd=ddpct=0;streak=maxstreak=0
 for c in cents:
  bal+=c;peak=max(peak,bal);dd=max(dd,peak-bal);ddpct=max(ddpct,100*(peak-bal)/peak)
  streak=streak+1 if c<0 else 0;maxstreak=max(maxstreak,streak)
 gain=sum(max(c,0) for c in cents);loss=-sum(min(c,0) for c in cents);net=sum(cents)/100;n=len(rows)
 return {'n':n,'net':net,'pf':gain/loss if loss else None,'win_pct':100*sum(c>0 for c in cents)/n if n else None,'expectancy_R':statistics.mean(r['R'] for r in rows) if n else None,'dd_ZAR':dd/100,'dd_pct':ddpct,'recovery':sum(cents)/dd if dd else None,'max_consecutive_losses':maxstreak}
def build(name,label,rows):
 d={'name':name,'label':label,**metrics(rows),'annual':{},'monthly':{},'pairs':{}}
 balance=100000
 for year in ['2023','2024']:
  a=[r for r in rows if period(r,'%Y')==year];d['annual'][year]=metrics(a,balance);balance+=d['annual'][year]['net']
 balance=100000
 for year in [2023,2024]:
  for month in range(1,13):
   key=f'{year}-{month:02}';a=[r for r in rows if period(r,'%Y-%m')==key]
   d['monthly'][key]=metrics(a,balance);balance+=d['monthly'][key]['net']
 for pair in ['EURUSD','GBPUSD','USDJPY','USDCHF','USDCAD','AUDUSD','NZDUSD']:
  a=[r for r in rows if source[r['intent']]['pair']==pair];d['pairs'][pair]=metrics(a)
 best=max(d['pairs'],key=lambda k:d['pairs'][k]['net']);bestnet=d['pairs'][best]['net'];positive=sum(max(v['net'],0) for v in d['pairs'].values())
 d['concentration']={'top_pair':best,'top_pair_net':bestnet,'share_of_total_net_pct':100*bestnet/d['net'] if d['net'] else None,'share_of_positive_pair_net_pct':100*bestnet/positive if positive else None,'net_excluding_top_pair':round(d['net']-bestnet,2)}
 d['positive_months']=sum(v['net']>0 for v in d['monthly'].values());d['negative_months']=sum(v['net']<0 for v in d['monthly'].values());d['inactive_months']=sum(v['n']==0 for v in d['monthly'].values())
 assert round(sum(v['net'] for v in d['annual'].values()),2)==d['net'];assert round(sum(v['net'] for v in d['monthly'].values()),2)==d['net'];assert round(sum(v['net'] for v in d['pairs'].values()),2)==d['net']
 return d
original=[dict(intent=t['intent'],net=t['net'],R=t['realised_R'],exit_utc_ms=int(datetime.fromisoformat(t['exit_utc']).timestamp()*1000)) for t in trades]
configs=[('C1','2.5R; NY cutoff 13:00',2.5,lambda t:t['entry_hour_NY']<13),('C2','3R; NY cutoff 13:00',3,lambda t:t['entry_hour_NY']<13),('C3','2.5R; London-only',2.5,lambda t:t['session']=='London-only'),('C4','3R; London-only',3,lambda t:t['session']=='London-only'),('C5','3R; London including overlap',3,lambda t:t['session'] in ['London-only','Overlap']),('C6','1R; NY cutoff 13:00',1,lambda t:t['entry_hour_NY']<13)]
results=[build('A0','Recorded original A0',original),build('2R replay','Replayed fixed-trade 2R control',[r for r in replays if r['rr']==2])]
for name,label,rr,pred in configs:results.append(build(name,label,[r for r in replays if r['rr']==rr and pred(source[r['intent']])]))
(OUT/'results.json').write_text(json.dumps(results,indent=2))
(OUT/'input-hashes.json').write_text(json.dumps({str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in paths},indent=2))
for d in results:
 print(d['name'],d['n'],d['net'],'PF',round(d['pf'],3),'win',round(d['win_pct'],2),'R',round(d['expectancy_R'],4),'DD',d['dd_ZAR'],round(d['dd_pct'],2),'recovery',round(d['recovery'],3),'streak',d['max_consecutive_losses'],'annual',[(y,v['n'],v['net'],round(v['pf'],2)) for y,v in d['annual'].items()],'months +/-/inactive',d['positive_months'],d['negative_months'],d['inactive_months'],'top',d['concentration'])
print('MONTHLY')
for month in results[0]['monthly']:print(month,*[d['monthly'][month]['net'] for d in results])
print('PAIRS')
for pair in results[0]['pairs']:print(pair,*[d['pairs'][pair]['net'] for d in results])
