"""Offline checks; the tick fixtures use in-memory quotes only."""
import hashlib
import json
import numpy as np
import pandas as pd
from books import OUT,P1,PAIRS,EDGE
from match import load
from paths import first_passage

def fixture(side):
    # The bar enters a frozen band at 2s. Quotes at exactly the close cannot initiate contact.
    t=np.array([0,2000,3000,4500,6000],dtype=np.int64)
    b=np.array([100+2*side,100,100+side,100-side,100.])
    args=[t,b,0,3000,6000,99.75,100.25,side,1.]
    result=first_passage(*args)
    assert result==("favourable",2000,100.,1.,1.,1.,True)
    args[3]=2000
    assert first_passage(*args)[0]=="no_contact_tick"
    args[3]=3000
    args[0]=np.array([0,2000,65000,70000,75000])
    args[4]=75000
    assert first_passage(*args)[0]=="incomplete_path"
    args[0]=np.array([0,61001,62000,63000,64000])
    args[3:5]=[62000,64000]
    assert first_passage(*args)[0]=="gap_before_touch"

def main():
    for side in [1,-1]:
        fixture(side)
    frozen=json.loads((P1/"source-hashes.json").read_text())
    for name,digest in frozen.items():
        assert hashlib.sha256((EDGE/name).read_bytes()).hexdigest()==digest,name
    n=matches=0
    for pair in PAIRS.index:
        q=load(pair,"observations")
        z=load(pair,"levels")
        g=load(pair,"grid").set_index("decision")
        rr=load(pair,"retests")
        assert not q.duplicated(["lineage","version","decision"]).any()
        ordered=q.sort_values(["lineage","version","decision"])
        prior_end=ordered.groupby(["lineage","version"]).resolved.shift()
        assert ordered.open_utc.ge(prior_end).where(prior_end.notna(),True).all()
        assert not rr.duplicated(["lineage","version"]).any()
        assert ((rr.retest_decision>rr.break_utc)&(rr.retest_decision<=rr.break_utc+86400)).all()
        source=q.merge(z,on=["lineage","version"],suffixes=("","_z"),validate="many_to_one")
        assert ((source.confirmed<=source.open_utc)&(source.open_utc<source.end)).all()
        assert np.array_equal(source.lower,source.lower_z) and np.array_equal(source.upper,source.upper_z)
        assert q.since_bounce_s.dropna().ge(0).all()
        assert q.since_bounce_s.notna().eq(q.prior_bounces>0).all()
        tick=q[q.touch_utc_ms.notna()]
        assert (tick.touch_utc_ms>=tick.open_utc*1000).all() and (tick.touch_utc_ms<tick.decision*1000).all()
        assert tick.touch_bid.between(tick.lower,tick.upper).all()
        for method,b in q[q.control_decision.notna()].groupby("method"):
            controls=g.loc[b.control_decision]
            assert not controls["intersect_"+method].any()
            assert np.array_equal(b.week,controls.week) and np.array_equal(b.regime_3600,controls.regime_3600)
            assert (controls.ny_date.values<b.ny_date.values).all()
            assert (controls["free_lower_"+method].values<b.control_lower).all()
            assert (controls["free_upper_"+method].values>b.control_upper).all()
            assert (controls.low.values<=b.control_upper).all() and (controls.high.values>=b.control_lower).all()
            assert b.atr_ratio.between(.8,1.25).all() and b.delta_remaining_s.abs().le(3600).all()
        n+=len(q)
        matches+=q.control_decision.count()
    result=dict(contacts_verified=n,matches_verified=int(matches),phase1_hashes_verified=len(frozen),
                barrier_fixtures="both orientations, timestamp boundaries, incomplete and stale paths")
    (OUT/"verification.json").write_text(json.dumps(result,indent=2))
    print(result)
if __name__=="__main__":
    main()

