from pathlib import Path
from datetime import datetime,date,timedelta,timezone
from zoneinfo import ZoneInfo
from collections import defaultdict,Counter
import json,math,statistics,hashlib
import numpy as np
from scipy import stats
ROOT=Path(__file__).resolve().parents[2];OUT=ROOT/'results/statistical-assessment';NY=ZoneInfo('America/New_York')
trades=json.loads((ROOT/'results/session-analysis/trades.json').read_text())
trades.sort(key=lambda t:(t['exit_utc'],int(t['entry_order'])))
r=np.array([t['realised_R'] for t in trades]);cash=np.array([t['net'] for t in trades]);N=len(r)
days=[date(2023,1,1)+timedelta(days=i) for i in range(731) if (date(2023,1,1)+timedelta(days=i)).weekday()<5]
assert days[-1]==date(2024,12,31)
byday=defaultdict(list)
for i,t in enumerate(trades):
 d=datetime.fromisoformat(t['entry_utc']).astimezone(NY).date();exitdate=datetime.fromisoformat(t['exit_utc']).astimezone(NY).date();assert d==exitdate
 byday[d].append(i)
def aggregate(indices):
 ix=np.array(indices,dtype=int)
 return [float(r[ix].sum()),len(ix),float(np.maximum(cash[ix],0).sum()),float(-np.minimum(cash[ix],0).sum())]
daily=np.array([aggregate(byday[d]) for d in days]);weeks=defaultdict(list)
for d in days:weeks[d-timedelta(days=d.weekday())].extend(byday[d])
weekly=np.array([aggregate(ix) for ix in weeks.values()])
SE=r.std(ddof=1)/np.sqrt(N);mean=r.mean();sd=r.std(ddof=1)
result={'sample':{'n':N,'net':float(cash.sum()),'mean_R':float(mean),'median_R':float(np.median(r)),'sample_SD_R':float(sd),'iid_SE_R':float(SE),'weekdays':len(days),'active_days':sum(bool(ix) for ix in byday.values()),'calendar_week_blocks':len(weekly),'active_weeks':int(sum(weekly[:,1]>0))},'iid_CI':{str(level):[float(v) for v in stats.t.interval(level,df=N-1,loc=mean,scale=SE)] for level in [.9,.95]}}
B=50000;seed=20261206;rng=np.random.default_rng(seed)
def bootstrap(data,length=1):
 n=len(data);ex=[];pf=[]
 for _ in range(B//1000):
  if length==1:ix=rng.integers(0,n,size=(1000,n))
  else:
   starts=rng.integers(0,n-length+1,size=(1000,math.ceil(n/length)))
   ix=(starts[:,:,None]+np.arange(length)).reshape(1000,-1)[:,:n]
  total=data[ix].sum(axis=1);assert np.all(total[:,1]>0) and np.all(total[:,3]>0)
  ex.extend(total[:,0]/total[:,1]);pf.extend(total[:,2]/total[:,3])
 ex=np.array(ex);pf=np.array(pf)
 return {'replicates':B,'expectancy_SE':float(ex.std(ddof=1)),'variance_ratio_to_iid':float(ex.var(ddof=1)/SE**2),'expectancy_CI':{str(c):np.quantile(ex,[(1-c)/2,(1+c)/2]).tolist() for c in [.9,.95]},'PF_CI':{str(c):np.quantile(pf,[(1-c)/2,(1+c)/2]).tolist() for c in [.9,.95]}}
result['bootstrap_seed']=seed;result['bootstrap']={'day':bootstrap(daily),'week':bootstrap(weekly),'two_week_moving':bootstrap(weekly,2)}
def performance(ts):
 x=np.array([t['realised_R'] for t in ts]);c=np.array([t['net'] for t in ts]);pos=np.maximum(c,0).sum();neg=-np.minimum(c,0).sum()
 return {'n':len(ts),'net':round(float(c.sum()),2),'pf':float(pos/neg) if neg else None,'win_pct':float(100*(c>0).mean()),'mean_R':float(x.mean())}
result['long_short']={p+' / '+s:performance([t for t in trades if t['pair']==p and t['side']==s]) for p in sorted(set(t['pair'] for t in trades)) for s in ['buy','sell']}
result['leave_one_pair_out']={p:performance([t for t in trades if t['pair']!=p]) for p in sorted(set(t['pair'] for t in trades))}
pairs=[(a,b) for ix in byday.values() for k,a in enumerate(ix) for b in ix[k+1:]]
a=np.array([x[0] for x in pairs]);b=np.array([x[1] for x in pairs]);symx=np.r_[r[a],r[b]];symy=np.r_[r[b],r[a]]
active=[ix for ix in byday.values() if ix];g=len(active);sizes=np.array([len(ix) for ix in active]);groupmeans=np.array([r[ix].mean() for ix in active])
msb=np.sum(sizes*(groupmeans-mean)**2)/(g-1);msw=sum(np.sum((r[ix]-r[ix].mean())**2) for ix in active)/(N-g);n0=(N-np.sum(sizes**2)/N)/(g-1);icc=(msb-msw)/(msb+(n0-1)*msw)
loss=cash<0
def streak(x):
 maximum=current=0
 for value in x:
  current=current+1 if value else 0;maximum=max(maximum,current)
 return maximum
observed_streak=streak(loss);both=int(np.sum(loss[a]&loss[b]));permrng=np.random.default_rng(seed+1);perm_streak=[];perm_both=[]
for _ in range(20000):
 shuffled=permrng.permutation(loss);perm_streak.append(streak(shuffled));perm_both.append(int(np.sum(shuffled[a]&shuffled[b])))
result['dependence']={'active_days':g,'multi_trade_days':int(sum(sizes>1)),'max_trades_per_day':int(sizes.max()),'within_day_pairs':len(pairs),'symmetric_same_day_Pearson_R':float(np.corrcoef(symx,symy)[0,1]),'oneway_day_ICC':float(icc),'lag1_close_order_R_correlation':float(np.corrcoef(r[:-1],r[1:])[0,1]),'same_day_both_loss_pairs':both,'same_day_both_loss_fraction':both/len(pairs),'permutation_mean_both_loss_fraction':float(np.mean(perm_both)/len(pairs)),'permutation_p_both_loss_ge':float((1+sum(x>=both for x in perm_both))/(20001)),'max_consecutive_losses':observed_streak,'permutation_median_max_loss_run':float(np.median(perm_streak)),'permutation_95pct_max_loss_run':float(np.quantile(perm_streak,.95)),'permutation_p_run_ge':float((1+sum(x>=observed_streak for x in perm_streak))/20001),'losing_active_days':int(sum(cash[ix].sum()<0 for ix in active)),'permutations':20000}
# Daily CLOSED BALANCE returns; not an observed mark-to-market equity series.
daynet=daily[:,2]-daily[:,3];prior=100000+np.r_[0,np.cumsum(daynet)[:-1]];returns=daynet/prior
result['balance_sharpe']={'annualization_days':252,'risk_free_daily':0,'n_weekdays':len(returns),'mean_daily_return':float(returns.mean()),'sample_SD_daily_return':float(returns.std(ddof=1)),'annualized':float(np.sqrt(252)*returns.mean()/returns.std(ddof=1)),'observed_daily_equity_available':False}
result['sample_size']={}
for sides in [1,2]:
 for power in [.8,.9]:
  z=stats.norm.ppf(1-.05/sides)+stats.norm.ppf(power);n=math.ceil(z*z*sd*sd/(mean*mean))
  result['sample_size'][f'{sides}_sided_power_{power}']={'iid_trades':n,'additional_over_157':n-N,'weekly_variance_adjusted_illustration':math.ceil(n*result['bootstrap']['week']['variance_ratio_to_iid'])}
result['sample_size']['effect_SD_units']=float(mean/sd)
(OUT/'statistics.json').write_text(json.dumps(result,indent=2))
(OUT/'daily-balance.json').write_text(json.dumps([{'date':str(d),'trades':int(daily[i,1]),'net_ZAR':round(float(daynet[i]),2),'closing_balance':round(float(prior[i]+daynet[i]),2),'return':float(returns[i])} for i,d in enumerate(days)],indent=2))
print(json.dumps(result,indent=2))
