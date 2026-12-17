from pathlib import Path
from datetime import datetime,timezone
from zoneinfo import ZoneInfo
from collections import defaultdict,Counter
import json,re
ROOT=Path('.');OUT=ROOT/'results/statistical-assessment';BASE=ROOT/'results/snapshots/A0-20261206-pre-research';UTC=timezone.utc;NY=ZoneInfo('America/New_York')
log=(BASE/'evidence/20261205.log').read_text(encoding='utf-16');log=log[log.rfind('A0 classification='):]
rows=[]
for line in log.splitlines():
 m=re.search(r'(\d{4}\.\d\d\.\d\d \d\d:\d\d:\d\d)   A0 decision (\w+) (\w+)',line)
 if m and m[3]!='SESSION_CLOSED':rows.append((int(datetime.strptime(m[1],'%Y.%m.%d %H:%M:%S').replace(tzinfo=UTC).timestamp()),m[2],m[3]))
intervals=defaultdict(list)
for p in (ROOT/'results/retrospective/cache').glob('*.npz'):
 symbol,a,b=p.stem.split('-');intervals[symbol].append((int(a),int(b)))
for symbol in intervals:
 merged=[]
 for a,b in sorted(intervals[symbol]):
  if merged and a<=merged[-1][1]:merged[-1]=(merged[-1][0],max(b,merged[-1][1]))
  else:merged.append((a,b))
 intervals[symbol]=merged
O=[];W={}
for line in (BASE/'configuration/SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv').read_text().splitlines():
 x=line.split('\t')
 if x[0]=='O':O.append(tuple(map(int,x[1:4])))
 if x[0]=='W':W[(x[1],int(x[2]))]=int(x[4])
def utc(server):
 values=[server-o for a,b,o in O if a<=server-o<b];assert len(values)==1;return values[0]
def server(utc):return utc+next(o for a,b,o in O if a<=utc<b)
coverage=Counter()
for stamp,pair,reason in rows:
 u=utc(stamp);d=datetime.fromtimestamp(u,UTC).astimezone(NY).date();civil=int(datetime(d.year,d.month,d.day,tzinfo=UTC).timestamp());end=W[(pair,civil)]
 regular=int(datetime(d.year,d.month,d.day,16,45,tzinfo=NY).timestamp());flat=min(regular,end-900)
 for name,target in [('1h',stamp+3600),('2h',stamp+7200),('4h',stamp+14400),('EOD',server(flat))]:
  if any(a<=stamp and b>=target for a,b in intervals[pair]):coverage[name]+=1
result={'eligible_decision_rows':len(rows),'reasons':dict(Counter(r[2] for r in rows)),'submission_rejections':dict(Counter(re.findall(r'A0 rejected \w+ ([A-Z_]+)',log))),'potential_cached_window_coverage_from_LOGGED_DECISION_time':dict(coverage),'coverage_warning':'Requested cache-window overlap only; not validated tick completeness or exact signal/entry matching. No forward returns computed. All horizons use 2023–2024 cached files.'}
(OUT/'event-study-evidence.json').write_text(json.dumps(result,indent=2));print(json.dumps(result,indent=2))
