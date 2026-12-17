"""Extract only endpoint quotes from inventoried development-month archives through MT5 history API."""
from datetime import datetime, timezone
from pathlib import Path
import hashlib
import json
import os
import numpy as np
import pandas as pd
import MetaTrader5 as mt
from features import OUT, PAIRS, KEY

HORIZONS = {"1h":1,"2h":2,"4h":4,"EOD":None}


def attach(g, ticks):
    t = ((g.decision+g.offset)*1000).to_numpy(dtype=np.int64)
    flatten = ((g.flatten+g.offset)*1000).to_numpy(dtype=np.int64)
    offset = g.offset.to_numpy(dtype=np.int64)*1000
    data = ticks[(ticks["bid"]>0)&(ticks["ask"]>=ticks["bid"])]
    times = data["time_msc"]
    assert (np.diff(times)>=0).all()
    result = g[KEY].copy()
    if not len(times):
        result["entry_status"] = "empty_history"
        for h in HORIZONS:
            result["status_"+h] = "empty_history"
        return result
    j = times.searchsorted(t,side="right").clip(max=len(times)-1)
    valid = (times[j]>t)&(times[j]<=t+60000)
    cutoff = times[j]>=(g.cutoff.values*1000+offset)
    result["entry_status"] = np.select([~valid,cutoff],["no_fresh_entry","cutoff"],default="ok")
    valid &= ~cutoff
    bid,ask = data["bid"],data["ask"]
    for name,vals in [("entry_ms",times[j]-offset),("entry_bid",bid[j]),("entry_ask",ask[j])]:
        result[name] = np.where(valid,vals,np.nan)
    for h,hours in HORIZONS.items():
        target = flatten if hours is None else times[j]+hours*3600000
        k = times.searchsorted(target,side="right")-1
        status = np.select([~valid,target>flatten,k<j,target-times[k]>5000],
                           ["no_entry","past_flatten","no_exit","stale_exit"],default="ok")
        result["status_"+h] = status
        ok = status=="ok"
        gross = ((bid[k]-bid[j])+(ask[k]-ask[j]))/(2*g.atr.values)
        long = (bid[k]-ask[j])/g.atr.values
        short = (bid[j]-ask[k])/g.atr.values
        assert np.allclose((long-short)[ok]/2,gross[ok])
        for name,values in [("exit_ms",times[k]-offset),("exit_bid",bid[k]),("exit_ask",ask[k]),
                            ("gross_long",gross),("exec_long",long),("exec_short",short)]:
            result[name+"_"+h] = np.where(ok,values,np.nan)
    return result


def main():
    g = pd.read_csv(OUT/"opportunities.csv.gz")
    g["month"] = pd.to_datetime(g.decision+g.offset,unit="s").dt.strftime("%Y%m")
    terminal = Path(os.environ["ProgramFiles"])/"MetaTrader 5"/"terminal64.exe"
    assert mt.initialize(path=str(terminal),timeout=30000),mt.last_error()
    records,inventory = [],[]
    try:
        root = Path(mt.terminal_info().data_path)/"bases"/"XMGlobal-MT5 2"/"ticks"
        assert mt.account_info().server=="XMGlobal-MT5 2"
        for (pair,month),batch in g.groupby(["pair","month"],sort=False):
            path = root/pair/(month+".tkc")
            assert path.is_file(),path
            digest = hashlib.sha256(path.read_bytes()).hexdigest()
            a = int((batch.decision+batch.offset).min())
            b = int((batch.flatten+batch.offset).max())+1
            assert 1672531200<=a<b<=1735689600
            ticks = mt.copy_ticks_range(pair,datetime.fromtimestamp(a,timezone.utc),
                                       datetime.fromtimestamp(b,timezone.utc),mt.COPY_TICKS_ALL)
            if ticks is None:
                raise RuntimeError((pair,month,mt.last_error()))
            assert digest==hashlib.sha256(path.read_bytes()).hexdigest(),"source archive changed"
            records.append(attach(batch,ticks))
            inventory.append(dict(pair=pair,month=month,sha256=digest,server_start=a,server_end=b,
                                  records=len(ticks),invalid=int(((ticks["bid"]<=0)|(ticks["ask"]<ticks["bid"])).sum())))
            if month=="202412":
                print(pair,"quote extraction complete",flush=True)
    finally:
        mt.shutdown()
    all_quotes = pd.concat(records,ignore_index=True)
    assert len(all_quotes)==len(g) and not all_quotes.duplicated(KEY).any()
    all_quotes.to_csv(OUT/"labels.csv.gz",index=False)
    (OUT/"tick-inventory.json").write_text(json.dumps(inventory,indent=2))


if __name__=="__main__":

    main()

