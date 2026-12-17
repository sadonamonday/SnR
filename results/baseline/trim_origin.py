from pathlib import Path
from datetime import datetime,timezone
p=Path('results/baseline/SnR_XM_ZAR.tsv')
origin=int(datetime(2022,11,27,22,tzinfo=timezone.utc).timestamp())
out=[]
for line in p.read_text().splitlines():
 f=line.split('\t')
 if f[0]=='B':
  seconds,first,count=map(int,f[2:])
  skip=max(0,(origin-first+seconds-1)//seconds)
  if skip>=count:continue
  f[3]=str(first+skip*seconds);f[4]=str(count-skip)
  line='\t'.join(f)
 out.append(line)
p.write_text('\n'.join(out)+'\n')
