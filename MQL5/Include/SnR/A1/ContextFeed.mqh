#ifndef SNR_A1_CONTEXT_FEED
#define SNR_A1_CONTEXT_FEED
#include "SetupFeed.mqh"
#include "Research.mqh"
#include <SnR/TesterFeed.mqh>
#include <SnR/Exploratory.mqh>


class CA1ContextFeed
{
private:
   CA1Frame higher[2]; // H1, H4
   bool seeded,levelsEnabled,patternsEnabled;
   CA1Frame execution;
   CA1Patterns detectors[2];
   A1PatternOptions settings;
   bool setupsEnabled;
   MqlRates previousBar;
   A1EntryMode style;
   long freshness;
   bool EvaluateSetups(const MqlRates &bar,const A1FrameView &beforeH1,double priorATR)
   {
      A1SetupFrame f={};
      f.bar=bar; f.previous=previousBar; f.priorATR=priorATR; f.beforeH1=beforeH1;
      f.h4=higher[1].view; f.h1=higher[0].view; f.m15=execution.view;
      f.warm=f.h4.bars>250 && f.h1.bars>250 && f.m15.bars>250;
      SnrSessionResult session;
      if(!A1CalendarAt(pair,f.m15.closed,uk,ny,windows,session,f.day)) return false;
      f.cutoff=session.cutoff_utc; f.session=session.eligible;
      A1Level opening[],active[];
      A1Pattern current[];
      if(!levels.AtOpen(opening,true) || !levels.Active(active) || !Patterns(current)) return false;
      if(entry.state!=ENTRY_IDLE)
      {
         bool invalid=entry.selected.direction>0 ? bar.low<=entry.selected.invalidation : bar.high>=entry.selected.invalidation;
         ServiceEntry(f.m15.closed,invalid || !A1VersionActive(entry.selected,active));
      }
      if(!setups.Advance(f,opening,current)) return false;
      previousBar=bar;
      // Replay builds structural state and outstanding watches only before the tester starts.
      if(f.m15.closed<testStart || !ArraySize(setups.candidates)) return true;
      string tag=SessionTag(f.m15.closed);
      string minutes=session.flatten_utc ? JI((session.flatten_utc-f.m15.closed)/60) : "";
      for(int i=0;i<ArraySize(setups.candidates);i++)
      {
         A1Candidate c=setups.candidates[i];
         string why=c.reason;
         if(i==setups.chosen)
         {
            if(entry.Offer(c,style))
            {
               awaiting=true; signalSession=tag; signalMinutes=minutes; suppressed=setups.suppressed;
               plannedSL=0; plannedTP=0;
               continue;
            }
            why=entry.reason;
         }
         research.Signal(c,style,tag,minutes,i==setups.chosen ? setups.suppressed : "","REJECTED",why,0,-1,0,0,0);
      }
      return true;
   }
   void ServiceEntry(datetime at,bool invalid)
   {
      A1EntryState before=entry.state;
      entry.Service(at,execution.view.bars,invalid);
      if(entry.state!=before && entry.state==ENTRY_IDLE)
      {
         if(before==WAITING_QUOTE)
         {
            // No usable tick by the deadline. Leave the two tick stamps and deltas empty.
            long lag=(research.now-(long)entry.selected.signal.m15.closed)*1000;
            long evaluation=(long)TimeTradeServer()*1000;
            research.Quote(entry.selected,mapped,JI(evaluation-lag)+",,,"+JI(evaluation)+",0,,",entry.reason);
         }
         Verdict("REJECTED",entry.reason);
      }
   }
   bool Recognize(datetime at,const datetime &due[],const MqlRates &bars[],const A1Thresholds &t,bool detail)
   {
      if(due[1]==at && !detectors[1].Advance(bars[1],higher[0].view)) return false;
      if(due[0]==at && (!execution.Advance(bars[0],900,at,t) ||
                         !detectors[0].Advance(bars[0],execution.view))) return false;
      if(at>=testStart && research.run!="")
      {
         MqlDateTime dt; TimeToStruct(at,dt);
         string key=pair+"."+JI(dt.year);
         if(due[0]==at && execution.view.confirmed) research.Count("swing."+key+".M15");
         for(int k=1;k<=2;k++)
            if(due[k]==at && higher[k-1].view.confirmed)
            {
               string frame=k==1 ? ".H1" : ".H4";
               research.Count("swing."+key+frame);
               if(levelsEnabled && source==A1_LEVEL_SWING && higher[k-1].view.atr>0 && A1Measured(higher[k-1].view.atr))
                  research.Count("L1."+key+frame);
            }
      }
      if(due[0]==at) trail.Observe(bars[0],execution.view);
      return true;
   }
   A1LevelSource source;
   SnrOffsetInterval uk[],ny[];
   bool ObserveLevels(const MqlRates &b)
   {
      datetime london,local;
      if(SnrConvertTime(uk,b.time,false,london)!=SNR_TIME_OK ||
         SnrConvertTime(ny,b.time,false,local)!=SNR_TIME_OK) return false;
      datetime date=local-local%86400,cutoff;
      if(SnrConvertTime(ny,date+16*3600,true,cutoff)!=SNR_TIME_OK) return false;
      int lo=0,hi=ArraySize(windows);
      while(lo<hi)
      {
         int mid=(lo+hi)/2;
         if(windows[mid].date<date) lo=mid+1;
         else hi=mid;
      }
      if(lo>=ArraySize(windows) || windows[lo].date!=date) return false;
      SnrTesterWindow w=windows[lo];
      if(!w.end) cutoff=0;
      else
      {
         if(w.end-900<cutoff) cutoff=w.end-900;
         if(w.cutoff && w.cutoff<cutoff) cutoff=w.cutoff;
      }
      return levels.Observe(b,london,local,cutoff);
   }
   bool awaiting;
   string signalSession,signalMinutes,suppressed;
public:
   datetime testStart;
   double plannedSL,plannedTP;
   string SessionTag(datetime utc)
   {
      datetime a,b;
      if(SnrConvertTime(uk,utc,false,a)!=SNR_TIME_OK || SnrConvertTime(ny,utc,false,b)!=SNR_TIME_OK) return "UNKNOWN";
      bool london=a%86400>=28800 && a%86400<61200,us=b%86400>=28800 && b%86400<57600;
      return london ? (us ? "OVERLAP" : "LONDON") : (us ? "NY" : "OUTSIDE");
   }
   void Verdict(string outcome,string reason,ulong order=0)
   {
      if(!awaiting) return;
      awaiting=false;
      double spread=entry.quote.bid>0 ? entry.quote.ask-entry.quote.bid : -1;
      research.Signal(entry.selected,style,signalSession,signalMinutes,suppressed,outcome,reason,
                      entry.price,spread,plannedSL,plannedTP,order,entry.quote.diagnostics);
   }
   A1TrailData trail;
   double fee,slippage;
   bool LockFill(string id,datetime utc)
   {
      SnrSessionResult result;
      datetime day;
      return A1CalendarAt(pair,utc,uk,ny,windows,result,day) && entry.RecordFill(id,day);
   }
   bool Session(datetime utc,SnrSessionResult &result,datetime &boundary)
   {
      datetime civil;
      return A1CalendarAt(pair,utc,uk,ny,windows,result,civil) &&
             SnrConvertTime(ny,civil,true,boundary)==SNR_TIME_OK;
   }
   CA1Setups setups;
   CA1Entry entry;
   void EnableSetups(const A1Config &config,long freshness_ms)
   {
      setupsEnabled=config.reversal || config.breakout_retest || config.trend_continuation;
      setups.Init(config,settings.proximity);
      style=config.entry; freshness=freshness_ms; ZeroMemory(previousBar);
   }
   void PollEntry(datetime now,const SnrOffsetInterval &offset[])
   {
      if(!setupsEnabled) return;
      setups.Expire(now);
      if(entry.state==ENTRY_IDLE) return;
      ServiceEntry(now,false);
      if(entry.state==ENTRY_IDLE) return;
      if(entry.state!=WAITING_QUOTE)
      {
         MqlTick live;
         if(SymbolInfoTick(mapped,live) && live.bid>0 && live.ask>=live.bid)
            ServiceEntry(now,entry.selected.direction>0 ? live.bid<=entry.selected.invalidation :
                                                         live.ask>=entry.selected.invalidation);
         return;
      }
      A1Quote q={};
      if(!A1FirstQuote(mapped,now,offset,entry,q)) return;
      A1Level active[];
      SnrSessionResult session;
      datetime day;
      bool calendar=A1CalendarAt(pair,now,uk,ny,windows,session,day);
      q.eligible=calendar && session.eligible && day==entry.selected.signal.day;
      bool listed=levels.Active(active);
      q.version_ok=listed && A1VersionActive(entry.selected,active);
      if(!q.eligible) q.gate=!calendar ? "CALENDAR_UNAVAILABLE" : !session.eligible ? "SESSION_"+session.reason : "SESSION_DAY_CHANGED";
      else if(q.available && !q.version_ok) q.gate=listed ? "VERSION_INACTIVE" : "LEVEL_LOOKUP_FAILED";
      bool priced=entry.Price(q,freshness);
      if(priced || entry.state==ENTRY_IDLE)
         research.Quote(entry.selected,mapped,q.quoteFields,priced ? "SUCCESS" : entry.reason);
      if(!priced && entry.state==ENTRY_IDLE)
      {
         entry.quote=q;
         Verdict("REJECTED",entry.reason);
      }
   }
   long FlagCount(int frame,int reason) const { return detectors[frame].flags[reason]; }
   void EnablePatterns(const A1PatternOptions &config)
   {
      patternsEnabled=true;
      settings=config;
      for(int f=0;f<2;f++) detectors[f].Init(pair,seconds[f],settings);
   }
   bool Patterns(A1Pattern &out[]) const
   {
      ArrayResize(out,0);
      return detectors[1].Append(out) && detectors[0].Append(out);
   }
   CA1Levels levels;
   SnrTesterWindow windows[];
   string pair,mapped;
   bool Configure(A1LevelSource mode,const SnrOffsetInterval &london[],const SnrOffsetInterval &newYork[])
   {
      source=mode; levelsEnabled=mode!=A1_LEVEL_NONE;
      if(!levelsEnabled) return true;
      return ArraySize(windows)>0 && SnrValidIntervals(london) && SnrValidIntervals(newYork) &&
             ArrayCopy(uk,london)==ArraySize(london) && ArrayCopy(ny,newYork)==ArraySize(newYork);
   }
   CSnrTesterFrame frames[3];
   int seconds[3];
   CA1ContextFeed() { testStart=0; awaiting=false; ZeroMemory(trail); seconds[0]=900; seconds[1]=3600; seconds[2]=14400; seeded=false; levelsEnabled=false; patternsEnabled=false; setupsEnabled=false; }
   // Keep the original profile for its first scoring year. Later years start
   // at a common scheduled block, independent of cache availability.
   datetime predecessor[3];
   bool Prepare(datetime start,const SnrOffsetInterval &offset[],string &why)
   {
      datetime utc;
      MqlDateTime year;
      if(!TimeToStruct(start,year) || SnrConvertTime(offset,start,true,utc)!=SNR_TIME_OK)
      { why="START_CLOCK"; return false; }
      year.mon=1; year.day=1; year.hour=0; year.min=0; year.sec=0;
      datetime earliest=StructToTime(year)-77*86400;
      datetime origin=0;
      for(int i=0;i<ArraySize(frames[2].bars);i++)
         if((!i || frames[2].bars[i].verified_gap_before) && frames[2].bars[i].open_utc>=earliest)
         { origin=frames[2].bars[i].open_utc; break; }
      if(!origin || origin>=utc) { why="NO_SCHEDULED_WARMUP"; return false; }
      for(int f=0;f<3;f++)
      {
         int i=0,n=ArraySize(frames[f].bars);
         while(i<n && frames[f].bars[i].open_utc<origin) i++;
         predecessor[f]=0;
         if(i>0 && SnrConvertTime(offset,frames[f].bars[i-1].open_utc,false,predecessor[f])!=SNR_TIME_OK)
         { why="PREDECESSOR_CLOCK"; return false; }
         if(i==n || frames[f].bars[i].open_utc!=origin ||
            (i>0 && !ArrayRemove(frames[f].bars,0,i))) { why="ORIGIN_MISMATCH"; return false; }
         frames[f].bars[0].verified_gap_before=false;
      }
      return true;
   }
   bool Preflight(datetime utc,const SnrOffsetInterval &offset[],string &why)
   {
      ENUM_TIMEFRAMES tf[3]={PERIOD_M15,PERIOD_H1,PERIOD_H4};
      datetime origin=frames[0].bars[0].open_utc,server;
      if(SnrConvertTime(offset,origin,false,server)!=SNR_TIME_OK) { why="ORIGIN_CLOCK"; return false; }
      research.Meta("origin_utc."+pair,JI(origin));
      bool ok=true;
      for(int f=0;f<3;f++)
      {
         int count=0,n=ArraySize(frames[f].bars);
         while(count<n && frames[f].bars[count].open_utc+seconds[f]<=utc) count++;
         string key=pair+"."+EnumToString(tf[f]),issue="";
         research.Meta("warmup."+key,JI(count));
         int shift=iBarShift(mapped,tf[f],server,true);
         MqlRates history[];
         if(shift<0 || iTime(mapped,tf[f],shift)!=server) issue="MISSING_ORIGIN";
         else if((predecessor[f]>0 && iTime(mapped,tf[f],shift+1)!=predecessor[f]) ||
                 iTime(mapped,tf[f],shift+1)<=0 || iTime(mapped,tf[f],shift+1)>=server ||
                 !SnrPositive(iClose(mapped,tf[f],shift+1))) issue="MISSING_PREDECESSOR";
         else if(count<100 || count==n || n<251) issue="INSUFFICIENT_WARMUP_OR_COVERAGE";
         else for(int j=0;j<count;j+=512)
            if(!frames[f].data.ReadClosed(j,MathMin(512,count-j),utc,history,issue))
            { issue="WARMUP_"+issue+" at="+JI(frames[f].bars[j].open_utc); break; }
         if(!StringLen(issue) && count<251)
         {
            research.Meta("admission_after_utc."+key,JI(frames[f].bars[250].open_utc+seconds[f]));
            Print("A1 WARMUP ",key," ",count,"/251 closed bars, entries remain gated");
         }
         if(StringLen(issue))
         {
            research.Error(key+" "+issue+" origin_server="+JI(server)+" bars="+JI(count));
            why="HISTORY_PREFLIGHT"; ok=false;
         }
      }
      return ok;
   }
   bool Init(const SnrOffsetInterval &offset[],string &why)
   {
      ENUM_TIMEFRAMES tf[3]={PERIOD_M15,PERIOD_H1,PERIOD_H4};
      if(!StringLen(mapped) || !SymbolSelect(mapped,true)) { why="MISSING_SYMBOL"; return false; }
      for(int f=0;f<3;f++)
      {
         frames[f].cursor=0;
         if(!frames[f].data.Init(pair,mapped,tf[f],frames[f].bars,offset,why)) return false;
         if(frames[f].bars[0].open_utc!=frames[0].bars[0].open_utc) { why="ORIGIN_MISMATCH"; return false; }
      }
      return true;
   }
   bool SeedFrames(double previous,datetime origin=0,bool detail=false)
   {
      seeded=(!patternsEnabled || execution.Seed(previous)) && higher[0].Seed(previous) && higher[1].Seed(previous) &&
             (!levelsEnabled || levels.Init(pair,source,origin,previous,detail));
      return seeded;
   }
   void Snapshot(A1FrameView &h4,A1FrameView &h1) const
   {
      h4=higher[1].view; h1=higher[0].view;
   }
   bool ApplyClosed(datetime next,const datetime &due[],const MqlRates &b[],const A1Thresholds &t,bool detail,string &why)
   {
      A1FrameView beforeH1=higher[0].view;
      double priorATR=execution.view.atr;
      // The closing M15 candle observes the versions available at its open.
      if(levelsEnabled)
      {
         bool ok=due[0]==next ? ObserveLevels(b[0]) : levels.Through(next-1);
         if(!ok) { why="LEVEL_OBSERVATION"; return false; }
      }
      for(int f=2;f>=0;f--)
      {
         if(due[f]!=next) continue;
         if(f>0)
         {
            if(!higher[f-1].Advance(b[f],seconds[f],next,t)) { why="FRAME_SEQUENCE"; return false; }
            if(levelsEnabled && !levels.Higher(f-1,b[f],higher[f-1].view)) { why="LEVEL_FRAME"; return false; }
         }
         frames[f].cursor++;
      }
      if(levelsEnabled && !levels.Through(next)) { why="LEVEL_PERIOD"; return false; }
      if(patternsEnabled && !Recognize(next,due,b,t,detail)) { why="PATTERN_FRAME"; return false; }
      if(setupsEnabled && due[0]==next && !EvaluateSetups(b[0],beforeH1,priorATR))
      { why="SETUP_FRAME"; return false; }
      return true;
   }
   bool Advance(datetime now,const SnrOffsetInterval &offset[],const A1Thresholds &t,bool detail,string &why)
   {
      datetime origin=frames[0].bars[0].open_utc;
      if(now<origin) return true;
      if(!seeded)
      {
         datetime server;
         if(SnrConvertTime(offset,origin,false,server)!=SNR_TIME_OK) { why="ORIGIN_CLOCK"; return false; }
         int shift=iBarShift(mapped,PERIOD_M15,server,true);
         if(shift<0) { why="MISSING_ORIGIN"; return false; }
         double previous=iClose(mapped,PERIOD_M15,shift+1);
         if(!SeedFrames(previous,origin,detail)) { why="MISSING_PREDECESSOR"; return false; }
      }
      while(true)
      {
         datetime next=now+1,due[3]={};
         for(int f=0;f<3;f++)
         {
            int i=frames[f].cursor;
            if(i>=ArraySize(frames[f].bars)) continue;
            due[f]=frames[f].bars[i].open_utc+seconds[f];
            if(due[f]<next) next=due[f];
         }
         if(next>now)
         {
            if(levelsEnabled)
            {
               // A scheduled gap can span a civil period end or a non-aligned cutoff.
               int cursor=frames[0].cursor;
               if(cursor<ArraySize(frames[0].bars) && frames[0].bars[cursor].open_utc>now &&
                  !levels.Through(now)) { why="LEVEL_GAP"; return false; }
               levels.ExpireCutoff(now);
            }
            return true;
         }
         // Validate the entire simultaneous batch before publishing a frame.
         MqlRates b[3];
         for(int f=2;f>=0;f--)
            if(due[f]==next && !frames[f].Read(next,b[f],why)) return false;
         if(!ApplyClosed(next,due,b,t,detail,why)) return false;
      }
      return true;
   }
};

bool A1CostField(string value,double &out)
{
   bool decimal=false,digit=false;
   for(int i=0;i<StringLen(value);i++)
   {
      ushort ch=StringGetCharacter(value,i);
      if(ch=='.' && !decimal) decimal=true;
      else if(ch>='0' && ch<='9') digit=true;
      else return false;
   }
   out=StringToDouble(value);
   return digit && SnrNonnegative(out);
}
bool A1LoadContext(string file,bool exploratory,CA1ContextFeed &feeds[],SnrOffsetInterval &offset[],A1LevelSource source,string &why,bool prepare=false)
{
   SnrOffsetInterval uk[],ny[];
   string pairs[7]={"EURUSD","GBPUSD","USDJPY","USDCHF","USDCAD","AUDUSD","NZDUSD"};
   for(int i=0;i<7;i++) feeds[i].pair=pairs[i];
   int h=FileOpen(file,FILE_COMMON|FILE_READ|FILE_TXT|FILE_ANSI,0,CP_UTF8);
   if(h==INVALID_HANDLE) { why="PROFILE_OPEN"; return false; }
   bool marked=false,ok=true; int row=0;
   while(ok && !FileIsEnding(h))
   {
      row++;
      string line=FileReadString(h),x[];
      if(StringLen(line)==0 || StringSubstr(line,0,1)=="#") continue;
      int n=StringSplit(line,'\t',x);
      if(n<2) { ok=false; break; }
      int k=0;
      while(k<7 && pairs[k]!=x[1]) k++;
      if(x[0]=="X") { ok=n==2 && !marked && x[1]=="EXPLORATORY_UNVERIFIED_V1"; marked=true; }
      else if(x[0]=="O" && n==7 && SnrCalendarReference(x[6],exploratory,true))
      {
         int i=ArraySize(offset);
         if(ArrayResize(offset,i+1)!=i+1) { ok=false; break; }
         offset[i].from_utc=(datetime)StringToInteger(x[1]); offset[i].until_utc=(datetime)StringToInteger(x[2]);
         offset[i].offset_seconds=(int)StringToInteger(x[3]);
         if(ArrayResize(uk,i+1)!=i+1 || ArrayResize(ny,i+1)!=i+1) { ok=false; break; }
         uk[i]=offset[i]; ny[i]=offset[i];
         uk[i].offset_seconds=(int)StringToInteger(x[4]); ny[i].offset_seconds=(int)StringToInteger(x[5]);
         ok=IntegerToString(uk[i].offset_seconds)==x[4] && IntegerToString(ny[i].offset_seconds)==x[5] &&
            IntegerToString(offset[i].offset_seconds)==x[3] && IntegerToString((long)offset[i].from_utc)==x[1] &&
            IntegerToString((long)offset[i].until_utc)==x[2];
      }
      else if(k<7 && x[0]=="P" && n==5 && StringLen(feeds[k].mapped)==0)
      {
         feeds[k].mapped=x[2];
         ok=A1CostField(x[3],feeds[k].fee) && A1CostField(x[4],feeds[k].slippage);
      }
      else if(k<7 && x[0]=="B" && n==5)
      {
         int f=0; while(f<3 && IntegerToString(feeds[k].seconds[f])!=x[2]) f++;
         datetime start=(datetime)StringToInteger(x[3]); int count=(int)StringToInteger(x[4]);
         ok=f<3 && IntegerToString((long)start)==x[3] && IntegerToString(count)==x[4] &&
            feeds[k].frames[f].Range(start,count,feeds[k].seconds[f]);
      }
      else if(k<7 && x[0]=="W" && n==7 && SnrCalendarReference(x[6],exploratory,true))
      {
         SnrTesterWindow w;
         w.date=(datetime)StringToInteger(x[2]); w.open=(datetime)StringToInteger(x[3]);
         w.end=(datetime)StringToInteger(x[4]); w.cutoff=(datetime)StringToInteger(x[5]);
         int j=ArraySize(feeds[k].windows);
         ok=IntegerToString(w.date)==x[2] && IntegerToString(w.open)==x[3] &&
            IntegerToString(w.end)==x[4] && IntegerToString(w.cutoff)==x[5] &&
            w.date>0 && w.date%86400==0 && (j==0 || feeds[k].windows[j-1].date<w.date) &&
            ((w.open==0 && w.end==0) || (w.open>0 && w.end>w.open)) && w.cutoff>=0 && w.cutoff<=w.end &&
            ArrayResize(feeds[k].windows,j+1,128)==j+1;
         if(ok) feeds[k].windows[j]=w;
      }
      else ok=false;
   }
   FileClose(h);
   if(!ok) { why="PROFILE_ROW_"+IntegerToString(row); return false; }
   if(!SnrProfileMode(exploratory,marked,true,false) || !SnrValidIntervals(offset))
   { why="PROFILE_INVALID"; return false; }
   for(int i=0;i<7;i++)
   {
      for(int j=0;j<i;j++) if(feeds[i].mapped==feeds[j].mapped) { why="DUPLICATE_SYMBOL"; return false; }
      if(!feeds[i].Configure(source,uk,ny)) { why="LEVEL_CALENDAR"; return false; }
      if(prepare && !feeds[i].Prepare(TimeCurrent(),offset,why)) { why=pairs[i]+" "+why; return false; }
      if(!feeds[i].Init(offset,why)) return false;
   }
   return true;
}
#endif

