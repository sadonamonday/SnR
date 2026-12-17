"""Replay frozen versions over M15 bid bars; measure availability independently of contact."""
import hashlib
import json
import numpy as np
import pandas as pd
from books import OUT,P1,EDGE,PAIRS,METHODS,atr,bars,versions

def read(name):
    return pd.read_csv(P1/(name+".csv.gz"),float_precision="round_trip")


def replay(pair,m,fs,sw,g,cut):
    m=m[m.decision<=cut].copy()
    fs=fs[fs.decision<=cut]
    g=g[g.decision<=cut]
    zs=versions(pair,m,fs,sw[sw.confirmed<=cut],cut)
    assert not zs.duplicated(["lineage","version"]).any()
    o,t,hi,lo,c=(m[k].values for k in ["open_utc","decision","high","low","close"])
    prev=np.r_[PAIRS.loc[pair,"prev"],c[:-1]]
    vol=atr(m,prev[0])
    prior=np.r_[np.nan,vol[:-1]]
    compression=pd.Series(hi-lo).rolling(4).mean().shift().values/prior
    mask=np.isin(t,g.decision)
    event,visits,retests=[],[],[]
    avail={k:np.zeros(len(m),dtype=int) for k in METHODS}
    free_lo={k:np.full(len(m),-np.inf) for k in METHODS}
    free_hi={k:np.full(len(m),np.inf) for k in METHODS}
    hit={k:np.zeros(len(m),dtype=bool) for k in METHODS}
    for z in zs.itertuples():
        a,b=o.searchsorted([z.confirmed,z.end])
        sl=slice(a,b)
        near,far=(z.upper,z.lower) if z.side==1 else (z.lower,z.upper)
        method=z.method
        avail[method][sl]+=1
        above=z.lower>hi[sl]
        below=z.upper<lo[sl]
        hit[method][sl]|=~(above|below)
        free_lo[method][sl]=np.maximum(free_lo[method][sl],np.where(below,z.upper,-np.inf))
        free_hi[method][sl]=np.minimum(free_hi[method][sl],np.where(above,z.lower,np.inf))
        candidates=np.flatnonzero(~(above|below)&(z.side*(prev[sl]-near)>0))+a
        touches=bounces=0
        last_bounce=None
        strength=np.nan
        next_free=a
        for i in candidates:
            if i<next_free:
                continue
            j=i
            while j<b and z.lower<=c[j]<=z.upper:
                j+=1
            if j==b:
                outcome="censored_"+z.end_reason
                resolved=z.end
            else:
                pierced=(lo[i:j+1].min()<far if z.side==1 else hi[i:j+1].max()>far)
                won=z.side*(c[j]-near)>0
                outcome=("reclaim" if pierced else "bounce") if won else "penetration"
                resolved=t[j]
            if mask[i]:
                center=(near+far)/2
                step=1 if pair.endswith("JPY") else .01
                event.append(dict(pair=pair,method=method,source=z.source,lineage=z.lineage,version=z.version,
                      side=z.side,origin=z.origin,created=z.created,confirmed=z.confirmed,open_utc=o[i],
                      decision=t[i],lower=z.lower,upper=z.upper,age_seconds=o[i]-z.confirmed,
                      prior_touches=touches,prior_bounces=bounces,since_bounce_s=o[i]-last_bounce if last_bounce else np.nan,
                      previous_rejection_atr=strength,round_distance_atr=abs(center-round(center/step)*step)/prior[i],
                      compression=compression[i],distance_atr=z.side*(prev[i]-near)/prior[i],
                      width_atr=abs(near-far)/prior[i],broken_at_open=False,role_reversal=False))
                visits.append((resolved,outcome))
            next_free=j+1
            touches+=1
            if outcome=="bounce":
                bounces+=1
                last_bounce=resolved
                strength=z.side*(c[j]-near)/vol[j] if vol[j]>0 else np.nan
        if z.end_reason=="broken":
            e=o.searchsorted(z.end+86400)
            k=np.flatnonzero((lo[b:e]<=z.upper)&(hi[b:e]>=z.lower)&(-z.side*(prev[b:e]-far)>0))
            if len(k):
                i=b+k[0]
                retests.append((pair,method,z.source,z.lineage,z.version,z.side,z.end,t[i],z.lower,z.upper,
                                bool(mask[i]),True,True))
    e=pd.DataFrame(event)
    e["opp_distance_atr"]=np.nan
    for (method,side),sub in e.groupby(["method","side"]):
        sub=sub.sort_values("open_utc")
        time=sub.open_utc.values
        center=(sub.upper.values+sub.lower.values)/2
        nearest=np.full(len(sub),np.inf)
        for z in zs[(zs.method==method)&(zs.side==-side)].itertuples():
            a,b=time.searchsorted([z.confirmed,z.end])
            nearest[a:b]=np.minimum(nearest[a:b],abs(center[a:b]-(z.lower+z.upper)/2))
        nearest[~np.isfinite(nearest)]=np.nan
        e.loc[sub.index,"opp_distance_atr"]=nearest/prior[o.searchsorted(time)]
    v=e[["lineage","version","decision"]].copy()
    v["resolved"],v["raw_visit"]=zip(*visits)
    grid=g[["pair","decision","flatten","atr","offset"]].copy()
    ix=t.searchsorted(grid.decision)
    for k,val in dict(open_utc=o,previous_close=prev,high=hi,low=lo,prior_atr=prior).items():
        grid[k]=val[ix]
    for method in METHODS:
        for name,vals in [("n",avail),("intersect",hit),("free_lower",free_lo),("free_upper",free_hi)]:
            grid[f"{name}_{method}"]=vals[method][ix]
    for sec in [3600,14400]:
        f=fs[fs.frame==sec][["decision","S1","S2","S3","regime"]].add_suffix(f"_{sec}")
        grid=pd.merge_asof(grid,f,left_on="open_utc",right_on=f"decision_{sec}")
    day=pd.to_datetime(grid.decision,unit="s",utc=True)
    ny=day.dt.tz_convert("America/New_York")
    lon=day.dt.tz_convert("Europe/London")
    grid["ny_date"]=ny.dt.strftime("%Y-%m-%d")
    grid["week"]=day.dt.strftime("%G-W%V")
    grid["bucket"]=ny.dt.hour//2
    grid["session"]=np.select([(lon.dt.hour>=8)&(lon.dt.hour<17)&(ny.dt.hour>=8),
                               (lon.dt.hour>=8)&(lon.dt.hour<17)],["overlap","London"],default="NY")
    context=[k for k in grid if k[:2] in ("S1","S2","S3") or k.startswith("regime_")]
    e=e.merge(grid[["decision","prior_atr","week","ny_date","session","flatten"]+context],on="decision",
              validate="many_to_one")
    v["deadline"]=np.minimum(e.flatten,v.decision+7200)
    v["visit"]=np.where(v.resolved<=v.deadline,v.raw_visit,"censored_deadline")
    v["elapsed_s"]=np.minimum(v.resolved,v.deadline)-v.decision
    rr=pd.DataFrame(retests,columns=["pair","method","source","lineage","version","initial_side",
                    "break_utc","retest_decision","lower","upper","eligible","broken_at_open","role_reversal"])
    return zs,grid,e,v,rr


def main():
    f,s,g=(read(k) for k in ["features","swings","opportunities"])
    prefix_checks=[]
    for pair in PAIRS.index:
        m=bars(pair,900)
        args=(pair,m,f[f.pair==pair],s[s.pair==pair],g[g.pair==pair])
        full=replay(*args,1735689600)
        if pair=="EURUSD":
            cut=1704067200
            prefix=replay(*args,cut)
            for j,col,key in [(1,"decision",["decision"]),(2,"decision",["decision","lineage","version"]),
                              (4,"retest_decision",["retest_decision","lineage","version"])]:
                a=full[j][full[j][col]<=cut].sort_values(key).reset_index(drop=True)
                b=prefix[j].sort_values(key).reset_index(drop=True)
                pd.testing.assert_frame_equal(a,b,check_exact=True)
                prefix_checks.append(len(b))
        for name,df in zip(["levels","grid","contacts","visits","retests"],full):
            df.to_csv(OUT/f"{pair}-{name}.csv.gz",index=False)
        print(pair,len(full[0]),len(full[2]),flush=True)
    (OUT/"replay-check.json").write_text(json.dumps(dict(prefix_pair="EURUSD",prefix_grid_events_retests=prefix_checks,
           protocol_sha256=hashlib.sha256((OUT/"methodology.md").read_bytes()).hexdigest()),indent=2))

if __name__=="__main__":
    main()
