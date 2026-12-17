from pathlib import Path
from datetime import datetime,timezone
from collections import Counter
import json,statistics
ROOT=Path(__file__).resolve().parents[2];OUT=ROOT/'results/retrospective';UTC=timezone.utc
original=json.loads((ROOT/'results/session-analysis/trades.json').read_text());replays=json.loads((OUT/'target-trades.json').read_text())
source={t['intent']:t for t in original}
def original_rows(trades):
 return [dict(intent=t['intent'],net=t['net'],R=t['realised_R'],exit_utc_ms=int(datetime.fromisoformat(t['exit_utc']).timestamp()*1000),reason=t['reason']) for t in trades]
def metrics(rows,start=100000):
 rows=sorted(rows,key=lambda r:(r['exit_utc_ms'],int(source[r['intent']]['entry_order'])))
 balance=peak=start;dd=ddpct=0
 for r in rows:
  balance+=r['net'];peak=max(peak,balance);dd=max(dd,peak-balance);ddpct=max(ddpct,100*(peak-balance)/peak)
 win=sum(max(r['net'],0) for r in rows);loss=-sum(min(r['net'],0) for r in rows);n=len(rows)
 return {'n':n,'net':round(sum(r['net'] for r in rows),2),'pf':win/loss if loss else None,'win_pct':100*sum(r['net']>0 for r in rows)/n if n else None,'expectancy_R':statistics.mean(r['R'] for r in rows) if n else None,'dd_ZAR':round(dd,2),'dd_pct':ddpct,'exits':dict(Counter(r['reason'] for r in rows))}
def experiment(label,rows,kind):
 d={'experiment':label,'type':kind,**metrics(rows),'years':{}}
 balance=100000
 for year in [2023,2024]:
  ys=[r for r in rows if datetime.fromtimestamp(r['exit_utc_ms']/1000,UTC).year==year]
  d['years'][year]=metrics(ys,balance);d['years'][year]['return_pct']=100*sum(r['net'] for r in ys)/balance;balance+=sum(r['net'] for r in ys)
 return d
experiments=[experiment('Recorded A0',original_rows(original),'recorded')]
filters={
 'London including overlap':lambda t:t['session'] in ['London-only','Overlap'],
 'New York including overlap':lambda t:t['session'] in ['NY-only','Overlap'],
 'London-only':lambda t:t['session']=='London-only',
 'New York-only':lambda t:t['session']=='NY-only',
 'Overlap-only':lambda t:t['session']=='Overlap'}
for name,predicate in filters.items():experiments.append(experiment(name,original_rows([t for t in original if predicate(t)]),'subset'))
for hour in [12,13,14,15,16]:experiments.append(experiment(f'NY cutoff {hour}:00',original_rows([t for t in original if t['entry_hour_NY']<hour]),'subset'))
for rr in [1,1.5,2,2.5,3]:experiments.append(experiment(f'Target {rr}R',[r for r in replays if r['rr']==rr],'replay'))
(OUT/'experiments.json').write_text(json.dumps(experiments,indent=2))
for e in experiments:
 print(e['experiment'],e['n'],e['net'],'PF',round(e['pf'],3),'win',round(e['win_pct'],2),'R',round(e['expectancy_R'],4),'DD',round(e['dd_pct'],2),'2023',e['years'][2023]['n'],e['years'][2023]['net'],'2024',e['years'][2024]['n'],e['years'][2024]['net'])
for rr in [1,1.5,2,2.5,3]:
 rows=[r for r in replays if r['rr']==rr];print('RR',rr,'extensions',sum(r['extended_beyond_original_exit'] for r in rows),'exits',dict(Counter(r['reason'] for r in rows)))
