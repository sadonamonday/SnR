#ifndef SNR_A1_RESEARCH
#define SNR_A1_RESEARCH
#include "Management.mqh"

string JN(double n) { return A1Measured(n) ? StringFormat("%.15g",n) : ""; }
string JI(long n) { return IntegerToString(n); }
string JQ(string s)
{
   if(StringFind(s,",")<0 && StringFind(s,"\"")<0 && StringFind(s,"\n")<0 && StringFind(s,"\r")<0) return s;
   StringReplace(s,"\"","\"\"");
   return "\""+s+"\"";
}
string JP(double price) { return price>0 ? JN(price) : ""; }
string JMasks(const A1Candidate &c)
{
   return JI(c.mask)+","+JI(c.alignedMask)+","+JI(c.developing)+","+JI(c.confirmedMask);
}
string JContext(const A1Candidate &c)
{
   A1Direction d=c.signal.h4.swing;
   string tag=d==A1_UNKNOWN ? "UNKNOWN" : d==A1_NEUTRAL ? "NEUTRAL" :
      ((d==A1_BULLISH)==(c.direction>0) ? "ALIGNED" : "OPPOSED");
   return tag+","+JQ(c.confirmedAligned)+","+(c.family==BREAKOUT_RETEST ? EnumToString(c.breakoutContext.regime) : "");
}
struct A1Excursion
{
   double mfe,mae;
   long hits[5],startMs;
   double firstSpread;
   int samples;
   void Observe(long first,long last,const MqlTick &q,int side,double fill,double risk)
   {
      if(q.time_msc<first || q.time_msc>=last || risk<=0 || q.bid<=0 || q.ask<q.bid) return;
      double r=side*((side>0 ? q.bid : q.ask)-fill)/risk;
      if(!samples) startMs=first;
      if(!samples) firstSpread=q.time_msc==first ? q.ask-q.bid : -1;
      samples++;
      if(r>mfe) mfe=r;
      if(-r>mae) mae=-r;
      double levels[5]={.5,1,1.5,2,3};
      for(int i=0;i<5;i++) if(!hits[i] && r+1e-10>=levels[i]) hits[i]=q.time_msc;
   }
   // Use the actual exit deal as the sole executable observation at the
   // terminal millisecond. A tick range at that time can include later quotes.
   void Exit(long first,long last,double price,int side,double fill,double risk)
   {
      if(last<first || !SnrPositive(price)) return;
      MqlTick q={}; q.bid=price; q.ask=price; q.time_msc=last;
      bool empty=samples==0;
      Observe(first,last+1,q,side,fill,risk);
      if(empty) firstSpread=-1;
   }
   string Fields()
   {
      string s=samples ? JN(mfe)+","+JN(mae) : ",";
      for(int i=0;i<5;i++) s+=","+(hits[i] ? JN((hits[i]-startMs)/1000.0) : "");
      return s;
   }
};
struct A1Life
{
   string session,regime,exitWhy;
   int remaining;
   double minutesToFlatten;
   long first,last;
   double gross,commission,swap,part,partLots,fillSpread;
   bool trail;
   A1Excursion path;
};
enum A1File { J_META,J_TRADES,J_COUNTS,J_ERRORS,J_DEALS,J_SIGNALS,J_EVENTS,J_DEBUG,J_CAPITAL,J_QUOTES,J_FEASIBILITY,J_FILES };
class CA1Research
{
private:
   int h[J_FILES],location;
   string buf[J_FILES],keys[];
   long counts[];
   A1JournalLevel mode;
   bool active,invalid;
   int candidates,trades,admitted;
   double net;
   bool StartFile(int i,string name,string header)
   {
      string path=dir+name+".csv";
      if(FileIsExist(path,location)) return false;
      h[i]=FileOpen(path,FILE_WRITE|FILE_BIN|location);
      if(h[i]==INVALID_HANDLE) return false;
      buf[i]=header+"\r\n";
      return Flush(i);
   }
   bool Flush(int i)
   {
      if(!StringLen(buf[i])) return true;
      uchar bytes[];
      ResetLastError();
      bool ok=SnrUtf8(buf[i],bytes) && FileWriteArray(h[i],bytes)==(uint)ArraySize(bytes);
      FileFlush(h[i]);
      if(!ok || GetLastError())
      {
         if(!failed) Print("A1 critical journal I/O failure file=",i," path=",dir," error=",GetLastError());
         // A short write is ambiguous. Never append a duplicate prefix.
         if(i==J_TRADES || i==J_ERRORS)
            for(int j=0;j<StringLen(buf[i]);j+=800) Print("A1 unsaved ",StringSubstr(buf[i],j,800));
         FileClose(h[i]); h[i]=INVALID_HANDLE; buf[i]="";
         failed=true; invalid=true;
         return false;
      }
      buf[i]=""; return true;
   }
   void Row(int i,string line,bool force=false)
   {
      if(!active || h[i]==INVALID_HANDLE) return;
      buf[i]+=line+"\r\n";
      if(force || StringLen(buf[i])>=32768) Flush(i);
   }
public:
   string run,dir,caller;
   datetime peakDay;
   bool failed,completed,observePeak;
   datetime peakStop;
   int dailyStops;
   long now;
   CA1Research() { peakDay=0; observePeak=false; completed=false; peakStop=0; dailyStops=0; active=false; failed=false; invalid=false; candidates=0; trades=0; admitted=0; net=0; now=0; ArrayInitialize(h,INVALID_HANDLE); }
   bool Open(string id,A1JournalLevel level)
   {
      mode=level; location=MQLInfoInteger(MQL_TESTER) ? FILE_COMMON : 0;
      run=(StringLen(id) ? id : "analysis")+"-"+JI(TimeLocal())+"-"+JI((long)GetMicrosecondCount());
      dir="SnR_A1\\"+run+"\\";
      if(StringLen(id) && !SnrId(id)) return false;
      if(!FolderCreate("SnR_A1\\"+run,location)) return false;
      active=true;
      Print("A1 CSV ",dir);
      return StartFile(J_META,"run","key,value") &&
         StartFile(J_TRADES,"trades","run,sid,tid,order,pair,dir,setup,sub,in_ms,out_ms,session,reg,mask,aligned,dev,conf,src,lineage,age,bounces,fill,sl,tp,lots,risk,pr,spread,rr,gross,commission,swap,net,r,mfe,mae,t05,t1,t15,t2,t3,part_net,part_lots,exit,hold_s,left_min,model,target,trail,cut_min,fill_spread,h4_alignment,confirmed_aligned,pre_break_regime") &&
         StartFile(J_QUOTES,"first_quotes","symbol,signal_close_ms,first_ms,latest_ms,evaluation_ms,tick_count,bid_delta_points,ask_delta_points,caller,chart_symbol,outcome,sid") &&
         StartFile(J_FEASIBILITY,"feasibility","sid,stage,symbol,setup,level_kind,zone_frame,width_pips,width_atr,stop_pips,stop_atr,target_pips,target_r,minutes_to_flatten,reach_ratio") &&
         StartFile(J_CAPITAL,"capital","utc,reason,equity,peak,threshold,affected") &&
         StartFile(J_COUNTS,"counts","reason,n") && StartFile(J_ERRORS,"errors","utc,reason") &&
         StartFile(J_DEALS,"deals","run,deal,tid,order,symbol,side,leg,lots,price,gross,commission,swap,server_ms") &&
         (mode==A1_JOURNAL_SUMMARY ||
         (StartFile(J_SIGNALS,"signals","run,sid,utc,pair,dir,setup,sub,session,left_min,h4_s,h4_ema,h4_regdir,h1_s,h1_ema,h1_regdir,reg,adx,atr_ratio,atr15,src,tf,lineage,ver,lo,hi,age,bounces,visits,compression,opp,o,h,l,c,mask,aligned,dev,conf,mode,entry,inv,sl,tp,spread,ratio,outcome,reason,suppressed,order,h4_alignment,confirmed_aligned,pre_break_regime,phase,first_ms,latest_ms,receipt_ms,tick_count") &&
          StartFile(J_EVENTS,"management","run,sid,tid,utc,event,old,new,lots,reason,code,order"))) &&
         (mode!=A1_JOURNAL_DEBUG || StartFile(J_DEBUG,"debug","utc,sid,detail"));
   }
   void Checkpoint()
   {
      for(int i=0;i<J_FILES;i++) if(h[i]!=INVALID_HANDLE) Flush(i);
   }
   void Meta(string key,string value) { Row(J_META,key+","+JQ(value)); }
   void Count(string key)
   {
      if(!active) return;
      int n=ArraySize(keys);
      for(int i=0;i<n;i++) if(keys[i]==key) { counts[i]++; return; }
      if(ArrayResize(counts,n+1)!=n+1 || ArrayResize(keys,n+1)!=n+1) { Error("COUNTER_MEMORY"); return; }
      keys[n]=key; counts[n]=1;
   }
   void Error(string why)
   {
      string key="error."+why;
      for(int i=0;i<ArraySize(keys);i++) if(keys[i]==key) { counts[i]++; return; }
      if(why!="COUNTER_MEMORY") Count(key);
      invalid=true;
      Row(J_ERRORS,JI(now)+","+JQ(why),true);
      for(int i=0;i<StringLen(why);i+=800) Print("A1 critical ",StringSubstr(why,i,800));
   }
   void Debug(string sid,string detail) { if(mode==A1_JOURNAL_DEBUG) Row(J_DEBUG,JI(now)+","+sid+","+JQ(detail)); }
   void Event(string sid,ulong tid,string action,string oldValue,string newValue,double lots,string reason,long code,ulong order,long stamp=0)
   {
      if(!active) return;
      Count("event."+action);
      if(mode!=A1_JOURNAL_SUMMARY) Row(J_EVENTS,run+","+sid+","+(tid ? JI(tid) : "")+","+JI(stamp ? stamp : now)+","+action+","+oldValue+","+newValue+","+JP(lots)+","+JQ(reason)+","+JI(code)+","+(order ? JI(order) : ""));
   }
   void Capital(datetime stamp,bool peak,double equity,double high,double limit,string affected)
   {
      if(peak) { if(!peakStop) peakStop=stamp; } else dailyStops++;
      Row(J_CAPITAL,JI(stamp)+","+(peak ? (observePeak ? "RESEARCH_PEAK_BREACH" : "PEAK_BREAKER") : "DAILY_LOSS")+","+JN(equity)+","+
          JN(high)+","+JN(limit)+","+JQ(affected),true);
   }
   void Quote(const A1Candidate &c,string mapped,string fields,string outcome)
   {
      if(!active) return;
      Row(J_QUOTES,mapped+","+fields+","+caller+","+JI(mapped==_Symbol)+","+outcome+","+c.id);
      Count("quote."+c.zone.symbol+"."+outcome);
   }
   void Feasibility(const A1Candidate &c,string stage,double entry,double stop,double target,double minutes)
   {
      if(!active) return;
      double pip=StringSubstr(c.zone.symbol,3,3)=="JPY" ? .01 : .0001;
      double width=c.zone.upper-c.zone.lower,atr=c.signal.m15.atr;
      double risk=stop>0 ? MathAbs(entry-stop) : 0,dist=target>0 ? MathAbs(target-entry) : 0;
      Row(J_FEASIBILITY,c.id+","+stage+","+c.zone.symbol+","+EnumToString(c.family)+","+EnumToString(c.zone.kind)+","+
         EnumToString(c.zone.frame)+","+JN(width/pip)+","+(atr>0 ? JN(width/atr) : "")+","+JP(risk/pip)+","+
         (atr>0 ? JP(risk/atr) : "")+","+JP(dist/pip)+","+(risk>0 ? JP(dist/risk) : "")+","+JN(minutes)+","+
         (minutes>0 && atr>0 ? JP(dist/(atr*MathSqrt(minutes/15.0))) : ""));
   }
   void Signal(const A1Candidate &c,A1EntryMode style,string session,string left,string suppressed,
               string outcome,string reason,double price,double spread,double stop,double target,ulong order,string diagnostics="")
   {
      if(!active) return;
      candidates++;
      string phase=peakStop && c.signal.m15.closed>=peakStop ? "POST_PEAK" : "PRE_PEAK";
      Count("candidates."+phase+"."+EnumToString(c.family));
      if(outcome=="ADMITTED") admitted++;
      Count(outcome+"."+reason);
      if(mode==A1_JOURNAL_SUMMARY) return;
      A1SetupFrame f=c.signal;
      A1Level z=c.zone;
      double gap=MathAbs(price-stop);
      string ratio=price>0 && stop>0 && gap>0 && spread>=0 ? JN(spread/gap) : "";
      Row(J_SIGNALS,run+","+c.id+","+JI(f.m15.closed)+","+z.symbol+","+JI(c.direction)+","+EnumToString(c.family)+","+c.classification+","+
         session+","+left+","+EnumToString(f.h4.swing)+","+JN(f.h4.ema_slope)+","+EnumToString(f.h4.regression)+","+
         EnumToString(f.h1.swing)+","+JN(f.h1.ema_slope)+","+EnumToString(f.h1.regression)+","+EnumToString(f.h1.regime)+","+
         JN(f.h1.adx)+","+JN(f.h1.ratio)+","+JN(f.m15.atr)+","+EnumToString(z.kind)+","+EnumToString(z.frame)+","+z.lineage+","+
         JI(z.version)+","+JN(z.lower)+","+JN(z.upper)+","+JI(z.age)+","+JI(z.bounces)+","+JI(z.visits)+","+JN(z.compression)+","+JN(z.opposing_distance)+","+
         JN(f.bar.open)+","+JN(f.bar.high)+","+JN(f.bar.low)+","+JN(f.bar.close)+","+JMasks(c)+","+EnumToString(style)+","+
         JP(price)+","+JN(c.invalidation)+","+JP(stop)+","+JP(target)+","+(spread>=0 ? JN(spread) : "")+","+ratio+","+
         outcome+","+JQ(reason)+","+suppressed+","+(order ? JI(order) : "")+","+JContext(c)+","+phase+","+
         (reason=="FIRST_QUOTE_SUPERSEDED" ? diagnostics : ",,,"));
      Debug(c.id,c.patterns+" break="+c.breakPatterns+" prior_regime="+EnumToString(c.breakoutContext.regime));
   }
   void Trade(const A1Candidate &c,const A1Plan &p,const A1Life &life,ulong tid,ulong order,
              double fill,double lots,double basis,double spread,long tp)
   {
      if(!active) return;
      double sl=p.terms.stop_points*p.point,pr=MathAbs(fill-sl),cash=life.gross+life.commission+life.swap;
      if(!tid || !SnrPositive(pr) || !SnrPositive(basis) || life.last<life.first) Error("INVALID_TRADE "+c.id);
      A1Excursion path=life.path;
      string row=run+","+c.id+","+JI(tid)+","+JI(order)+","+c.zone.symbol+","+JI(c.direction)+","+EnumToString(c.family)+","+c.classification+","+
         JI(life.first)+","+JI(life.last)+","+life.session+","+life.regime+","+JMasks(c)+","+EnumToString(c.zone.kind)+","+c.zone.lineage+","+
         JI(c.zone.age)+","+JI(c.zone.bounces)+","+JN(fill)+","+JN(sl)+","+JP(tp*p.point)+","+JN(lots)+","+JN(basis)+","+JN(pr)+","+JN(spread)+","+
         JN(MathAbs((double)((p.target ? p.target : p.reference)-p.entry))/MathMax(1,MathAbs(p.entry-p.terms.stop_points)))+","+
         JN(life.gross)+","+JN(life.commission)+","+JN(life.swap)+","+JN(cash)+","+(basis>0 ? JN(cash/basis) : "")+","+path.Fields()+","+
         JN(life.part)+","+JN(life.partLots)+","+life.exitWhy+","+JN((life.last-life.first)/1000.0)+","+JI(life.remaining)+","+
         EnumToString(p.model)+","+EnumToString(p.policy.target)+","+JI(life.trail)+","+
         (c.signal.cutoff ? JI(((long)c.signal.cutoff*1000-life.first)/60000) : "")+","+(life.fillSpread>=0 ? JN(life.fillSpread) : "");
      Feasibility(c,"TRADE",fill,sl,tp*p.point,life.minutesToFlatten);
      Row(J_TRADES,row+","+JContext(c),true);
      Checkpoint();
      if(failed) Error("TRADE_WRITE_FAILED "+row);
      trades++; net+=cash;
   }
   void Deal(ulong ticket,ulong tid,ulong order,string symbol,int side,string leg,double volume,double price,double gross,double fee,double swap,long ms)
   {
      Row(J_DEALS,run+","+JI(ticket)+","+JI(tid)+","+JI(order)+","+JQ(symbol)+","+JI(side)+","+leg+","+
         JN(volume)+","+JN(price)+","+JN(gross)+","+JN(fee)+","+JN(swap)+","+JI(ms));
   }
   void Account(double deposit)
   {
      if(!HistorySelect(0,TimeCurrent())) { Error("ACCOUNT_HISTORY"); return; }
      double balance=0;
      for(int i=0;i<HistoryDealsTotal();i++)
      {
         ulong d=HistoryDealGetTicket(i);
         if(!d) { Error("ACCOUNT_DEAL"); continue; }
         long side=HistoryDealGetInteger(d,DEAL_TYPE);
         if(side!=DEAL_TYPE_BUY && side!=DEAL_TYPE_SELL) continue;
         double gross=HistoryDealGetDouble(d,DEAL_PROFIT),fee=HistoryDealGetDouble(d,DEAL_COMMISSION)+HistoryDealGetDouble(d,DEAL_FEE);
         double swap=HistoryDealGetDouble(d,DEAL_SWAP);
         balance+=gross+fee+swap;
         Deal(d,HistoryDealGetInteger(d,DEAL_POSITION_ID),HistoryDealGetInteger(d,DEAL_ORDER),
            HistoryDealGetString(d,DEAL_SYMBOL),side==DEAL_TYPE_BUY ? 1 : -1,
            EnumToString((ENUM_DEAL_ENTRY)HistoryDealGetInteger(d,DEAL_ENTRY)),HistoryDealGetDouble(d,DEAL_VOLUME),
            HistoryDealGetDouble(d,DEAL_PRICE),gross,fee,swap,HistoryDealGetInteger(d,DEAL_TIME_MSC));
      }
      double change=AccountInfoDouble(ACCOUNT_BALANCE)-deposit;
      Meta("balance_change",JN(change));
      bool ok=MathAbs(net-balance)<.005 && MathAbs(change-net)<.005 && !PositionsTotal() && !OrdersTotal();
      Meta("reconciliation",ok ? "TOTAL_MATCH" : "MISMATCH");
      if(!ok) Error("ACCOUNT_RECONCILIATION");
   }
   void Close()
   {
      if(!active) return;
      for(int i=0;i<ArraySize(keys);i++)
      {
         Row(J_COUNTS,JQ(keys[i])+","+JI(counts[i]));
         if(StringFind(keys[i],"quote.")==0) Meta(keys[i],JI(counts[i]));
      }
      for(int i=1;i<J_FILES;i++) if(h[i]!=INVALID_HANDLE) Flush(i);
      Meta("candidates",JI(candidates)); Meta("admitted",JI(admitted)); Meta("trades",JI(trades));
      if(!completed) invalid=true;
      Meta("first_peak_breach_utc",peakStop ? JI(peakStop) : "");
      Meta("peak_shutdown_utc",peakStop && !observePeak ? JI(peakStop) : "");
      Meta("daily_shutdowns",JI(dailyStops));
      if(observePeak) Meta("research_tag","RESEARCH_PAST_BREACH");
      Meta("status",invalid || failed ? "INVALID" : observePeak ? "COMPLETED_RESEARCH_ONLY" : peakStop ? "COMPLETED_PEAK_BREAKER" :
           dailyStops ? "COMPLETED_DAILY_PROTECTION" : "COMPLETED");
      Meta("valid",invalid || failed ? "false" : "true");
      Flush(J_META);
      for(int i=0;i<J_FILES;i++) if(h[i]!=INVALID_HANDLE) FileClose(h[i]);
      active=false;
   }
};
CA1Research research;
#endif
