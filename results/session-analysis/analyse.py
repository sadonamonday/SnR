from pathlib import Path
from html.parser import HTMLParser
from datetime import datetime,timezone
from zoneinfo import ZoneInfo
from collections import Counter,defaultdict
import json,re,statistics,hashlib
ROOT=Path(__file__).resolve().parents[2]
BASE=ROOT/'results/snapshots/A0-20261206-pre-research'
OUT=ROOT/'results/session-analysis'
UTC=timezone.utc; NY=ZoneInfo('America/New_York'); LON=ZoneInfo('Europe/London')
class Parser(HTMLParser):
 def __init__(self):super().__init__();self.rows=[];self.row=[];self.cell=None
 def handle_starttag(self,t,a):
  if t=='tr':self.row=[]
  if t in ('td','th'):self.cell=''
 def handle_data(self,s):
  if self.cell is not None:self.cell+=s
 def handle_endtag(self,t):
  if t in ('td','th') and self.cell is not None:self.row.append(self.cell.strip());self.cell=None
  if t=='tr' and self.row:self.rows.append(self.row)
def money(s):return float(s.replace(' ',''))
def stamp(s):return datetime.strptime(s,'%Y.%m.%d %H:%M:%S').replace(tzinfo=UTC).timestamp()
offsets=[]
for line in (BASE/'configuration/SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv').read_text().splitlines():
 x=line.split('\t')
 if x[0]=='O':offsets.append(tuple(map(int,x[1:4])))
def utc(server):
 wall=stamp(server);found=[wall-off for a,b,off in offsets if a<=wall-off<b]
 assert len(found)==1,(server,found)
 return datetime.fromtimestamp(found[0],UTC)
def session(t):
 london=t.astimezone(LON);ny=t.astimezone(NY)
 l=london.weekday()<5 and 8<=london.hour<17
 n=ny.weekday()<5 and 8<=ny.hour<16
 return 'Overlap' if l and n else 'London-only' if l else 'NY-only' if n else 'Outside'
p=Parser();p.feed((BASE/'evidence/ReportTester-169371460.html').read_text(encoding='utf-16'))
oi=p.rows.index(['Orders']);di=p.rows.index(['Deals'])
orders={r[1]:r for r in p.rows[oi+2:di] if len(r)==11}
active={};trades=[]
for r in p.rows[di+2:]:
 if len(r)!=13 or r[4] not in ('in','out'):continue
 symbol=r[2]
 if r[4]=='in':
  assert symbol not in active
  o=orders[r[7]]
  active[symbol]={'pair':symbol,'entry_server':r[0],'entry_utc':utc(r[0]).isoformat(),'side':r[3],'entry':float(r[6]),'sl':float(o[6]),'tp':float(o[7]),'volume':float(r[5]),'entry_order':r[7],'entry_cost':money(r[8])+money(r[9])+money(r[10])}
 else:
  t=active.pop(symbol);assert float(r[5])==t['volume']
  t.update(exit_server=r[0],exit_utc=utc(r[0]).isoformat(),exit=float(r[6]),net=round(t['entry_cost']+sum(money(r[i]) for i in [8,9,10]),2))
  trades.append(t)
assert not active and len(trades)==157
log=(BASE/'evidence/20261205.log').read_text(encoding='utf-16');log=log[log.rfind('A0 classification='):]
closed={};adm={};decisions=[];rejects=[]
for line in log.splitlines():
 m=re.search(r'(\d{4}\.\d\d\.\d\d \d\d:\d\d:\d\d)   A0 (.*)',line)
 if not m:continue
 server,body=m.groups()
 if body.startswith('closed '):
  x=dict(re.findall(r'(\w+)=([^ ]+)',body));x['flatten']=re.search(r'flatten_utc=(.{16})',body)[1];closed[(body.split()[1],server)]=x
 if body.startswith('admission '):adm[(body.split()[1],server)]=dict(re.findall(r'(\w+)=([^ ]+)',body))
 if body.startswith('decision '):
  _,pair,reason=body.split();decisions.append({'server':server,'pair':pair,'reason':reason,'session':session(utc(server))})
 if body.startswith('rejected '):
  _,pair,reason=body.split();rejects.append({'server':server,'pair':pair,'reason':reason,'session':session(utc(server))})
assert len(closed)==157
for t in trades:
 c=closed[(t['pair'],t['exit_server'])];a=adm[(t['pair'],t['entry_server'])]
 assert abs(float(c['net_ZAR'])-t['net'])<.011
 t.update(reason=c['reason'],initial_risk=float(c['planned_risk']),realised_R=float(c['net_R']),intent=c['intent'])
 entry=datetime.fromisoformat(t['entry_utc']);end=datetime.fromisoformat(t['exit_utc'])
 flatten=datetime.strptime(c['flatten'],'%Y.%m.%d %H:%M').replace(tzinfo=UTC)
 t.update(session=session(entry),entry_hour_NY=entry.astimezone(NY).hour,entry_hour_London=entry.astimezone(LON).hour,remaining_hours=(flatten-entry).total_seconds()/3600,held_hours=(end-entry).total_seconds()/3600,price_R=abs(t['entry']-t['sl']))
 t['remaining_bin']= '<1h' if t['remaining_hours']<1 else '1–2h' if t['remaining_hours']<2 else '2–4h' if t['remaining_hours']<4 else '4–6h' if t['remaining_hours']<6 else '6h+'
assert round(sum(t['net'] for t in trades),2)==6153.28

def stats(ts):
 gains=sum(max(t['net'],0) for t in ts);loss=-sum(min(t['net'],0) for t in ts);n=len(ts)
 return dict(n=n,net=round(sum(t['net'] for t in ts),2),pf=round(gains/loss,3) if loss else None,win_pct=round(100*sum(t['net']>0 for t in ts)/n,2),expectancy=round(sum(t['net'] for t in ts)/n,2),mean_R=round(statistics.mean(t['realised_R'] for t in ts),4),mean_remaining_h=round(statistics.mean(t['remaining_hours'] for t in ts),2),eod=sum(t['reason']=='EOD' for t in ts))
def grouped(key):
 g=defaultdict(list)
 for t in trades:g[str(key(t))].append(t)
 return {k:stats(v) for k,v in sorted(g.items())}
summary={'overall':stats(trades),'exit_counts':dict(Counter(t['reason'] for t in trades)),'sessions':grouped(lambda t:t['session']),'hours_NY':grouped(lambda t:t['entry_hour_NY']),'hours_London':grouped(lambda t:t['entry_hour_London']),'pair_sessions':grouped(lambda t:t['pair']+' / '+t['session']),'remaining':grouped(lambda t:t['remaining_bin'])}
summary['rejections']={}
for s in ['London-only','Overlap','NY-only','Outside']:
 ds=[d for d in decisions if d['session']==s and d['reason']!='SESSION_CLOSED'];n=len(ds)
 counts=Counter(d['reason'] for d in ds);sp=sum(r['session']==s and r['reason']=='SPREAD_LIMIT' for r in rejects)
 summary['rejections'][s]={'eligible_decisions':n,'decision_reasons':dict(counts),'spread_rejections':sp,'quote_order_rate_pct':round(100*counts['QUOTE_ORDER_UNKNOWN']/n,2) if n else None,'spread_rate_pct':round(100*sp/n,2) if n else None,'spread_per_accepted_pct':round(100*sp/counts['OBSERVATION_ACCEPTED'],2) if counts['OBSERVATION_ACCEPTED'] else None}
(OUT/'trades.json').write_text(json.dumps(trades,indent=2));(OUT/'summary.json').write_text(json.dumps(summary,indent=2))
print(json.dumps(summary,indent=2))
