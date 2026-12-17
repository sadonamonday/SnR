#ifndef SNR_TESTER_FEED
#define SNR_TESTER_FEED
#include "Analytics.mqh"
#include "Sessions.mqh"
struct SnrTesterWindow
{
   datetime date,open,end,cutoff;
};
class CSnrTesterFrame
{
public:
   CSnrMarketSeries data;
   SnrExpectedBar bars[];
   int cursor;
   bool Range(datetime first,int count,int seconds)
   {
      int n=ArraySize(bars);
      if(count<=0 || count>10000000 || first<=0 || (n>0 && first<bars[n-1].open_utc+seconds) ||
         ArrayResize(bars,n+count,4096)!=n+count) return false;
      for(int i=0;i<count;i++)
      {
         bars[n+i].open_utc=(datetime)((long)first+i*(long)seconds);
         bars[n+i].verified_gap_before=i==0 && n>0 && first!=bars[n-1].open_utc+seconds;
      }
      return true;
   }
   bool Read(datetime utc,MqlRates &bar,string &why)
   {
      MqlRates one[];
      if(!data.ReadClosed(cursor,1,utc,one,why)) return false;
      bar=one[0]; return true;
   }
};
class CSnrTesterFeed
{
public:
   CSnrAnalytics analytics;
   CSnrTesterFrame frames[3];
   string pair,mapped;
   double fee,slippage;
   SnrTesterWindow windows[];
   SnrSignal signal;
   bool initialized;
   int entry_cutoff_minutes;
   CSnrTesterFeed(void) { initialized=false; entry_cutoff_minutes=960; }
   bool Init(const SnrOffsetInterval &offset[])
   {
      if(StringLen(mapped)==0 || !SymbolSelect(mapped,true)) return false;
      ENUM_TIMEFRAMES periods[3]={PERIOD_M15,PERIOD_H1,PERIOD_H4};
      string why;
      for(int i=0;i<3;i++)
      {
         frames[i].cursor=0;
         if(!frames[i].data.Init(pair,mapped,periods[i],frames[i].bars,offset,why) ||
            frames[0].bars[0].open_utc!=frames[i].bars[0].open_utc) return false;
      }
      initialized=false; return ArraySize(windows)>0;
   }
   // Require an explicit full-day closure, not merely an ineligible entry hour.
   bool ClosedBetween(datetime lower,datetime upper,const SnrOffsetInterval &ny[])
   {
      datetime a,b;
      if(upper<lower || SnrConvertTime(ny,lower,false,a)!=SNR_TIME_OK ||
         SnrConvertTime(ny,upper,false,b)!=SNR_TIME_OK) return false;
      datetime date=a-a%86400;
      if(date!=b-b%86400) return false;
      bool closed=false;
      for(int i=0;i<ArraySize(windows);i++) if(windows[i].date==date)
      {
         if(windows[i].end!=0) return false;
         closed=true;
      }
      return closed;
   }
   bool Session(datetime utc,const SnrOffsetInterval &uk[],const SnrOffsetInterval &ny[],SnrSessionResult &out)
   {
      datetime local;
      if(SnrConvertTime(ny,utc,false,local)!=SNR_TIME_OK) return false;
      datetime date=local-local%86400;
      SnrBrokerWindow w[];
      SnrSessionDay day={}; day.symbol=pair; day.ny_date=date;
      for(int i=0;i<ArraySize(windows);i++)
      {
         if(windows[i].date!=date) continue;
         if(windows[i].end==0) { day.holiday=true; break; }
         int n=ArraySize(w); if(ArrayResize(w,n+1)!=n+1) return false;
         w[n].open_utc=windows[i].open; w[n].close_utc=windows[i].end;
         day.broker_close_utc=windows[i].end; day.entry_cutoff_utc=windows[i].cutoff;
      }
      return SnrSessionAt(pair,utc,day,uk,ny,w,out,entry_cutoff_minutes);
   }
   bool Advance(datetime utc,long day,const SnrOffsetInterval &offset[],string &why)
   {
      if(!initialized)
      {
         datetime origin=frames[0].bars[0].open_utc,server;
         if(utc<origin) return true;
         if(SnrConvertTime(offset,origin,false,server)!=SNR_TIME_OK) return false;
         int shift=iBarShift(mapped,PERIOD_M15,server,true);
         if(shift<0) return false;
         double predecessor=iClose(mapped,PERIOD_M15,shift+1);
         if(!analytics.Init(pair,origin,predecessor)) return false;
         initialized=true;
      }
      while(true)
      {
         datetime closes[3];
         int seconds[3]={900,3600,14400};
         datetime end=utc+1;
         for(int i=0;i<3;i++)
         {
            int cursor=frames[i].cursor;
            closes[i]=cursor<ArraySize(frames[i].bars) ? frames[i].bars[cursor].open_utc+seconds[i] : utc+1;
            if(closes[i]<end) end=closes[i];
         }
         if(end>utc) break;
         bool m15=closes[0]==end,h1=closes[1]==end,h4=closes[2]==end;
         MqlRates bar={},hour={},four={};
         if((m15 && !frames[0].Read(end,bar,why)) || (h1 && !frames[1].Read(end,hour,why)) ||
            (h4 && !frames[2].Read(end,four,why)))
         { why=TimeToString(end)+" "+why; return false; }
         if(m15)
         {
            if(!analytics.AdvanceScheduled(frames[0].data,frames[1].data,frames[2].data,bar,end,day,h1,hour,h4,four,signal))
            { why=TimeToString(end)+" "+signal.reason; return false; }
            frames[0].cursor++;
         }
         else
         {
            if(!analytics.AdvanceHigherScheduled(frames[1].data,frames[2].data,end,h1,hour,h4,four,why))
            { why=TimeToString(end)+" "+why; return false; }
            ZeroMemory(signal); // no fabricated M15 confirmation
         }
         if(h1) frames[1].cursor++;
         if(h4) frames[2].cursor++;
      }
      return true;
   }
};
#endif
