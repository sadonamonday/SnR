"""Descriptive contact cohorts and same-week paired comparisons. No fitting or selection."""
import hashlib
import json
import numpy as np
import pandas as pd
from books import OUT,P1,PAIRS,METHODS,EDGE
from match import load

HORIZONS=["1h","2h","4h","EOD"]


def attach_labels(events,labels,grid,decision,suffix):
    prices=events[[decision,"side"]].merge(labels,left_on=decision,right_on="decision",how="left",
                                           validate="many_to_one")
    scale=prices.decision.map(grid.set_index("decision").atr)
    spread=(prices.entry_ask-prices.entry_bid).where(prices.entry_ask>prices.entry_bid)
    for h in HORIZONS:
        gross=prices.side*prices["gross_long_"+h]
        events["gross_"+h+suffix]=gross.values
        events["exec_"+h+suffix]=np.where(prices.side==1,prices["exec_long_"+h],prices["exec_short_"+h])
        events["spreads_"+h+suffix]=(gross*scale/spread).values
        events["status_"+h+suffix]=prices["status_"+h].values


def group_metrics(b):
    v=b.visit.value_counts()
    p=b.barrier.value_counts()
    denom=v.get("bounce",0)+v.get("penetration",0)+v.get("reclaim",0)
    hits=p.get("favourable",0)+p.get("adverse",0)
    hit=b.barrier.isin(["favourable","adverse"])
    d=dict(contacts=len(b),timestamps=b[["pair","decision"]].drop_duplicates().shape[0],
           visit_resolved=denom,bounces=v.get("bounce",0),penetrations=v.get("penetration",0),
           reclaims=v.get("reclaim",0),visit_censored=len(b)-denom,
           bounce_p=v.get("bounce",0)/denom if denom else np.nan,
           penetration_p=v.get("penetration",0)/denom if denom else np.nan,
           mean_visit_s=b.loc[b.visit.isin(["bounce","reclaim","penetration"]),"elapsed_s"].mean(),
           barrier_fav=p.get("favourable",0),barrier_adv=p.get("adverse",0),
           timeout=p.get("timeout",0),barrier_unverified=len(b)-hits-p.get("timeout",0),
           fav_given_hit=p.get("favourable",0)/hits if hits else np.nan,
           median_hit_minutes=b.loc[hit,"barrier_seconds"].median()/60,
           complete_excursions=b.mfe_atr.count(),mean_mfe=b.mfe_atr.mean(),mean_mae=b.mae_atr.mean())
    for h in HORIZONS:
        d.update({f"priced_{h}":b["exec_"+h].count(),f"gross_{h}":b["gross_"+h].mean(),
                  f"exec_{h}":b["exec_"+h].mean(),f"spreads_{h}":b["spreads_"+h].mean()})
    return d


def bootstrap(b,col):
    weeks=b.groupby("week")[col].agg(["sum","count"])
    if not len(weeks):
        return (np.nan,np.nan)
    rng=np.random.default_rng(271828)
    sample=rng.integers(len(weeks),size=(2000,len(weeks)))
    means=weeks["sum"].values[sample].sum(axis=1)/weeks["count"].values[sample].sum(axis=1)
    return tuple(np.quantile(means,[.025,.975]))


def summarize_matched(b):
    p=b[b.control_decision.notna()].copy()
    for h in HORIZONS:
        p["diff_"+h]=p["exec_"+h]-p["exec_"+h+"_control"]
    both=p.dropna(subset=["diff_2h"])
    low,high=bootstrap(both,"diff_2h")
    d=dict(contacts=len(b),matched=len(p),unique_control_times=p[["pair","control_decision"]].drop_duplicates().shape[0],
           match_fraction=len(p)/len(b),atr_ratio_mean=p.atr_ratio.mean(),mean_abs_delta_remaining_minutes=p.delta_remaining_s.abs().mean()/60,
           diff_2h_lo=low,diff_2h_hi=high,positive_weeks=int((both.groupby("week").diff_2h.mean()>0).sum()),
           priced_weeks=both.week.nunique())
    for h in HORIZONS:
        q=p.dropna(subset=["diff_"+h])
        d["paired_"+h]=len(q)
        for metric in ["gross","exec","spreads"]:
            col=metric+"_"+h
            d["level_"+col]=q[col].mean()
            d["control_"+col]=q[col+"_control"].mean()
        d["diff_"+h]=q["diff_"+h].mean()
    q=p[p.barrier.isin(["adverse","favourable"])&p.barrier_control.isin(["adverse","favourable"])].copy()
    d["paired_hits"]=len(q)
    d["matched_fav_fraction"]=q.barrier.eq("favourable").mean()
    d["control_fav_fraction"]=q.barrier_control.eq("favourable").mean()
    # Collapse simultaneous events, then thin both legs. Shared controls cannot re-enter.
    collapsed=both.groupby(["pair","decision"],as_index=False).agg(diff=("diff_2h","mean"))
    d["collapsed_2h_n"]=len(collapsed)
    d["collapsed_2h_diff"]=collapsed["diff"].mean()
    kept=[]
    for _,sub in both.sort_values(["decision","lineage","version"]).groupby("pair"):
        used=set()
        for r in sub.itertuples():
            # Eligible decisions are on a 15-minute lattice. Nine occupied slots conservatively
            # include up to a minute of post-close entry latency on each two-hour leg.
            slots=set(range(int(r.decision)//900,int(r.decision)//900+9))
            slots.update(range(int(r.control_decision)//900,int(r.control_decision)//900+9))
            if not slots.isdisjoint(used):
                continue
            kept.append(r.diff_2h)
            used.update(slots)
    d["nonoverlap_2h_n"]=len(kept)
    d["nonoverlap_2h_diff"]=np.mean(kept) if kept else np.nan
    return d


def main():
    labels=pd.read_csv(P1/"labels.csv.gz",float_precision="round_trip")
    rows,avail,ret,cover=[],[],[],[]
    for pair in PAIRS.index:
        e=load(pair,"contacts").reset_index(names="event")
        g=load(pair,"grid")
        levels=load(pair,"levels")
        rr=load(pair,"retests")
        v=load(pair,"visits")
        q=load(pair,"paths")
        e=e.merge(v,on=["lineage","version","decision"],validate="one_to_one")
        e=e.merge(load(pair,"matches"),on="event",how="left",validate="one_to_one")
        e=e.merge(q[q.kind=="level"].drop(columns="kind"),on=["event","decision"],validate="one_to_one")
        control=q[q.kind=="control"].drop(columns="kind").add_suffix("_control").rename(
            columns={"event_control":"event","decision_control":"control_decision"})
        e=e.merge(control,on=["event","control_decision"],how="left",validate="one_to_one")
        lab=labels[labels.pair==pair]
        attach_labels(e,lab,g,"decision","")
        attach_labels(e,lab,g,"control_decision","_control")
        e["year"]=e.ny_date.str[:4]
        e["first_touch"]=e.prior_touches==0
        e["prior_bounce"]=e.prior_bounces>0
        e["compressed"]=e.compression<1
        e["near_round"]=e.round_distance_atr<=1
        e["near_opposing"]=np.where(e.opp_distance_atr.isna(),"absent",
                                    np.where(e.opp_distance_atr<=1,"within","beyond"))
        assert (e.confirmed<=e.open_utc).all() and (e.prior_bounces<=e.prior_touches).all()
        assert e.loc[e.control_decision.notna(),"control_decision"].lt(e.loc[e.control_decision.notna(),"decision"]).all()
        e.to_csv(OUT/f"{pair}-observations.csv.gz",index=False)
        rows.append(e)
        for method in METHODS:
            z=levels[levels.method==method]
            matured=z[(z.end_reason=="broken")&(z.end+86400<=g.decision.max())]
            rr_m=rr[rr.method==method].merge(matured[["lineage","version"]],on=["lineage","version"])
            ret.append(dict(pair=pair,method=method,mature_breaks=len(matured),first_retests=len(rr_m),
                            eligible_retests=rr_m.eligible.sum()))
            for src in ["all",*z.source.unique()]:
                sub=z if src=="all" else z[z.source==src]
                times=g.open_utc.values
                counts=np.searchsorted(np.sort(sub.confirmed),times,side="right")-np.searchsorted(np.sort(sub.end),times,side="right")
                if src=="all":
                    assert np.array_equal(counts,g["n_"+method])
                for year,ix in g.groupby(g.ny_date.str[:4]).indices.items():
                    ne=e[(e.method==method)&(e.year==year)]
                    if src!="all":
                        ne=ne[ne.source==src]
                    avail.append(dict(pair=pair,method=method,source=src,year=year,grid=len(ix),
                                 available=(counts[ix]>0).sum(),level_observations=counts[ix].sum(),
                                 contact_bars=ne.decision.nunique(),contacts=len(ne)))
        for h in HORIZONS:
            counts=e.groupby(["method","year","status_"+h]).size()
            cover.extend((pair,m,y,h,status,n) for (m,y,status),n in counts.items())
    df=pd.concat(rows,ignore_index=True)
    pd.DataFrame(avail).to_csv(OUT/"availability.csv",index=False)
    pd.DataFrame(ret).to_csv(OUT/"retest-summary.csv",index=False)
    pd.DataFrame(cover,columns=["pair","method","year","horizon","status","contacts"]).to_csv(OUT/"coverage.csv",index=False)
    metrics,matches=[],[]
    for method,b in df.groupby("method"):
        for dim in ["all","source","year","pair","regime_3600","first_touch","prior_bounce","compressed","near_round","near_opposing"]:
            groups=[("all",b)] if dim=="all" else b.groupby(dim)
            for value,sub in groups:
                key=dict(method=method,dimension=dim,value=value)
                metrics.append({**key,**group_metrics(sub)})
                matches.append({**key,**summarize_matched(sub)})
        for (pair,year),sub in b.groupby(["pair","year"]):
            key=dict(method=method,dimension="pair_year",value=pair+"-"+year)
            metrics.append({**key,**group_metrics(sub)})
            matches.append({**key,**summarize_matched(sub)})
    pd.DataFrame(metrics).to_csv(OUT/"outcomes.csv",index=False)
    pd.DataFrame(matches).to_csv(OUT/"comparisons.csv",index=False)
    paths=[P1/name for name in ["features.csv.gz","swings.csv.gz","opportunities.csv.gz","labels.csv.gz","tick-inventory.json"]]
    paths.extend([EDGE/"native/MQL5/Include/SnR/Zones.mqh",EDGE/"output/full-features.txt",P1/"features.py",P1/"source-hashes.json"])
    (OUT/"provenance.json").write_text(json.dumps({str(p.relative_to(EDGE.parent)):hashlib.sha256(p.read_bytes()).hexdigest() for p in paths},indent=2))
    print("Evaluated",len(df),"contacts")

if __name__=="__main__":
    main()
