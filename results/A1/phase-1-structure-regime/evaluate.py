"""Descriptive aggregates, retaining denominators and pair/year strata."""
import gzip
import json
import hashlib
import numpy as np
import pandas as pd
from features import OUT, EDGE, INPUT, KEY, METHODS

HORIZONS = ["1h","2h","4h","EOD"]


def annual(df, column):
    df["year"] = pd.to_datetime(df[column],unit="s").dt.year
    return df


def strata(df):
    yield "all","all",df
    for (pair,year),sub in df.groupby(["pair","year"]):
        yield pair,year,sub
    for year,sub in df.groupby("year"):
        yield "all",year,sub
    for pair,sub in df.groupby("pair"):
        yield pair,"all",sub


def transitions(f):
    rows = []
    # Segment first. No annual boundaries are counted as a transition.
    for (pair,year,frame),b in f[f.warm].groupby(["pair","year","frame"]):
        for method in METHODS:
            s = b[method].reset_index(drop=True)
            prev = s.shift()
            known = prev.notna() & s.notna()
            change = known & s.ne(prev)
            start = change & s.abs().eq(1)
            follow = s.shift(-1).notna() & s.shift(-2).notna()
            false = start & follow & (s.ne(s.shift(-1))|s.ne(s.shift(-2)))
            runs = s.groupby((s.ne(prev)).cumsum()).agg(["size","first"])
            runs = runs.iloc[1:-1]
            # Missing observations censor adjacent runs as well.
            known_neighbors = s.groupby((s.ne(prev)).cumsum()).first().notna()
            runs = runs[runs["first"].abs().eq(1)&
                        (known_neighbors.shift(fill_value=False)&known_neighbors.shift(-1,fill_value=False)).reindex(runs.index)]
            rows.append(dict(pair=pair,year=year,frame=frame,method=method,bars=len(s),
                       known=s.count(),comparisons=known.sum(),changes=change.sum(),starts=start.sum(),
                       assessable=(start&follow).sum(),false_transitions=false.sum(),
                       complete_runs=len(runs),duration_bars=runs["size"].sum()))
    df = pd.DataFrame(rows)
    out = []
    for pair,year,sub in strata(df):
        totals = sub.drop(columns=["pair","year"]).groupby(["frame","method"]).sum().reset_index()
        totals["pair"],totals["year"] = pair,year
        totals["false_fraction"] = totals.false_transitions/totals.assessable
        totals["mean_run_bars"] = totals.duration_bars/totals.complete_runs
        out.append(totals)
    pd.concat(out).to_csv(OUT/"transitions.csv",index=False)


def summary(g):
    rows = []
    for pair,year,b in strata(g):
        for frame in [3600,14400]:
            dirs = b[[m+"_"+str(frame) for m in METHODS]]
            common = dirs.abs().eq(1).all(axis=1)
            regime = b[f"regime_{frame}"]
            cohorts = [(m,"native",dirs[m+f"_{frame}"],b.index) for m in METHODS]
            cohorts += [(m,"common",dirs[m+f"_{frame}"],b.index[common]) for m in METHODS]
            # For non-directional regimes, use a named long-side reference.
            for label in ["bullish","bearish","compression","ranging","uncertain"]:
                direction = pd.Series(-1 if label=="bearish" else 1,index=b.index)
                cohorts.append((label,"regime",direction,b.index[regime.eq(label)]))
            for method,pop,direction,ix in cohorts:
                d = direction.loc[ix]
                signal = d.abs().eq(1)
                for h in HORIZONS:
                    ok = signal & b.loc[ix,"status_"+h].eq("ok")
                    valid = ok.index[ok]
                    sign = d.loc[valid]
                    gross = sign*b.loc[valid,"gross_long_"+h]
                    exe = np.where(sign==1,b.loc[valid,"exec_long_"+h],b.loc[valid,"exec_short_"+h])
                    rows.append((pair,year,frame,method,pop,h,len(b),len(ix),signal.sum(),
                                 len(valid),gross.mean(),np.mean(exe) if len(exe) else np.nan))
    pd.DataFrame(rows,columns=["pair","year","frame","method","population","horizon","grid","cohort",
                              "directional_or_reference","priced","gross_atr","exec_atr"]).to_csv(OUT/"returns.csv",index=False)


def crosscheck(g):
    old = {}
    with gzip.open(EDGE/"opportunity-grid.jsonl.gz","rt") as stream:
        for line in stream:
            r = json.loads(line)
            old[r["pair"],r["confirmation_utc"]] = r
    checks = differences = 0
    max_diff = 0
    for row in g[(g.S0_3600==g.S0_14400)&g.S0_3600.abs().eq(1)].to_dict("records"):
        r = old[row["pair"],row["decision"]]
        for h in HORIZONS:
            ref = r["returns"].get(h,{})
            now = row["status_"+h]=="ok"
            if now != (ref.get("status")=="OK"):
                differences += 1
            elif now:
                side = "long" if r["direction"]=="buy" else "short"
                diff = abs(row["exec_"+side+"_"+h]-ref["net_executable_ATR"])
                max_diff = max(max_diff,diff)
                checks += 1
    assert checks > 0 and differences == 0 and max_diff < 1e-7
    return dict(native_priced_comparisons=checks,availability_differences=differences,
                max_exec_atr_difference=max_diff)


def main():
    g = annual(pd.read_csv(OUT/"opportunities.csv.gz").merge(pd.read_csv(OUT/"labels.csv.gz"),on=KEY,
               validate="one_to_one",how="left"),"decision")
    assert g.entry_status.notna().all()
    f = annual(pd.read_csv(OUT/"features.csv.gz"),"decision")
    swings = annual(pd.read_csv(OUT/"swings.csv.gz"),"confirmed")
    warmed = f.loc[f.warm,["pair","frame","decision"]].rename(columns={"decision":"confirmed"})
    swings = swings.merge(warmed,on=["pair","frame","confirmed"],validate="many_to_one")
    delay = []
    for pair,year,b in strata(swings):
        stats = b.groupby(["frame","method"]).agg(events=("price","size"),mean_bars=("delay_bars","mean"),
                   median_bars=("delay_bars","median"),mean_hours=("delay_hours","mean"),
                   p90_hours=("delay_hours",lambda v:v.quantile(.9))).reset_index()
        stats["pair"],stats["year"] = pair,year
        delay.append(stats)
    pd.concat(delay).to_csv(OUT/"delays.csv",index=False)
    transitions(f)
    coverage = []
    for h in HORIZONS:
        counts = g.groupby(["pair","year","entry_status","status_"+h]).size().rename("n").reset_index()
        counts["horizon"] = h
        coverage.append(counts.rename(columns={"status_"+h:"endpoint_status"}))
    pd.concat(coverage).to_csv(OUT/"coverage.csv",index=False)
    summary(g)
    verification = json.loads((OUT/"verification.json").read_text())
    verification.update(crosscheck(g))
    (OUT/"verification.json").write_text(json.dumps(verification,indent=2))
    sources = [*INPUT.glob("*.txt"),EDGE/"output/full-features.txt",EDGE/"opportunity-grid.jsonl.gz",
               EDGE/"native/MQL5/Include/SnR/Structure.mqh",EDGE/"native/MQL5/Include/SnR/Sessions.mqh"]
    manifest = {p.relative_to(EDGE).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in sources}
    (OUT/"source-hashes.json").write_text(json.dumps(manifest,indent=2))
    print(verification)


if __name__=="__main__":
    main()

