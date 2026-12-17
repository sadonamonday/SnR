"""Build a predefined provisional calendar offline; never query ticks or rates."""
from pathlib import Path
from datetime import datetime,date,timedelta,timezone
from zoneinfo import ZoneInfo
import calendar,json,hashlib
root=Path(__file__).resolve().parent
utc=timezone.utc; ny=ZoneInfo('America/New_York'); uk=ZoneInfo('Europe/London'); broker=ZoneInfo('Europe/Nicosia')
source=root.parent/'baseline/SnR_XM_ZAR.tsv'
old=source.read_text().splitlines()
pairs=['EURUSD','GBPUSD','USDJPY','USDCHF','USDCAD','AUDUSD','NZDUSD']
def stamp(t):return int(t.timestamp())
def offsets(t):return tuple(int(t.astimezone(z).utcoffset().total_seconds()) for z in (broker,uk,ny))
start=datetime(2022,9,1,tzinfo=utc); end=datetime(2025,1,2,tzinfo=utc)
intervals=[];t=start
while t<end:
 state=offsets(t)
 if not intervals or state!=tuple(intervals[-1][2:]):
  if intervals:intervals[-1][1]=stamp(t)
  intervals.append([stamp(t),stamp(end),*state])
 t+=timedelta(hours=1)
# Independently defined holiday exclusion policy: identical for all seven pairs.
excluded={}
def exclude(d,why):excluded.setdefault(d.isoformat(),[]).append(why)
def fixed(y,m,d,label):
 x=date(y,m,d);exclude(x,label)
 if x.weekday()==5:exclude(x-timedelta(days=1),label+' observed buffer')
 if x.weekday()==6:exclude(x+timedelta(days=1),label+' observed buffer')
def nth(y,m,w,n):
 days=[date(y,m,d) for d in range(1,calendar.monthrange(y,m)[1]+1) if date(y,m,d).weekday()==w]
 return days[n-1] if n>0 else days[-1]
for y in (2022,2023,2024):
 for m,d,label in [(1,1,'New Year'),(1,26,'Australia Day'),(2,6,'Waitangi'),(4,25,'ANZAC'),(6,19,'Juneteenth'),(7,1,'Canada Day'),(7,4,'US Independence'),(8,1,'Swiss National'),(11,11,'Veterans/Remembrance')]:fixed(y,m,d,label)
 for m,n,label in [(1,3,'MLK'),(2,3,'Presidents'),(5,1,'UK May bank'),(5,-1,'Memorial/UK spring'),(8,-1,'UK summer bank'),(9,1,'Labor'),(10,2,'Canada Thanksgiving/US October holiday')]:exclude(nth(y,m,0,n),label)
 thank=nth(y,11,3,4)
 exclude(thank,'US Thanksgiving');exclude(thank+timedelta(days=1),'Thanksgiving early-close uncertainty')
 easter={2022:date(2022,4,17),2023:date(2023,4,9),2024:date(2024,3,31)}[y]
 for delta in (-2,-1,0,1):exclude(easter+timedelta(days=delta),'Easter closure uncertainty')
 for d in range(1,4):exclude(date(y,1,d),'New Year uncertainty buffer')
 for d in range(24,32):exclude(date(y,12,d),'year-end uncertainty buffer')
 for m,days in [(4,[29,30]),(5,[1,2,3,4,5])]:
  for d in days:exclude(date(y,m,d),'Golden Week uncertainty buffer')
exclude(date(2022,9,19),'UK exceptional holiday');exclude(date(2023,5,8),'UK exceptional holiday')
rows=['# EXPLORATORY_UNVERIFIED: provisional calendar; no profitability validation','X\tEXPLORATORY_UNVERIFIED_V1']
rows+=['O\t'+'\t'.join(map(str,x))+'\tPROVISIONAL:XM-EU-DST-v1' for x in intervals]
# B rows are existing observation timestamps, used only to validate/replay closed
# bars. Recover their original server stamps, then map to the new provisional UTC.
# They never supply holiday exclusions, cutoffs, or window closing times.
plans={}
for line in old:
 a=line.split('\t')
 if a[0]=='B':
  sec,first,n=map(int,a[2:]);out=plans.setdefault((a[1],sec),[])
  for i in range(n):
   old_utc=datetime.fromtimestamp(first+i*sec,utc)
   old_offset=int(old_utc.astimezone(ny).utcoffset().total_seconds())+7*3600
   server_wall=(old_utc+timedelta(seconds=old_offset)).replace(tzinfo=None)
   new_utc=server_wall.replace(tzinfo=broker).astimezone(utc)
   assert new_utc.astimezone(broker).replace(tzinfo=None)==server_wall
   out.append(stamp(new_utc))
for pair in pairs:
 rows.append(f'P\t{pair}\t{pair}\t0\t0')
 for sec in (900,3600,14400):
  times=plans[pair,sec];assert all(b>a for a,b in zip(times,times[1:]))
  first=prior=times[0];n=1
  for value in times[1:]:
   if value==prior+sec:n+=1
   else:rows.append(f'B\t{pair}\t{sec}\t{first}\t{n}');first=value;n=1
   prior=value
  rows.append(f'B\t{pair}\t{sec}\t{first}\t{n}')
 assert len({plans[pair,s][0] for s in (900,3600,14400)})==1
 d=date(2022,9,1)
 while d<date(2025,1,1):
  midnight=datetime(d.year,d.month,d.day,tzinfo=utc);civil=stamp(midnight)
  if d.weekday()>=5 or d.isoformat() in excluded:
   rows.append(f'W\t{pair}\t{civil}\t0\t0\t0\tPROVISIONAL:EXCLUDED-v1')
  else:
   local=midnight.replace(tzinfo=ny)
   opening=stamp(local)
   # Policy window ends 16:45 NY Fridays, 17:00 NY otherwise.
   # Existing Master closure code subtracts 15m => Friday 16:30, other 16:45.
   closing=stamp(local+timedelta(hours=16,minutes=45)) if d.weekday()==4 else stamp(local+timedelta(hours=17))
   rows.append(f'W\t{pair}\t{civil}\t{opening}\t{closing}\t0\tPROVISIONAL:BUFFERED-WEEKDAY-v1')
  d+=timedelta(days=1)
profile=root/'SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv';profile.write_text('\n'.join(rows)+'\n',encoding='utf-8')
(root/'excluded-dates.json').write_text(json.dumps(excluded,indent=2,sort_keys=True))
(root/'A0-exploratory.set').write_text('ExploratoryMode=true\nProfileFile='+profile.name+'\nMagic=511502\nFreshnessMs=5000\nDeviationPoints=20\nScoreFromUTC=2023.01.01 00:00:00\nEndUTC=2025.01.01 00:00:00\n',encoding='utf-16')
print('Profile:',profile.name,'rows:',len(rows),'series:',len(plans),'sha256:',hashlib.sha256(profile.read_bytes()).hexdigest())
print('2023-2024 predefined excluded dates:',sum('2023'<=x[:4]<='2024' for x in excluded))
