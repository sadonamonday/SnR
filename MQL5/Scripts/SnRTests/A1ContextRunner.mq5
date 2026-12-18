#property strict
#include <SnR/A1/ContextFeed.mqh>
#include "A1ContextSample.mqh"

int failures=0;
A1Thresholds fixtureThresholds={1,.80,25,20,.05};
void Check(bool ok,string label)
{
   Print(ok ? "PASS " : "FAIL ",label);
   if(!ok) failures++;
}
bool Near(double a,double b) { return MathAbs(a-b)<1e-11; }
MqlRates Bar(datetime open,double o,double h,double l,double c)
{
   MqlRates b={}; b.time=open; b.open=o; b.high=h; b.low=l; b.close=c; return b;
}
void Regimes()
{
   Check(A1Classify(.8,40,.1,fixtureThresholds)==REG_COMPRESSION,"compression precedes trend at equality");
   Check(A1Classify(.8,EMPTY_VALUE,.1,fixtureThresholds)==REG_UNKNOWN,"missing precedes compression");
   Check(A1Classify(1,25,.05,fixtureThresholds)==REG_BULLISH_TREND,"inclusive bullish thresholds");
   Check(A1Classify(1,25,-.05,fixtureThresholds)==REG_BEARISH_TREND,"inclusive bearish thresholds");
   Check(A1Classify(1,19.99,-.0499,fixtureThresholds)==REG_RANGE,"strict range interior");
   Check(A1Classify(1,20,0,fixtureThresholds)==REG_TRANSITIONAL && A1Classify(1,19,.05,fixtureThresholds)==REG_TRANSITIONAL,"strict range edges");
   Check(A1ThresholdsValid(fixtureThresholds),"default thresholds");
   A1Thresholds bad=fixtureThresholds; bad.range_adx=bad.trend_adx;
   Check(!A1ThresholdsValid(bad),"overlapping thresholds rejected");
}
void SeedAudit()
{
   MqlRates bars[5];
   bars[0]=Bar(100,1.0001,1.0012,1,1.0011);
   bars[1]=Bar(110,1.0011,1.003,1.001,1.0029);
   bars[2]=Bar(120,1.0025,1.0026,1.001,1.0018);
   bars[3]=Bar(130,1.0018,1.0022,1.0017,1.0019);
   bars[4]=Bar(140,1.0021,1.0028,1.002,1.0027);
   for(int mode=0;mode<2;mode++)
   {
      InpA1SwingSeed=(A1SwingSeed)mode;
      CA1Swings engine;
      A1Swing e={};
      bool ok=true;
      for(int i=0;i<5;i++)
      {
         bool hit=engine.Advance(i,bars[i],bars[i].time+10,.001,e);
         ok=ok && hit==(i==2 || i==4);
         if(i==2) ok=ok && e.high && e.price==1.003 && e.counter_price==1.001 &&
                        e.counter_index==2 && e.counter_time==120;
      }
      Check(ok && !e.high && e.price==(mode ? 1.001 : 1.0017) && e.index==(mode ? 2 : 3),
            "audit swing "+EnumToString(InpA1SwingSeed));
   }
   CA1Swings engine;
   A1Swing e={};
   MqlRates bar=Bar(100,1,1.003,.999,1.001);
   bool ok=engine.Advance(0,bar,110,.001,e) && e.high && !e.counter_price;
   bar=Bar(110,1.0015,1.003,1.0014,1.0025);
   Check(ok && engine.Advance(1,bar,120,.001,e) && !e.high && e.index==0 && e.price==1.001,
      "same-bar reversal seeds close without reusing low");
}
void Swings()
{
   CA1Swings s;
   A1Swing e={};
   MqlRates b=Bar(100,9,10,8,9.5);
   Check(!s.Advance(0,b,110,2,e),"high search seeded");
   b=Bar(110,10,12,5,11); Check(!s.Advance(1,b,120,3,e),"higher extreme refreezes");
   b=Bar(120,11,12,3,10); Check(!s.Advance(2,b,130,1,e),"equal extreme retains threshold");
   b=Bar(130,10,11,1,9);
   Check(s.Advance(3,b,140,2,e) && e.high && e.extreme_open==110 && e.price==12 &&
      e.threshold==3 && e.confirmed==140,"inclusive confirmation with earlier timestamp and frozen threshold");
   A1Swing saved=e;
   b=Bar(140,10,13,10,11);
   Check(s.Advance(4,b,150,1,e) && !e.high && e.price==1 && e.extreme_open==130 &&
      e.threshold==2 && saved.price==12,"opposite candidate uses confirmation low");
   Check(s.Direction(4)==A1_UNKNOWN,"insufficient confirmed swings");
   b=Bar(150,11,14,10,12); s.Advance(5,b,160,1,e);
   b=Bar(160,12,13,11,12); s.Advance(6,b,170,1,e);
   Check(s.Direction(6)==A1_BULLISH && s.Direction(101)==A1_UNKNOWN,"strict rising and 100-bar extreme expiry");
}

bool Same(const A1FrameView &a,const A1FrameView &b)
{
   return a.closed==b.closed && a.bars==b.bars && a.atr==b.atr && a.ema==b.ema &&
      a.ema_slope==b.ema_slope && a.ols==b.ols && a.ols_atr==b.ols_atr && a.adx==b.adx &&
      a.ratio==b.ratio && a.swing==b.swing && a.ema_dir==b.ema_dir && a.regression==b.regression &&
      a.regime==b.regime && a.confirmed==b.confirmed && (!a.confirmed ||
      (a.event.extreme_open==b.event.extreme_open && a.event.confirmed==b.event.confirmed &&
       a.event.counter_price==b.event.counter_price && a.event.high==b.event.high && a.event.price==b.event.price && a.event.threshold==b.event.threshold));
}
void Replay()
{
   CA1Frame full,shortRun;
   full.Seed(1.06774); shortRun.Seed(1.06774);
   bool parity=true,causal=true,available=true;
   int n=0;
   A1FrameView prefix[40];
   for(int i=0;i<64;i++)
   {
      MqlRates b=Bar(1672653600+3600*i,sampleOHLC[i][0],sampleOHLC[i][1],sampleOHLC[i][2],sampleOHLC[i][3]);
      datetime end=b.time+3600;
      causal=causal && !full.Advance(b,3600,end-1,fixtureThresholds) && full.Advance(b,3600,end,fixtureThresholds) && !full.Advance(b,3600,end,fixtureThresholds);
      if(i<40) prefix[i]=full.view;
      if(full.view.confirmed)
      {
         A1Swing e=full.view.event;
         parity=parity && n<ArrayRange(auditSwing,0) && (int)e.high==(int)auditSwing[n][0] &&
            e.extreme_open==(datetime)auditSwing[n][1] && Near(e.price,auditSwing[n][2]) &&
            Near(e.threshold,auditSwing[n][3]) && e.confirmed==(datetime)auditSwing[n][4];
         n++;
      }
      if(i<33) available=available && full.view.regime==REG_UNKNOWN;
   }
   for(int i=0;i<40;i++)
   {
      MqlRates b=Bar(1672653600+3600*i,sampleOHLC[i][0],sampleOHLC[i][1],sampleOHLC[i][2],sampleOHLC[i][3]);
      causal=causal && shortRun.Advance(b,3600,b.time+3600,fixtureThresholds) && Same(prefix[i],shortRun.view);
   }
   Check(causal,"forming and duplicate bars rejected; 40-row truncated replay equals full prefix");
   Check(parity && n==ArrayRange(auditSwing,0),"0.10 closed-prefix swing oracle");
   Check(available,"unknown until prior 20 ATR readings exist");
   A1FrameView v=full.view;
   Check(Near(v.atr,.001853486815982569) && Near(v.ratio,.9398128232575819),"Phase 1 ATR and preceding mean");
   Check(Near(v.adx,17.592131766025915) && Near(v.ema_slope,.2996442729473477/4),"Phase 1 ADX and revised per-bar EMA slope");
   Check(Near(v.ols,.00007562406015037586) && Near(v.ols_atr,.04080097009499692),"Phase 1 OLS measurements");
   Check(v.swing==A1_BEARISH && v.regression==A1_BULLISH && v.ema_dir==A1_BULLISH &&
      v.regime==REG_TRANSITIONAL,"independent classifications");
   CA1Frame flat; flat.Seed(10);
   for(int i=0;i<101;i++)
   {
      MqlRates b=Bar(100+i*14400,10,10,10,10);
      flat.Advance(b,14400,b.time+14400,fixtureThresholds);
   }
   Check(flat.view.regime==REG_UNKNOWN && flat.view.swing==A1_UNKNOWN,"zero ATR remains unknown");
}
void Boundaries()
{
   CA1ContextFeed feed;
   feed.pair="EURUSD";
   feed.SeedFrames(10);
   datetime end=28800;
   MqlRates b[3];
   datetime due[3]={28800,28800,28800};
   for(int f=0;f<3;f++) b[f]=Bar(end-feed.seconds[f],10,11,9,10);
   string why;
   A1FrameView h4,h1;
   bool ok=feed.ApplyClosed(end,due,b,fixtureThresholds,true,why);
   feed.Snapshot(h4,h1);
   Check(ok && h4.closed==end && h1.closed==end && feed.frames[0].cursor==1,
         "simultaneous H4 H1 M15 boundary views");
   due[0]=end+900; due[1]=0; due[2]=0;
   b[0]=Bar(end,10,11,9,10);
   ok=feed.ApplyClosed(end+900,due,b,fixtureThresholds,true,why);
   feed.Snapshot(h4,h1);
   Check(ok && h4.closed==end && h1.closed==end && h4.bars==1 && h1.bars==1,
         "intervening M15 uses prior completed frames");
}
int OnStart()
{
   Regimes(); SeedAudit(); Swings(); Replay(); Boundaries();
   PrintFormat("fixture failures: %d",failures);
   return failures;
}


