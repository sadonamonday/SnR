"""Replay the frozen, schedule-verified UTC bid bars exported by capture_bars.py."""
from pathlib import Path
import hashlib
import json
import numpy as np
import pandas as pd

OUT = Path(__file__).resolve().parent
EDGE = OUT.parents[1] / "entry-edge-study"
INPUT = EDGE / "input"
KEY = ["pair", "decision"]
PAIRS = pd.read_csv(INPUT / "pairs.txt", sep="\t", names=["pair","origin","prev"]).set_index("pair")
METHODS = ["S0","S1","S2","S3"]


def bars(pair, sec):
    names = ["open_utc","server","open","high","low","close","volume","spread","real","gap"]
    df = pd.read_csv(INPUT / f"{pair}-{sec}.txt", sep="\t", names=names)
    assert df.open_utc.iloc[0] == PAIRS.loc[pair,"origin"]
    assert df.open_utc.diff().iloc[1:].ge(sec).all()
    df["decision"] = df.open_utc + sec
    return df


def wilder(values):
    result = np.full(len(values), np.nan)
    if len(result) >= 14:
        result[13] = np.mean(values[:14])
        for i in range(14, len(values)):
            result[i] = result[i-1] + (values[i] - result[i-1]) / 14
    return result


def atr(df, previous):
    prior = np.r_[previous, df.close.values[:-1]]
    return wilder(np.maximum(df.high,prior).values - np.minimum(df.low,prior).values)


def structure(history, i):
    high, low = history
    if min(len(high), len(low)) < 2 or min(high[-2][0],low[-2][0]) <= i-100:
        return np.nan
    h = np.sign(high[-1][1] - high[-2][1])
    l = np.sign(low[-1][1] - low[-2][1])
    return h if h == l else 0


def replay(df, pair, sec):
    l,r = (5,3) if sec == 14400 else (3,2)
    high,low,close,opening,time = (df[k].values for k in ["high","low","close","open","open_utc"])
    vol = atr(df, PAIRS.loc[pair,"prev"])
    up,down = np.diff(high,prepend=high[0]), -np.diff(low,prepend=low[0])
    plus = wilder(np.where((up>down)&(up>0),up,0))
    minus = wilder(np.where((down>up)&(down>0),down,0))
    dx = np.divide(100*abs(plus-minus),plus+minus,out=np.zeros(len(df)),where=(plus+minus)!=0)
    adx = np.r_[np.full(13,np.nan),wilder(dx[13:])]
    ema = df.close.ewm(span=20,adjust=False).mean().diff(4) / vol
    x = np.arange(20)-9.5
    # Centre prices before dot product to preserve zero slope on a flat window.
    slope = df.close.rolling(20).apply(lambda v: (v-v[0]) @ x / (x @ x), raw=True)
    ratio = vol / pd.Series(vol).shift().rolling(20).mean()
    feat = pd.DataFrame(dict(pair=pair,frame=sec,decision=time+sec,warm=np.arange(len(df))>=250,
                             atr=vol,atr_ratio=ratio,contraction=ratio<1,expansion=ratio>1,
                             ema_slope=ema,adx=adx,ols_slope=slope,ols_atr=slope/vol,
                             S2=np.sign(ema),S3=np.sign(slope)))
    records = []
    histories = [[[],[]],[[],[]]]
    states = np.full((len(df),2),np.nan)
    side = None

    def confirm(method, side, p, price, threshold):
        history = histories[method][side]
        history.append((p,price))
        del history[:-2]
        records.append((pair,sec,"S"+str(method),["high","low"][side],int(time[p]),
                        price,threshold,int(time[i]+sec),i-p,(time[i]-time[p])/3600))

    for i in range(len(df)):
        p = i-r
        if p >= l:
            if high[p] > max(high[p-l:p].max(), high[p+1:i+1].max()):
                confirm(0,0,p,high[p],np.nan)
            if low[p] < min(low[p-l:p].min(), low[p+1:i+1].min()):
                confirm(0,1,p,low[p],np.nan)
        if vol[i] > 0:
            if side is None:
                side = int(close[i]<opening[i])
                extreme = high[i] if side == 0 else low[i]
                candidate,threshold = i,vol[i]
            price = high[i] if side == 0 else low[i]
            sign = 1 if side == 0 else -1
            if sign*(price-extreme)>0:
                extreme,candidate,threshold = price,i,vol[i]
            if sign*(extreme-close[i]) >= threshold:
                confirm(1,side,candidate,extreme,threshold)
                side = 1-side
                extreme,candidate,threshold = close[i],i,vol[i]
        states[i] = [structure(h,i) for h in histories]
    feat[["S0","S1"]] = states
    complete = feat[["atr_ratio","adx","S1","S2","S3"]].notna().all(axis=1)
    agree = (feat.S1==feat.S2)&(feat.S2==feat.S3)&(feat.adx>=25)
    feat["regime"] = np.select([~complete,ratio<=0.8,agree&(feat.S1==1),agree&(feat.S1==-1),
                                feat.adx<20],["uncertain","compression","bullish","bearish","ranging"],
                               default="uncertain")
    events = pd.DataFrame(records,columns=["pair","frame","method","side","extreme_bar_open",
                         "price","frozen_threshold","confirmed","delay_bars","delay_hours"])
    return feat, events


def grid(pair,frames):
    calendar = (INPUT/"profile.txt").read_text().splitlines()
    m = bars(pair,900)
    m["atr"] = atr(m, PAIRS.loc[pair,"prev"])
    t = m.decision
    windows = {}
    for line in calendar:
        row = line.split("\t")
        if row[0]=="O":
            a,b,server,uk,ny = map(int,row[1:6])
            mask = (t>=a)&(t<b)
            m.loc[mask,["offset","uk","ny"]] = [server,uk,ny]
        if row[:2]==["W",pair]:
            date,start,end,cut = map(int,row[2:6])
            assert date not in windows
            windows[date] = (start,end,cut)
    ny = (t+m.ny).astype("int64")
    uk = (t+m.uk).astype("int64")
    civil = ny//86400*86400
    # The profile intentionally has dates with no open interval.
    window = pd.DataFrame([windows[d] for d in civil],columns=["start","end","cut"])
    m["flatten"] = np.minimum(civil + 60300 - m.ny,window.end-900)
    m["cutoff"] = np.minimum(civil+57600-m.ny,m.flatten)
    m["cutoff"] = np.minimum(m.cutoff,window.cut.where(window.cut>0,m.cutoff))
    session = ((uk%86400>=28800)&(uk%86400<61200)&((uk//86400+3)%7<5)) | (ny%86400>=28800)
    valid = (m.index>=250)&((ny//86400+3)%7<5)&session&(t>=window.start)&(t<m.cutoff)
    g = m.loc[valid,["decision","atr","offset","cutoff","flatten"]].copy()
    for frame in frames:
        sec = frame.frame.iloc[0]
        source = frame.loc[frame.warm,["decision"]+METHODS+["regime"]].add_suffix(f"_{sec}")
        g = pd.merge_asof(g,source,left_on="decision",right_on=f"decision_{sec}").dropna(subset=[f"decision_{sec}"])
    g["pair"] = pair
    return g


def main():
    features,events,grids = [],[],[]
    for pair in PAIRS.index:
        frames = []
        for sec in [3600,14400]:
            df = bars(pair,sec)
            f,e = replay(df,pair,sec)
            cut = 1704067200
            fp,ep = replay(df[df.decision<=cut].copy(),pair,sec)
            pd.testing.assert_frame_equal(fp,f[f.decision<=cut],check_exact=True)
            pd.testing.assert_frame_equal(ep,e[e.confirmed<=cut],check_exact=True)
            frames.append(f)
            features.append(f)
            events.append(e)
        grids.append(grid(pair,frames))
    g = pd.concat(grids,ignore_index=True)
    assert not g.duplicated(KEY).any()
    # Exact native alignment population, directions, calendar and M15 ATR.
    native = pd.read_csv(EDGE/"output/full-features.txt",sep="\t",header=None,
                         usecols=[1,2,3,6,20,21])
    native.columns = ["pair","side","decision","atr","flatten","cutoff"]
    aligned = g[(g.S0_3600.abs()==1)&(g.S0_3600==g.S0_14400)]
    merged = aligned.merge(native,on=KEY,how="outer",validate="one_to_one",indicator=True)
    assert merged._merge.eq("both").all(),merged._merge.value_counts()
    assert np.array_equal(merged.S0_3600==1,merged.side=="buy")
    for field in ["atr","flatten","cutoff"]:
        assert np.allclose(merged[field+"_x"],merged[field+"_y"],rtol=0,atol=1e-10)
    for name,df in [("features",pd.concat(features)),("swings",pd.concat(events)),("opportunities",g)]:
        df.to_csv(OUT/f"{name}.csv.gz",index=False)
    evidence = dict(prefix_cut_utc=cut,prefix_pairs=7,prefix_frames=14,native_aligned=len(merged),
                    eligible=len(g),protocol_sha256=hashlib.sha256((OUT/"protocol.md").read_bytes()).hexdigest())
    (OUT/"verification.json").write_text(json.dumps(evidence,indent=2))
    print(evidence)


if __name__=="__main__":
    main()

