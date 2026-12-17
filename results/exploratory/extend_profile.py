"""Extend the frozen exploratory profile; inspect timestamps, never returns.

Uses the existing provisional calendar policy. MT5 is read-only: CopyRates
is used to extract bar-open timestamps; OHLC/volume values are not saved.
No orders, Strategy Tester runs, or parameter searches.
"""
from pathlib import Path
from datetime import datetime, date, timedelta, timezone
from zoneinfo import ZoneInfo
import argparse, calendar, hashlib, json

ROOT = Path(__file__).resolve().parent
UTC = timezone.utc
NY = ZoneInfo('America/New_York')
ZONES = [ZoneInfo('Europe/Nicosia'), ZoneInfo('Europe/London'), NY]
PAIRS = ['EURUSD', 'GBPUSD', 'USDJPY', 'USDCHF', 'USDCAD', 'AUDUSD', 'NZDUSD']


def easter(y):
    a, b, c = y % 19, y // 100, y % 100
    d, e = b // 4, b % 4
    f = (b + 8) // 25
    g = (b - f + 1) // 3
    h = (19*a + b - d - g + 15) % 30
    i, k = c // 4, c % 4
    l = (32 + 2*e + 2*i - h - k) % 7
    m = (a + 11*h + 22*l) // 451
    n = h + l - 7*m + 114
    return date(y, n // 31, n % 31 + 1)


def exclusions(years):
    out = {}
    def add(d, label): out.setdefault(d.isoformat(), []).append(label)
    def nth(y, m, w, n):
        days = [date(y,m,d) for d in range(1,calendar.monthrange(y,m)[1]+1)
                if date(y,m,d).weekday() == w]
        return days[n-1] if n > 0 else days[-1]
    for y in years:
        for m,d,label in [(1,1,'New Year'),(1,26,'Australia Day'),(2,6,'Waitangi'),(4,25,'ANZAC'),(6,19,'Juneteenth'),(7,1,'Canada Day'),(7,4,'US Independence'),(8,1,'Swiss National'),(11,11,'Veterans/Remembrance')]:
            x=date(y,m,d); add(x,label)
            if x.weekday()==5: add(x-timedelta(days=1),label+' observed buffer')
            if x.weekday()==6: add(x+timedelta(days=1),label+' observed buffer')
        for m,n,label in [(1,3,'MLK'),(2,3,'Presidents'),(5,1,'UK May bank'),(5,-1,'Memorial/UK spring'),(8,-1,'UK summer bank'),(9,1,'Labor'),(10,2,'Canada Thanksgiving/US October holiday')]:
            add(nth(y,m,0,n),label)
        thank=nth(y,11,3,4)
        add(thank,'US Thanksgiving'); add(thank+timedelta(days=1),'Thanksgiving early-close uncertainty')
        for delta in (-2,-1,0,1): add(easter(y)+timedelta(days=delta),'Easter closure uncertainty')
        for d in range(1,4): add(date(y,1,d),'New Year uncertainty buffer')
        for d in range(24,32): add(date(y,12,d),'year-end uncertainty buffer')
        for m,days in [(4,[29,30]),(5,[1,2,3,4,5])]:
            for d in days: add(date(y,m,d),'Golden Week uncertainty buffer')
    return out


def main():
    p=argparse.ArgumentParser()
    p.add_argument('--through',type=date.fromisoformat,required=True)
    p.add_argument('--capture',action='store_true',help='Read MT5 bar timestamp inventory')
    args=p.parse_args()
    assert date(2025,1,1)<=args.through<=date(2026,12,10)
    folder=ROOT/('extended-'+args.through.isoformat()); folder.mkdir(exist_ok=True)
    old=(ROOT/'SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv').read_text().splitlines()
    start=datetime(2022,9,1,tzinfo=UTC)
    stop=datetime.combine(args.through+timedelta(days=1),datetime.min.time(),UTC)
    # Extra UTC day maps the final NY session and server midnight safely.
    offset_end=stop+timedelta(days=1)
    intervals=[]; t=start
    while t<offset_end:
        state=[int(t.astimezone(z).utcoffset().total_seconds()) for z in ZONES]
        if not intervals or state!=intervals[-1][2:]:
            if intervals: intervals[-1][1]=int(t.timestamp())
            intervals.append([int(t.timestamp()),int(offset_end.timestamp()),*state])
        t+=timedelta(hours=1)
    def to_utc(s):
        choices=[s-o for lo,hi,o,_,_ in intervals if lo<=s-o<hi]
        assert len(choices)==1,('unmapped/ambiguous bar',s,choices)
        return choices[0]
    cache=folder/'bar-open-timestamps.json'
    if args.capture:
        import MetaTrader5 as mt
        assert mt.initialize(path=r'C:\Program Files\MetaTrader 5\terminal64.exe',timeout=15000),mt.last_error()
        captured={}
        try:
            assert mt.account_info().server=='XMGlobal-MT5 2'
            for pair in PAIRS:
                for sec,tf in [(900,mt.TIMEFRAME_M15),(3600,mt.TIMEFRAME_H1),(14400,mt.TIMEFRAME_H4)]:
                    bars=mt.copy_rates_range(pair,tf,datetime(2025,1,1,tzinfo=UTC),stop+timedelta(hours=3))
                    assert bars is not None and len(bars),(pair,sec,mt.last_error())
                    captured[f'{pair}:{sec}']=[int(s) for s in bars['time'] if to_utc(int(s))+sec<=int(stop.timestamp())]
                    print(pair,sec,len(captured[f'{pair}:{sec}']),flush=True)
        finally: mt.shutdown()
        cache.write_text(json.dumps(captured))
    captured=json.loads(cache.read_text())
    extra=exclusions(range(2025,args.through.year+1))
    rows=[s for s in old if s.startswith(('#','X\t'))]
    rows+=['O\t'+'\t'.join(map(str,x))+'\tPROVISIONAL:XM-EU-DST-v1' for x in intervals]
    coverage={}
    for pair in PAIRS:
        rows += [s for s in old if s.startswith('P\t'+pair+'\t')]
        for sec in (900,3600,14400):
            original=[s for s in old if s.startswith(f'B\t{pair}\t{sec}\t')]
            rows+=original
            last=original[-1].split('\t'); previous=int(last[3])+(int(last[4])-1)*sec
            times=[to_utc(s) for s in captured[f'{pair}:{sec}']]
            assert times and all(b-a>=sec for a,b in zip([previous]+times,times))
            assert times[0]<int(datetime(2025,1,8,tzinfo=UTC).timestamp()),'Missing beginning of extension'
            assert times[-1]+sec>=int((stop-timedelta(days=4)).timestamp()),'Missing recent history; profile not ready'
            first=prior=times[0]; n=1
            for v in times[1:]:
                if v==prior+sec: n+=1
                else: rows.append(f'B\t{pair}\t{sec}\t{first}\t{n}'); first=v; n=1
                prior=v
            rows.append(f'B\t{pair}\t{sec}\t{first}\t{n}')
            coverage[f'{pair}:{sec}']={'count':len(times),'first_open_utc':times[0],'last_close_utc':times[-1]+sec}
        rows += [s for s in old if s.startswith('W\t'+pair+'\t')]
        d=date(2025,1,1)
        while d<=args.through:
            midnight=datetime.combine(d,datetime.min.time(),UTC); civil=int(midnight.timestamp())
            if d.weekday()>=5 or d.isoformat() in extra:
                rows.append(f'W\t{pair}\t{civil}\t0\t0\t0\tPROVISIONAL:EXCLUDED-v1')
            else:
                local=midnight.replace(tzinfo=NY)
                closing=local+timedelta(hours=16,minutes=45) if d.weekday()==4 else local+timedelta(hours=17)
                rows.append(f'W\t{pair}\t{civil}\t{int(local.timestamp())}\t{int(closing.timestamp())}\t0\tPROVISIONAL:BUFFERED-WEEKDAY-v1')
            d+=timedelta(days=1)
    # Frozen historical observations and session policy must remain identical.
    assert all(s in rows for s in old if s.startswith(('P\t','B\t','W\t')))
    assert easter(2023)==date(2023,4,9) and easter(2024)==date(2024,3,31)
    assert easter(2025)==date(2025,4,20) and easter(2026)==date(2026,4,5)
    profile=folder/f'SnR_XM_ZAR_EXPLORATORY_2023_{args.through:%Y%m%d}.tsv'
    profile.write_text('\n'.join(rows)+'\n',encoding='utf-8')
    (folder/'excluded-dates-extension.json').write_text(json.dumps(extra,indent=2,sort_keys=True))
    (folder/'coverage.json').write_text(json.dumps(coverage,indent=2))
    (folder/'verification.json').write_text(json.dumps({'original_P_B_W_preserved':True,'unique_bar_clock_mapping':True,'monotonic_bar_timestamps':True,'easter_fixtures':4,'sha256':hashlib.sha256(profile.read_bytes()).hexdigest(),'through':str(args.through)},indent=2))
    print('READY',profile,flush=True)


if __name__=='__main__': main()
