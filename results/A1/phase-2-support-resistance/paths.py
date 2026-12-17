"""Read only frozen development-month tick archives, measuring first passage from actual contact."""
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import numpy as np
import pandas as pd
from books import OUT,P1,PAIRS
from match import load


def first_passage(tm,bid,start,finish,flat,lower,upper,side,atr):
    a,b=tm.searchsorted([start,finish])
    inside=np.flatnonzero((bid[a:b]>=lower)&(bid[a:b]<=upper))
    missing=(np.nan,)*6
    if not len(inside):
        return ("no_contact_tick",)+missing
    j=a+inside[0]
    if np.diff(tm[a:j+1],prepend=start).max()>60000:
        return ("gap_before_touch",)+missing
    touch=tm[j]
    deadline=min(touch+7200000,flat)
    k=tm.searchsorted(deadline,side="right")
    path=bid[j:k]
    gaps=np.flatnonzero(np.diff(tm[j:k])>60000)
    limit=int(gaps[0]+1) if len(gaps) else len(path)
    move=side*(path[:limit]-path[0])/atr
    hits=np.flatnonzero(np.abs(move)>=1)
    complete=limit==len(path) and deadline-tm[k-1]<=5000
    if len(hits):
        hit=hits[0]
        status="favourable" if move[hit]>=1 else "adverse"
        elapsed=(tm[j+hit]-touch)/1000
    else:
        status="timeout" if complete else "incomplete_path"
        elapsed=(deadline-touch)/1000 if complete else np.nan
    return status,touch,path[0],elapsed,move.max() if complete else np.nan,-move.min() if complete else np.nan,complete


def exposures(pair):
    e=load(pair,"contacts").reset_index(names="event")
    real=e[["event","decision","side","lower","upper","prior_atr"]].copy()
    real["kind"]="level"
    m=load(pair,"matches").merge(e[["event","side"]],on="event",validate="one_to_one")
    fake=m.rename(columns={"control_decision":"decision","control_lower":"lower","control_upper":"upper",
                           "control_atr":"prior_atr"})
    fake["kind"]="control"
    both=pd.concat([real,fake[real.columns]],ignore_index=True)
    return both.merge(load(pair,"grid")[["decision","offset","flatten"]],on="decision",validate="many_to_one")


def main():
    import MetaTrader5 as mt
    frozen=json.loads((OUT/"match-freeze.json").read_text())
    for name,digest in frozen["sha256"].items():
        assert hashlib.sha256((OUT/name).read_bytes()).hexdigest()==digest
    inventory={(r["pair"],r["month"]):r["sha256"] for r in json.loads((P1/"tick-inventory.json").read_text())}
    terminal=Path(os.environ["ProgramFiles"])/"MetaTrader 5"/"terminal64.exe"
    assert mt.initialize(path=str(terminal),timeout=30000),mt.last_error()
    try:
        assert mt.account_info().server=="XMGlobal-MT5 2"
        folder=Path(mt.terminal_info().data_path)/"bases"/"XMGlobal-MT5 2"/"ticks"
        for pair in PAIRS.index:
            batch=exposures(pair)
            rows=[]
            for month,sub in batch.groupby(pd.to_datetime(batch.decision+batch.offset,unit="s").dt.strftime("%Y%m")):
                archive=folder/pair/(month+".tkc")
                assert hashlib.sha256(archive.read_bytes()).hexdigest()==inventory[pair,month]
                a=int((sub.decision+sub.offset).min())-901
                b=int((sub.flatten+sub.offset).max())+1
                assert 1672531200<=a<b<1735689600
                ticks=mt.copy_ticks_range(pair,datetime.fromtimestamp(a,timezone.utc),
                                          datetime.fromtimestamp(b,timezone.utc),mt.COPY_TICKS_ALL)
                assert ticks is not None and len(ticks),(pair,month,mt.last_error())
                valid=(ticks["bid"]>0)&(ticks["ask"]>=ticks["bid"])
                bid=ticks["bid"][valid]
                tm=ticks["time_msc"][valid]
                assert np.all(np.diff(tm)>=0)
                for r in sub.itertuples():
                    offset=int(r.offset)*1000
                    close=r.decision*1000+offset
                    values=list(first_passage(tm,bid,close-900000,close,int(r.flatten)*1000+offset,
                                              r.lower,r.upper,r.side,r.prior_atr))
                    values[1]-=offset
                    rows.append((r.event,r.kind,r.decision,*values))
            result=pd.DataFrame(rows,columns=["event","kind","decision","barrier","touch_utc_ms","touch_bid",
                                              "barrier_seconds","mfe_atr","mae_atr","path_complete"])
            result.to_csv(OUT/f"{pair}-paths.csv.gz",index=False)
            print(pair,len(result),"paths",flush=True)
    finally:
        mt.shutdown()


if __name__=="__main__":
    main()

