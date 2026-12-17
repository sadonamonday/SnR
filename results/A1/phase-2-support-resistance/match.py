"""Freeze real and pseudo-band pairs using only information through their observation bars."""
import hashlib
import json
import numpy as np
import pandas as pd
from books import OUT,METHODS,PAIRS,EDGE


def load(pair,name):
    return pd.read_csv(OUT/f"{pair}-{name}.csv.gz",float_precision="round_trip",low_memory=False)


def match(pair):
    e=load(pair,"contacts")
    g=load(pair,"grid")
    keys=["week","bucket","regime_3600","session"]
    groups=g.groupby(keys,sort=False).indices
    t,prior,close,hi,lo,left,date=(g[k].values for k in ["decision","prior_atr","previous_close","high","low",
                                                         "flatten","ny_date"])
    left=left-t
    ev=g.decision.values.searchsorted(e.decision.values)
    group_keys=list(g[keys].itertuples(index=False,name=None))
    safe={m:(~g["intersect_"+m].values,g["free_lower_"+m].values,g["free_upper_"+m].values) for m in METHODS}
    rows=[]
    for i,r in enumerate(e.itertuples()):
        j=ev[i]
        ids=groups[group_keys[j]]
        valid,floor,ceiling=safe[r.method]
        ids=ids[(date[ids]<date[j])&valid[ids]&(abs(left[ids]-left[j])<=3600)]
        ratio=prior[ids]/prior[j]
        ids=ids[(ratio>=.8)&(ratio<=1.25)]
        near=close[ids]-r.side*r.distance_atr*prior[ids]
        far=near-r.side*r.width_atr*prior[ids]
        low,high=np.minimum(near,far),np.maximum(near,far)
        ok=(low<=hi[ids])&(high>=lo[ids])&(low>floor[ids])&(high<ceiling[ids])
        ids,low,high=ids[ok],low[ok],high[ok]
        if len(ids):
            k=np.lexsort((-t[ids],abs(np.log(prior[ids]/prior[j]))))[0]
            a=ids[k]
            rows.append((i,t[a],low[k],high[k],prior[a],prior[a]/prior[j],int(left[a]-left[j])))
    out=pd.DataFrame(rows,columns=["event","control_decision","control_lower","control_upper","control_atr",
                                   "atr_ratio","delta_remaining_s"])
    out.to_csv(OUT/f"{pair}-matches.csv.gz",index=False)
    print(pair,len(out),"matched",flush=True)


def parity():
    cols=[1,3,7,9,10,11,12,13,15,16]
    native=pd.read_csv(EDGE/"output/full-features.txt",sep="\t",header=None,usecols=cols)
    native.columns=["pair","decision","signal","native_id","version","lo","hi","initial","visits","bounces"]
    native=native[native.signal==1].copy()
    native["lineage"]=native.apply(lambda r:f"{r.pair}/L0/H1/{int(r.native_id.split('/')[2])}/"+
                                  ("1" if r.native_id.endswith("/L") else "-1"),axis=1)
    total=0
    for pair in PAIRS.index:
        e=load(pair,"contacts")
        a=native[native.pair==pair].merge(e,on=["pair","decision","version","lineage"],how="left",
                                          validate="one_to_one")
        assert np.allclose(a.lo,a.lower,rtol=0,atol=1e-10) and np.allclose(a.hi,a.upper,rtol=0,atol=1e-10)
        assert (a.initial==a.created).all() and (a.bounces==a.prior_bounces).all()
        total+=len(a)
    return total


if __name__=="__main__":
    for pair in PAIRS.index:
        match(pair)
    n=parity()
    hashes={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in OUT.glob("*-matches.csv.gz")}
    (OUT/"match-freeze.json").write_text(json.dumps(dict(native_candidates_checked=n,sha256=hashes),indent=2))

