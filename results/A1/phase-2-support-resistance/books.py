"""Causal level versions built from the frozen A0 and A1 replay inputs."""
from pathlib import Path
import sys
import numpy as np
import pandas as pd

OUT = Path(__file__).resolve().parent
P1 = OUT.parent/"phase-1-structure-regime"
sys.path.insert(0,str(P1))
from features import bars, atr, PAIRS, EDGE
METHODS = ["L0","L1","L2","L3"]


def day_sessions(m):
    utc = pd.to_datetime(m.open_utc,unit="s",utc=True)
    for name,tz,begin,end in [("London","Europe/London",8,17),("NY","America/New_York",8,16),
                              ("FXday","America/New_York",-7,17)]:
        local = utc.dt.tz_convert(tz).dt.tz_localize(None)
        date = local.dt.normalize()
        if begin<0:
            date = date + pd.to_timedelta((local.dt.hour>=17).astype(int),unit="D")
        valid = date.dt.weekday<5
        if begin>=0:
            valid &= (local.dt.hour>=begin)&(local.dt.hour<end)
        for d,group in m[valid].groupby(date[valid]):
            start = int((d+pd.Timedelta(hours=begin)).tz_localize(tz).timestamp())
            finish = int((d+pd.Timedelta(hours=end)).tz_localize(tz).timestamp())
            if start<m.open_utc.iloc[0] or finish>m.decision.iloc[-1]:
                continue
            if begin>=0 and (len(group)!=(end-begin)*4 or group.open_utc.diff().iloc[1:].ne(900).any()):
                continue
            for side,col,idx in [(-1,"high",group.high.idxmax()),(1,"low",group.low.idxmin())]:
                yield finish,name,side,int(m.open_utc[idx]),m[col][idx]


def versions(pair,m,frames,swings,cut):
    output = []
    end = int(m.decision.iloc[-1])
    def create(method,src,side,origin,at,price,half,level=None):
        lineage = f"{pair}/{method}/{src}/{origin}/{side}" if level is None else level["lineage"]
        if method=="L3":
            lineage += f"/{at}"
        z = dict(pair=pair,method=method,source=src,side=side,origin=origin,lineage=lineage,
                 created=at if level is None else level["created"],confirmed=at,
                 version=1 if level is None else level["version"]+1,lower=price-half,upper=price+half,
                 end=end,end_reason="sample_end")
        output.append(z)
        return z

    def retire(z,t,reason):
        z["end"],z["end_reason"] = t,reason

    for sec in [3600,14400]:
        h = bars(pair,sec)
        h = h[h.decision<=cut].copy()
        vol = frames[frames.frame==sec].set_index("decision").atr
        h["atr"] = h.decision.map(vol)
        times = h.open_utc.to_numpy()
        closes = h.close.to_numpy()
        tagged = swings[swings.frame==sec].groupby("confirmed")
        pivots = {t:sub.sort_values("side").to_dict("records") for t,sub in tagged}
        books = {"L0":[],"L1":[]}
        rolling,previous = {},{}
        for i,row in enumerate(h.itertuples()):
            t = row.decision
            for method,active in books.items():
                for z in active[:]:
                    broken = row.close<z["lower"] if z["side"]==1 else row.close>z["upper"]
                    if broken or i-z["last_index"]>=100:
                        retire(z,t,"broken" if broken else "expired")
                        active.remove(z)
            for e in pivots.get(t,[]):
                if not np.isfinite(row.atr):
                    continue
                method = "L0" if e["method"]=="S0" else "L1"
                active = books[method]
                p = int(e["extreme_bar_open"])
                side = 1 if e["side"]=="low" else -1
                price = e["price"]
                half = (.30 if sec==3600 else .35)*row.atr
                lo,hi = price-half,price+half
                prior = closes[times.searchsorted(p):i+1]
                if (side==1 and prior.min()<lo) or (side==-1 and prior.max()>hi):
                    continue
                choices = [z for z in active if z["side"]==side and z["lower"]<=hi and z["upper"]>=lo
                           and max(hi,z["upper"])-min(lo,z["lower"])<=1.5*row.atr]
                old = min(choices,key=lambda z:(abs(price-(z["lower"]+(z["upper"]-z["lower"])/2)),
                          z["created"],z["lineage"])) if choices else None
                z = create(method,"H1" if sec==3600 else "H4",side,p,t,price,half,old)
                if old:
                    z["lower"],z["upper"] = min(lo,old["lower"]),max(hi,old["upper"])
                    retire(old,t,"merged")
                    active.remove(old)
                z["last_index"] = i
                active.append(z)
            if sec!=3600 or i<23:
                continue
            for side,col in [(1,"low"),(-1,"high")]:
                z = rolling.get(side)
                if z and (row.close<z["lower"] if side==1 else row.close>z["upper"]):
                    retire(z,t,"broken")
                    rolling.pop(side)
                window = h[col].values[i-23:i+1]
                j = i-23+int(window.argmin() if side==1 else window.argmax())
                price = h[col].iat[j]
                if previous.get(side)==price:
                    continue
                previous[side]=price
                if side in rolling:
                    retire(rolling[side],t,"replaced")
                rolling[side]=create("L2","H1-24",side,int(times[j]),t,price,.30*row.atr)
    hourly = frames[frames.frame==3600].set_index("decision").atr
    pending = sorted(day_sessions(m))
    active = {}
    j = 0
    for r in m.itertuples():
        # A period can close in a scheduled bar gap. Publish before the next bar.
        def publish(until):
            nonlocal j
            while j<len(pending) and pending[j][0]<=until:
                at,src,side,p,price = pending[j]
                j+=1
                k = hourly.index.searchsorted(at,side="right")-1
                if k<0 or not np.isfinite(hourly.iat[k]):
                    continue
                key = src,side
                if key in active:
                    retire(active.pop(key),at,"replaced")
                active[key]=create("L3",src,side,p,at,price,.30*hourly.iat[k])
        publish(r.open_utc)
        for key,z in list(active.items()):
            if r.close<z["lower"] if z["side"]==1 else r.close>z["upper"]:
                retire(z,r.decision,"broken")
                del active[key]
        publish(r.decision)
    return pd.DataFrame(output).drop(columns="last_index")


