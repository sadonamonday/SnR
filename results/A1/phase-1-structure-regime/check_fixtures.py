"""Focused swing availability, threshold freeze, boundary and quote arithmetic fixtures."""
import numpy as np
import pandas as pd
from features import replay
from quotes import attach

sec = 3600
n = 20
from features import PAIRS
p = "EURUSD"
base = PAIRS.loc[p,"prev"]
bars = pd.DataFrame(dict(open_utc=np.arange(n)*sec,open=base,high=base+.001,
                         low=base-.001,close=base))
bars.loc[14,"high"] += .015
bars.loc[14,"close"] = bars.loc[14,"high"]-.0001
f,_ = replay(bars,p,sec)
threshold = f.atr.iloc[14]
price = bars.high.iloc[14]
bars.loc[15:16,["open","high","low","close"]] = [price-.001,price-.0002,price-threshold*10,price-threshold*0.8]
bars.loc[16,"close"] = price-threshold*1.1
changed,events = replay(bars,p,sec)
assert changed.atr.iloc[16] > price-bars.close.iloc[16] > threshold
s = events[(events.method=="S1")&(events.extreme_bar_open==14*sec)&(events.side=="high")].iloc[0]
assert s.frozen_threshold==threshold and s.price==price and s.confirmed==17*sec
_,before = replay(bars.iloc[:16],p,sec)
assert not ((before.method=="S1")&(before.extreme_bar_open==14*sec)).any()
# At exact decision-ms the bid and ask are deliberately different from the entry.
g = pd.DataFrame([dict(pair=p,decision=1000,offset=0,cutoff=2000,flatten=5000,atr=2.)])
ticks = np.array([(1000000,5.,6.),(1000001,10.,12.),(4600001,14.,18.),(5000001,20.,23.)],
                 dtype=[("time_msc","i8"),("bid","f8"),("ask","f8")])
q = attach(g,ticks).iloc[0]
assert q.entry_ms==1000001 and q.exec_long_1h==1 and q.exec_short_1h==-4
assert q.gross_long_1h==2.5 and q.status_EOD=="stale_exit" and q.status_2h=="past_flatten"
print("Frozen threshold, extreme price, availability and executable quote fixtures passed.")


