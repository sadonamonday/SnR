#property strict
#include <SnR/A1/ContextFeed.mqh>
#include "A1ContextSample.mqh"
int failures=0;
const datetime baseTime=D'2024.01.08 00:00';
void Check(bool ok,string label)
{
   if(!ok) failures++;
   Print(ok ? "PASS " : "FAIL ",label);
}
MqlRates Candle(datetime at,double h,double l,double c)
{
   MqlRates b={}; b.time=at; b.open=c; b.close=c; b.high=h; b.low=l;
   return b;
}
bool Hour(CA1Levels &book,int index,double price=0,double atr=10,bool support=true,int f=0)
{
   int sec=f==0 ? 3600 : 14400;
   MqlRates b=Candle(baseTime+index*sec,120,80,110);
   A1FrameView v={}; v.closed=b.time+sec; v.atr=atr; v.confirmed=price>0;
   v.event.high=!support; v.event.extreme_open=b.time; v.event.price=price; v.event.confirmed=v.closed;
   return book.Higher(f,b,v);
}
bool Quarter(CA1Levels &book,int index,double h,double l,double close,datetime cutoff=0)
{
   MqlRates b=Candle(baseTime+index*900,h,l,close);
   return book.Observe(b,b.time,b.time,cutoff) && book.Through(b.time+900);
}
void Geometry()
{
   CA1Levels book;
   A1Level z[],old[];
   bool ok=book.Init("EURUSD",A1_LEVEL_SWING,baseTime,110,false) && Hour(book,0,100) && book.Active(old);
   Check(ok && ArraySize(old)==1 && old[0].lower==97 && old[0].upper==103,"L1 H1 frozen half width");
   ok=Hour(book,1,0,50) && book.Active(z);
   Check(ok && z[0].atr==10 && z[0].lower==97 && z[0].age==1,"ATR drift leaves bounds fixed");
   ok=Hour(book,2,104) && book.Active(z);
   Check(ok && ArraySize(z)==1 && z[0].version==2 && z[0].lineage==old[0].lineage &&
         z[0].confirmed==baseTime+10800 && z[0].created==old[0].created && z[0].upper==107 &&
         old[0].upper==103 && z[0].age==0,"merge preserves immutable lineage prefix");
   ok=Hour(book,3,106,2) && book.Active(z);
   Check(ok && ArraySize(z)==2,"overlapping union above cap remains separate");
   ok=Hour(book,0,100,10,true,1) && book.Active(z);
   Check(ok && ArraySize(z)==3 && z[2].lower==96.5 && z[2].upper==103.5,"H4 independent width and book");
   book.Init("EURUSD",A1_LEVEL_SWING,baseTime,110,false);
   ok=Hour(book,0,100) && Hour(book,1,108) && Hour(book,2,104) && book.Active(z);
   Check(ok && ArraySize(z)==2 && z[1].created==baseTime+3600 && z[1].version==2,"oldest eligible centre wins equal distance");
   book.Init("EURUSD",A1_LEVEL_SWING,baseTime,110,false);
   ok=Hour(book,0,100);
   for(int i=1;i<100;i++) ok=ok && Hour(book,i);
   Check(ok && book.Active(z) && ArraySize(z)==1 && z[0].age==99,"swing survives 99 originating closes");
   Check(Hour(book,100) && book.Active(z) && ArraySize(z)==0,"expiry at 100 originating closes");
}
void Visits()
{
   CA1Levels book;
   A1Level a[],before[];
   book.Init("EURUSD",A1_LEVEL_SWING,baseTime,110,false);
   bool ok=Hour(book,0,100) && Hour(book,1,120,10,false);
   for(int i=8;i<16;i++) ok=ok && Quarter(book,i,111,109,110);
   for(int i=16;i<20;i++) ok=ok && Quarter(book,i,112,108,110);
   ok=ok && Quarter(book,20,110,101,102) && book.AtOpen(before);
   Check(ok && before[0].compression==2 && before[0].opposing_distance==20 && before[0].visits==0,"prior 4/8 TR compression and opposing distance");
   ok=Quarter(book,21,103,98,100) && Quarter(book,22,110,99,110) && book.Active(a) && book.AtOpen(before);
   Check(ok && a[0].visits==1 && a[0].bounces==1 && before[0].bounces==0 &&
      a[0].last_bounce==baseTime+23*900 && a[0].rejection_atr>0,"one multi-bar visit and causal bounce memory");
   ok=Quarter(book,23,110,96,109) && book.Active(a);
   Check(ok && a[0].visits==2 && a[0].reclaims==1 && a[0].bounces==1 && a[0].since_bounce==900,"pierced reclaim excluded from clean bounces");
   for(int i=24;i<28;i++) ok=ok && Quarter(book,i,110,101,110);
   Check(ok && book.Active(a) && a[0].visits==6 && a[0].bounces==5,"four touches do not retire a level");
   Check(Quarter(book,28,110,95,96) && book.Active(a) && a[0].penetrations==1,"adverse exit records penetration");
}
void Breaks()
{
   CA1Levels book;
   A1Break r[];
   A1Level z[];
   for(int end=42;end<=70;end+=28)
   {
      datetime limit=baseTime+16*3600;
      bool ok=book.Init("EURUSD",A1_LEVEL_SWING,baseTime,110,false) && Hour(book,0,100);
      for(int j=4;j<end-1;j++) ok=ok && Quarter(book,j,120,100,110,limit);
      Check(ok && Quarter(book,end-1,112,92,92,limit) && book.Active(z) && !ArraySize(z) &&
         book.Broken(r) && ArraySize(r)==(end==42 ? 1 : 0),"retire H1 support at 10:30 and 17:30");
   }
   datetime cutoff=baseTime+50*900;
   for(int test=0;test<5;test++)
   {
      bool support=test==1;
      book.Init("EURUSD",A1_LEVEL_SWING,baseTime,110,false);
      bool ok=Hour(book,0,support ? 100 : 120,10,support);
      for(int i=4;i<17;i++) ok=ok && Quarter(book,i,120,100,110,cutoff);
      datetime limit=test==2 ? baseTime+18*900+123 : (test==3 ? baseTime+18*900 : cutoff);
      double close=support ? 92 : (test==4 ? 127.99 : 128);
      ok=ok && Quarter(book,17,support ? 112 : 130,support ? 92 : 110,close,limit) && book.Broken(r);
      if(test>=3) { Check(ok && ArraySize(r)==0,test==3 ? "no break at cutoff" : "subthreshold close rejected"); continue; }
      Check(ok && ArraySize(r)==1 && r[0].bullish!=support && r[0].elapsed==0 &&
         r[0].broken==baseTime+18*900 && book.Active(z) && ArraySize(z)==0,"inclusive break creates a separate frozen candidate");
      if(test==0)
      {
         for(int i=18;i<33;i++) ok=ok && Quarter(book,i,130,120,128,cutoff);
         Check(ok && book.Broken(r) && ArraySize(r)==1 && r[0].elapsed==15 && r[0].original.upper==123 &&
               book.Active(z) && ArraySize(z)==0,"retests cannot manufacture flipped support");
         Check(Quarter(book,33,130,120,128,cutoff) && book.Broken(r) && !ArraySize(r),"sixteenth completed M15 expires candidate");
      }
      if(test==1) Check(Quarter(book,18,105,92,104,cutoff) && book.Broken(r) && !ArraySize(r),"wrong-side close cancels bearish break");
      if(test==2)
      {
         book.ExpireCutoff(limit-1);
         Check(book.Broken(r) && ArraySize(r)==1,"still pending one second before early cutoff");
         book.ExpireCutoff(limit);
         Check(book.Broken(r) && !ArraySize(r),"cutoff cancels between M15 boundaries");
      }
   }
}
void Periods()
{
   CA1Levels book;
   A1Level z[],saved[];
   book.Init("EURUSD",A1_LEVEL_ROLLING_24,baseTime,110,false);
   bool ok=true;
   for(int i=0;i<23;i++) ok=ok && Hour(book,i);
   Check(ok && book.Active(z) && !ArraySize(z),"L2 waits for 24 completed hours");
   ok=Hour(book,23) && book.Active(saved) && Hour(book,24,0,20) && book.Active(z);
   Check(ok && ArraySize(z)==2 && z[0].atr==10 && z[0].id==saved[0].id,"unchanged rolling price freezes original ATR");
   MqlRates b=Candle(baseTime+25*3600,122,80,110);
   A1FrameView v={}; v.atr=5; v.closed=b.time+3600;
   Check(book.Higher(0,b,v) && book.Active(z) && ArraySize(z)==2 && z[1].version==2 &&
      z[1].upper==123.5 && z[1].confirmed==v.closed && saved[0].upper==123,"only changed rolling extreme replaced");
   book.Init("EURUSD",A1_LEVEL_SWING,baseTime-7*3600,110,false);
   ok=true;
   for(int i=-28;i<68;i++)
   {
      ok=ok && Quarter(book,i,112,108,110);
      if(i==3) ok=ok && Hour(book,0);
      if(i==62) Check(ok && book.Active(z,true) && !ArraySize(z),"sessions unpublished before final bar");
      if(i==63) Check(ok && book.Active(z,true) && ArraySize(z)==2 && z[0].kind==L3_NEW_YORK,"New York publishes separately at 16 local");
   }
   Check(ok && book.Active(z) && !ArraySize(z) && book.Active(z,true) && ArraySize(z)==6 &&
         z[2].kind==L3_FX_DAY && z[4].kind==L3_LONDON && z[4].atr==10,"L3 day and sessions are context by default");
   book.Init("EURUSD",A1_LEVEL_PREVIOUS_DAY,baseTime,110,false);
   ok=Hour(book,0);
   for(int i=32;i<68;i++) if(i!=42) ok=ok && Quarter(book,i,112,108,110);
   Check(ok && book.Active(z) && !ArraySize(z),"skip partial origin day and gapped sessions");
   for(int day=1;day<=2;day++)
      for(int i=32;i<68;i++) ok=ok && Quarter(book,day*96+i,112,108,110);
   Check(ok && book.Active(z) && ArraySize(z)==6 && z[0].version==2,"completed session replacement advances version");
}
void PivotParity()
{
   CA1Levels book;
   SnrFrame frame;
   CSnrZoneBook native;
   bool ok=book.Init("EURUSD",A1_LEVEL_PIVOT_ZONE,baseTime,1.06774,false) &&
      frame.Init("EURUSD",PERIOD_H1,baseTime,1.06774) && native.Init("EURUSD",PERIOD_H1);
   int seen=0;
   for(int i=0;i<64 && ok;i++)
   {
      MqlRates b=Candle(baseTime+i*3600,sampleOHLC[i][1],sampleOHLC[i][2],sampleOHLC[i][3]);
      b.open=sampleOHLC[i][0];
      A1FrameView v={}; v.closed=b.time+3600;
      SnrFrameClose c;
      double lo=b.close,hi=b.close;
      ok=frame.Advance(b,v.closed,false,c);
      if(c.pivot_low || c.pivot_high) ok=ok && frame.RecentRange(c.pivot_index,c.index,lo,hi);
      SnrZoneView views[];
      A1Level active[];
      ok=ok && native.ApplyClose(c,b.close,lo,hi) && native.Snapshot(views) && book.Higher(0,b,v) &&
         book.Active(active) && ArraySize(views)==ArraySize(active);
      for(int j=0;j<ArraySize(views) && ok;j++)
      {
         bool found=false;
         for(int k=0;k<ArraySize(active);k++)
            if(active[k].lineage==views[j].id && active[k].version==views[j].version &&
               active[k].lower==views[j].lower && active[k].upper==views[j].upper && active[k].age==views[j].age)
               found=true;
         ok=found; seen++;
      }
   }
   Check(ok && seen>0,"L0 native pivot book parity across 64 H1 boundaries");
}
bool FeedReplay(int bars,string &prefix,int &seen)
{
   CA1ContextFeed feed;
   feed.pair="EURUSD";
   SnrOffsetInterval uk[1],ny[1];
   uk[0].from_utc=baseTime-86400; uk[0].until_utc=baseTime+5*86400; uk[0].offset_seconds=0;
   ny[0]=uk[0]; ny[0].offset_seconds=-5*3600;
   ArrayResize(feed.windows,4);
   for(int d=0;d<4;d++)
   {
      feed.windows[d].date=baseTime+(d-1)*86400;
      feed.windows[d].open=feed.windows[d].date+5*3600;
      feed.windows[d].end=feed.windows[d].open+86400;
      feed.windows[d].cutoff=0;
   }
   if(!feed.Configure(A1_LEVEL_SWING,uk,ny) || !feed.SeedFrames(1.06774,baseTime)) return false;
   A1Thresholds config={1,.8,25,20,.05};
   prefix=""; seen=0;
   for(int i=0;i<bars;i++)
   {
      datetime start=baseTime+i*3600;
      MqlRates hour=Candle(start,sampleOHLC[i][1],sampleOHLC[i][2],sampleOHLC[i][3]);
      hour.open=sampleOHLC[i][0];
      for(int q=0;q<4;q++)
      {
         MqlRates batch[3];
         datetime due[3]={};
         batch[0]=hour; batch[0].time=start+q*900;
         due[0]=batch[0].time+900;
         if(q==3) { batch[1]=hour; due[1]=due[0]; }
         string reason;
         if(!feed.ApplyClosed(due[0],due,batch,config,false,reason)) return false;
         A1Level active[],prior[];
         if(!feed.levels.Active(active) || !feed.levels.AtOpen(prior)) return false;
         for(int j=0;j<ArraySize(prior);j++) if(prior[j].confirmed>batch[0].time) return false;
         if(i>=40) continue;
         prefix+=IntegerToString(due[0])+"|";
         for(int j=0;j<ArraySize(active);j++)
         {
            A1Level z=active[j];
            if(z.kind!=L1_SWING || z.confirmed>due[0]) return false;
            prefix+=z.id+"/"+A1Number(z.lower)+"/"+A1Number(z.upper)+"/"+IntegerToString(z.visits)+"/"+IntegerToString(z.bounces)+"|";
            seen++;
         }
      }
   }
   return true;
}
int OnStart()
{
   Geometry(); Visits(); Breaks(); Periods(); PivotParity();
   string full,shorter;
   int n,m;
   Check(FeedReplay(64,full,n) && FeedReplay(40,shorter,m) && n>0 && n==m && full==shorter,
         "A1 feed truncated 160 M15 snapshots match full prefix with no same-bar lookahead");
   PrintFormat("fixture failures: %d",failures);
   return failures;
}
