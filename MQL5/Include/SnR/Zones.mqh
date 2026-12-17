#ifndef SNR_ZONES_MQH
#define SNR_ZONES_MQH
#include "Structure.mqh"

struct SnrZoneView
{
   string id;
   bool support;
   double lower,upper;
   datetime created;
   int version,visits,bounces,constituents,first_index,last_index,age,lineage_age;
   long lock_day;
};

struct SnrZoneVisit
{
   string id,outcome;
   int version,age,dwell;
   datetime start,end;
   double prior_close,favorable_excursion,adverse_excursion;
   bool pierced;
};

struct SnrZoneSlot
{
   SnrZoneView view;
   SnrZoneVisit visit;
};

struct SnrEndedZone
{
   SnrZoneView view;
   datetime end;
   string reason;
};

struct SnrPivotDisposition
{
   string key,lineage,reason;
   datetime confirmed;
   int version;
};

class CSnrZoneBook
{
private:
   string symbol;
   ENUM_TIMEFRAMES frame;
   int last_index;
   datetime last_close,last_visit;
   bool healthy;
   SnrZoneSlot active[];
   SnrEndedZone archive[];
   SnrZoneVisit events[];
   SnrPivotDisposition pivots[];

   bool Fault(void) { healthy=false; return false; }
   bool Price(const double value) const { return MathIsValidNumber(value) && value>0; }
   int Find(const string id) const
   {
      for(int i=0;i<ArraySize(active);i++) if(active[i].view.id==id) return i;
      return -1;
   }
   bool EndVisit(const int i,const datetime end,const string outcome)
   {
      if(active[i].visit.dwell==0) return true;
      int n=ArraySize(events);
      if(ArrayResize(events,n+1,256)!=n+1) return Fault();
      active[i].visit.end=end;
      active[i].visit.outcome=outcome;
      events[n]=active[i].visit;
      if(outcome=="BOUNCE" || outcome=="RECLAIM" || outcome=="PENETRATION")
         active[i].view.visits++;
      if(outcome=="BOUNCE") active[i].view.bounces++;
      ZeroMemory(active[i].visit);
      return true;
   }
   bool Archive(const int i,const datetime at,const string reason)
   {
      if(!EndVisit(i,at,"CENSORED_"+reason)) return false;
      int n=ArraySize(archive);
      if(ArrayResize(archive,n+1,128)!=n+1) return Fault();
      archive[n].view=active[i].view;
      archive[n].view.age=last_index-archive[n].view.last_index;
      archive[n].view.lineage_age=last_index-archive[n].view.first_index;
      archive[n].end=at;
      archive[n].reason=reason;
      return true;
   }
   bool Retire(const int i,const datetime at,const string reason)
   {
      if(!Archive(i,at,reason)) return false;
      // Preserve active order so deterministic evidence ordering survives removals.
      int n=ArraySize(active);
      for(int j=i+1;j<n;j++) active[j-1]=active[j];
      return ArrayResize(active,n-1)==n-1 || Fault();
   }
   bool AddPivot(const SnrFrameClose &bar,const bool support,const double price,
                 const double min_close,const double max_close)
   {
      string key=symbol+"/"+IntegerToString((int)frame)+"/"+
                 StringFormat("%012I64d",(long)bar.pivot_time)+(support ? "/L" : "/H");
      int n=ArraySize(pivots);
      if(ArrayResize(pivots,n+1,256)!=n+1) return Fault();
      pivots[n].key=key;
      pivots[n].confirmed=bar.close_time;
      if(!bar.atr_valid) { pivots[n].reason="ATR_UNAVAILABLE"; return true; }
      double half=(frame==PERIOD_H4 ? 0.35 : 0.30)*bar.atr;
      double lower=price-half,upper=price+half;
      if(!MathIsValidNumber(lower) || !MathIsValidNumber(upper) || upper<=lower) return Fault();
      if(support ? min_close<lower : max_close>upper)
      { pivots[n].reason="PRECONFIRMATION_BREACH"; return true; }

      int winner=-1;
      double best=0;
      for(int i=0;i<ArraySize(active);i++)
      {
         SnrZoneView v=active[i].view;
         if(v.support!=support || v.lower>upper || v.upper<lower) continue;
         double width=MathMax(v.upper,upper)-MathMin(v.lower,lower);
         if(width>1.5*bar.atr) continue;
         double distance=MathAbs(price-(v.lower+(v.upper-v.lower)/2.0));
         if(winner>=0 && (distance>best || (distance==best &&
            (v.created>active[winner].view.created ||
             (v.created==active[winner].view.created &&
              StringCompare(v.id,active[winner].view.id)>=0))))) continue;
         winner=i;
         best=distance;
      }
      if(winner>=0)
      {
         if(!Archive(winner,bar.close_time,"MERGED")) return false;
         active[winner].view.lower=MathMin(active[winner].view.lower,lower);
         active[winner].view.upper=MathMax(active[winner].view.upper,upper);
         active[winner].view.version++;
         active[winner].view.constituents++;
         active[winner].view.visits=0;
         active[winner].view.bounces=0;
         pivots[n].reason="MERGED";
      }
      else
      {
         winner=ArraySize(active);
         if(ArrayResize(active,winner+1,64)!=winner+1) return Fault();
         ZeroMemory(active[winner]);
         active[winner].view.id=key;
         active[winner].view.support=support;
         active[winner].view.created=bar.close_time;
         active[winner].view.lower=lower;
         active[winner].view.upper=upper;
         active[winner].view.version=1;
         active[winner].view.constituents=1;
         active[winner].view.first_index=bar.index;
         pivots[n].reason="CREATED";
      }
      active[winner].view.last_index=bar.index;
      pivots[n].lineage=active[winner].view.id;
      pivots[n].version=active[winner].view.version;
      return true; // Both constituent intervals have passed the current close test.
   }
public:
   CSnrZoneBook(void) { healthy=false; }
   bool Init(const string symbol_id,const ENUM_TIMEFRAMES tf)
   {
      if(symbol_id=="" || (tf!=PERIOD_H1 && tf!=PERIOD_H4)) return Fault();
      symbol=symbol_id; frame=tf; last_index=0; last_close=0; last_visit=0;
      ArrayFree(active); ArrayFree(archive); ArrayFree(events); ArrayFree(pivots);
      healthy=true; return true;
   }
   bool ApplyClose(const SnrFrameClose &bar,const double close,
                   const double min_close,const double max_close)
   {
      if(!healthy || !bar.advanced || bar.index!=last_index+1 || bar.close_time<=last_close ||
         bar.close_time<last_visit || !Price(close) ||
         (bar.atr_valid && (!MathIsValidNumber(bar.atr) || bar.atr<0))) return Fault();
      if(bar.pivot_high || bar.pivot_low)
      {
         if(bar.pivot_index<1 || bar.pivot_index>=bar.index || bar.pivot_time>=bar.close_time ||
            (bar.pivot_high && !Price(bar.pivot_high_price)) ||
            (bar.pivot_low && !Price(bar.pivot_low_price))) return Fault();
         if(bar.atr_valid && (!Price(min_close) || !Price(max_close) ||
                              min_close>close || max_close<close)) return Fault();
      }
      last_index=bar.index;
      for(int i=ArraySize(active)-1;i>=0;i--)
      {
         SnrZoneView v=active[i].view;
         if(v.support ? close<v.lower : close>v.upper)
         { if(!Retire(i,bar.close_time,"BROKEN")) return false; }
         else if(bar.index-v.last_index>=100 && !Retire(i,bar.close_time,"EXPIRED")) return false;
      }
      if(bar.pivot_high && !AddPivot(bar,false,bar.pivot_high_price,min_close,max_close)) return false;
      if(bar.pivot_low && !AddPivot(bar,true,bar.pivot_low_price,min_close,max_close)) return false;
      last_close=bar.close_time;
      return true;
   }
   bool Observe(const datetime end,const double previous_close,const double high,
                const double low,const double close)
   {
      if(!healthy || end<=last_visit || end<=last_close || !Price(previous_close) ||
         !Price(low) || !Price(high) || !Price(close) || close<low || close>high) return Fault();
      for(int i=0;i<ArraySize(active);i++)
      {
         SnrZoneView v=active[i].view;
         if(active[i].visit.dwell==0)
         {
            if(low>v.upper || high<v.lower ||
               (v.support ? previous_close<=v.upper : previous_close>=v.lower)) continue;
            active[i].visit.id=v.id;
            active[i].visit.version=v.version;
            active[i].visit.start=end-PeriodSeconds(PERIOD_M15);
            active[i].visit.age=last_index-v.last_index;
            active[i].visit.prior_close=previous_close;
         }
         active[i].visit.dwell++;
         double adverse=v.support ? v.lower-low : high-v.upper;
         double favorable=v.support ? high-v.upper : v.lower-low;
         active[i].visit.adverse_excursion=MathMax(active[i].visit.adverse_excursion,adverse);
         active[i].visit.favorable_excursion=MathMax(active[i].visit.favorable_excursion,favorable);
         if(adverse>0) active[i].visit.pierced=true;
         bool won=v.support ? close>v.upper : close<v.lower;
         bool lost=v.support ? close<v.lower : close>v.upper;
         if(won && !EndVisit(i,end,active[i].visit.pierced ? "RECLAIM" : "BOUNCE")) return false;
         if(lost && !EndVisit(i,end,"PENETRATION")) return false;
      }
      last_visit=end;
      return true;
   }
   bool FinishObservation(const datetime at)
   {
      if(!healthy || at<last_visit || at<last_close) return Fault();
      for(int i=0;i<ArraySize(active);i++) if(!EndVisit(i,at,"CENSORED_END")) return false;
      return true;
   }
   bool Snapshot(SnrZoneView &out[]) const
   {
      int n=ArraySize(active);
      if(!healthy || ArrayResize(out,n)!=n) return false;
      for(int i=0;i<n;i++)
      {
         out[i]=active[i].view;
         out[i].age=last_index-out[i].last_index;
         out[i].lineage_age=last_index-out[i].first_index;
      }
      return true;
   }
   string Status(const string id,const int version) const
   {
      if(!healthy) return "BOOK_INVALID";
      int i=Find(id);
      if(i<0) return "ZONE_RETIRED";
      return active[i].view.version==version ? "ACTIVE" : "VERSION_CHANGED";
   }
   bool Lock(const string id,const long day)
   {
      int i=Find(id);
      if(!healthy || i<0 || day<=0 || day<active[i].view.lock_day) return false;
      active[i].view.lock_day=day;
      return true;
   }
   bool Locked(const string id,const long day) const
   {
      int i=Find(id);
      return healthy && i>=0 && day>0 && active[i].view.lock_day==day;
   }
   bool Archived(const string id,const int version,SnrEndedZone &out) const
   {
      for(int i=ArraySize(archive)-1;i>=0;i--)
         if(archive[i].view.id==id && archive[i].view.version==version)
         { out=archive[i]; return true; }
      return false;
   }
   int EventCount(void) const { return ArraySize(events); }
   bool Event(const int index,SnrZoneVisit &out) const
   {
      if(index<0 || index>=ArraySize(events)) return false;
      out=events[index]; return true;
   }
   int PivotCount(void) const { return ArraySize(pivots); }
   bool Pivot(const int index,SnrPivotDisposition &out) const
   {
      if(index<0 || index>=ArraySize(pivots)) return false;
      out=pivots[index]; return true;
   }
   // Clone a verified in-process replay boundary, including incomplete visits
   // and retired evidence. Disk persistence is handled by the coordinator.
   bool CopyFrom(const CSnrZoneBook &source)
   {
      if(GetPointer(this)==GetPointer(source)) return healthy;
      if(!source.healthy || !Init(source.symbol,source.frame)) return Fault();
      if(ArrayResize(active,ArraySize(source.active))!=ArraySize(source.active) ||
         ArrayResize(archive,ArraySize(source.archive))!=ArraySize(source.archive) ||
         ArrayResize(events,ArraySize(source.events))!=ArraySize(source.events) ||
         ArrayResize(pivots,ArraySize(source.pivots))!=ArraySize(source.pivots)) return Fault();
      for(int i=0;i<ArraySize(active);i++) active[i]=source.active[i];
      for(int i=0;i<ArraySize(archive);i++) archive[i]=source.archive[i];
      for(int i=0;i<ArraySize(events);i++) events[i]=source.events[i];
      for(int i=0;i<ArraySize(pivots);i++) pivots[i]=source.pivots[i];
      last_index=source.last_index; last_close=source.last_close; last_visit=source.last_visit;
      return true;
   }
};
#endif
