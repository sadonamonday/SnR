#ifndef SNR_A1_LEVELS
#define SNR_A1_LEVELS
#include "Foundation.mqh"
#include "StructureRegime.mqh"
#include <SnR/Zones.mqh>
#include <SnR/Clock.mqh>

string A1Number(double x) { return A1Measured(x) ? StringFormat("%.17g",x) : "NA"; }

enum A1LevelKind { L0_PIVOT, L1_SWING, L2_ROLLING, L3_FX_DAY, L3_LONDON, L3_NEW_YORK };
enum A1BreakState { BROKEN_AWAITING_RETEST };
struct A1Level
{
   string symbol,id,lineage;
   A1LevelKind kind;
   ENUM_TIMEFRAMES frame;
   bool support;
   int version,age,visits,bounces,penetrations,reclaims;
   datetime origin,created,confirmed,last_bounce;
   long since_bounce,age_seconds;
   double centre,lower,upper,atr,round_distance,opposing_distance,rejection_atr,compression;
};
struct A1Break
{
   A1Level original;
   A1BreakState state;
   datetime broken,cutoff;
   int elapsed;
   bool bullish;
};
struct A1Slot
{
   A1Level level;
   bool visiting,pierced,tracked;
};
struct A1Extremes
{
   double high,low;
   datetime high_at,low_at,start,finish,last;
   int bars;
   void Add(const MqlRates &b)
   {
      if(!bars || b.high>high) { high=b.high; high_at=b.time; }
      if(!bars || b.low<low) { low=b.low; low_at=b.time; }
      bars++; last=b.time+900;
   }
};

class CA1Levels
{
private:
   string symbol;
   A1LevelKind selected;
   A1Slot slots[];
   A1Level opening[];
   A1Break pending[];
   SnrFrame pivots[2];
   CSnrZoneBook books[2];
   MqlRates hours[24];
   int hourCount,observations,versions[8];
   double rolling[2],previous,m15atr,tr[12],hourATR;
   datetime origin,lastM15,lastHTF[2],asof;
   A1Extremes periods[3];
   bool detail;

   bool Selected(A1LevelKind kind) const
   { return kind==selected || (selected==L3_FX_DAY && kind>=L3_FX_DAY); }
   void Record(const A1Level &z,string action,datetime at) const
   {
      if(!detail) return;
      PrintFormat("strategy=A1 event=level action=%s at=%I64d id=%s kind=%s support=%d tf=%d origin=%I64d created=%I64d confirmed=%I64d lower=%.17g upper=%.17g atr=%.17g age=%d visits=%d bounces=%d penetrations=%d last_bounce=%I64d",
         action,(long)at,z.id,EnumToString(z.kind),z.support,(int)z.frame,(long)z.origin,
         (long)z.created,(long)z.confirmed,z.lower,z.upper,z.atr,z.age,z.visits,z.bounces,z.penetrations,(long)z.last_bounce);
   }
   void Remove(int i,datetime at,string reason)
   {
      if(slots[i].visiting) Record(slots[i].level,"CENSORED",at);
      Record(slots[i].level,reason,at);
      ArrayRemove(slots,i,1);
   }
   bool Publish(A1Level &z)
   {
      int n=ArraySize(slots);
      if(ArrayResize(slots,n+1,32)!=n+1) return false;
      ZeroMemory(slots[n]);
      z.symbol=symbol;
      z.id=z.lineage+"/v"+IntegerToString(z.version);
      z.centre=z.lower+(z.upper-z.lower)/2;
      double step=StringSubstr(symbol,3,3)=="JPY" ? 1.0 : .01;
      z.round_distance=MathAbs(z.centre-MathRound(z.centre/step)*step);
      z.opposing_distance=EMPTY_VALUE; z.rejection_atr=EMPTY_VALUE;
      z.since_bounce=-1; z.compression=EMPTY_VALUE;
      slots[n].level=z;
      Record(z,"PUBLISHED",z.confirmed);
      return true;
   }
   double Compression() const
   {
      if(observations<12) return EMPTY_VALUE;
      double recent=0,prior=0;
      for(int k=0;k<12;k++)
      {
         double value=tr[(observations-1-k)%12];
         if(k<4) recent+=value;
         else prior+=value;
      }
      return prior>0 ? 2*recent/prior : EMPTY_VALUE;
   }
   void Features(int i,datetime at,A1Level &z) const
   {
      z=slots[i].level;
      z.age_seconds=at-z.confirmed;
      if(z.last_bounce) z.since_bounce=at-z.last_bounce;
      z.compression=Compression();
      for(int j=0;j<ArraySize(slots);j++)
      {
         A1Level other=slots[j].level;
         if(other.support==z.support || (other.kind!=z.kind && (z.kind<L3_FX_DAY || other.kind<L3_FX_DAY))) continue;
         z.opposing_distance=MathMin(z.opposing_distance,MathAbs(other.centre-z.centre));
      }
   }
   void Visit(A1Slot &s,const MqlRates &b,double atr)
   {
      A1Level z=s.level;
      if(!s.visiting)
      {
         if(b.low>z.upper || b.high<z.lower || (z.support ? previous<=z.upper : previous>=z.lower)) return;
         s.visiting=true; s.pierced=false;
         s.level.visits++;
         Record(s.level,"VISIT",b.time+900);
      }
      if(z.support ? b.low<z.lower : b.high>z.upper) s.pierced=true;
      double clearance=z.support ? b.close-z.upper : z.lower-b.close;
      if(z.support ? b.close<z.lower : b.close>z.upper)
      {
         s.level.penetrations++;
         Record(s.level,"PENETRATION",b.time+900);
      }
      else if(clearance<=0) return;
      else if(s.pierced)
      {
         s.level.reclaims++;
         Record(s.level,"RECLAIM",b.time+900);
      }
      else
      {
         s.level.bounces++;
         s.level.last_bounce=b.time+900;
         s.level.rejection_atr=atr>0 ? clearance/atr : EMPTY_VALUE;
         Record(s.level,"BOUNCE",b.time+900);
      }
      s.visiting=false;
   }
   bool Replace(A1LevelKind kind,bool support,double price,datetime stamp,datetime end)
   {
      int key=2*((int)kind-(int)L2_ROLLING)+(support ? 1 : 0);
      for(int i=ArraySize(slots)-1;i>=0;i--)
         if(slots[i].level.kind==kind && slots[i].level.support==support) Remove(i,end,"REPLACED");
      if(!A1Measured(hourATR) || hourATR<=0) return true;
      A1Level z={};
      z.kind=kind; z.support=support; z.frame=kind==L2_ROLLING ? PERIOD_H1 : PERIOD_M15;
      z.origin=stamp; z.created=end; z.confirmed=end; z.atr=hourATR;
      z.lower=price-.30*hourATR; z.upper=price+.30*hourATR;
      z.lineage=symbol+"/"+EnumToString(kind)+(support ? "/L/" : "/H/")+IntegerToString(end);
      z.version=++versions[key];
      return Publish(z);
   }
   bool Rolling(const MqlRates &b,datetime end)
   {
      hours[hourCount%24]=b; hourCount++;
      if(hourCount<24) return true;
      A1Extremes range={};
      for(int j=0;j<24;j++) range.Add(hours[(hourCount+j)%24]);
      for(int side=0;side<2;side++)
      {
         double price=side==0 ? range.high : range.low;
         if(price==rolling[side]) continue;
         if(!Replace(L2_ROLLING,side==1,price,side==0 ? range.high_at : range.low_at,end)) return false;
         if(hourATR>0 && A1Measured(hourATR)) rolling[side]=price;
      }
      return true;
   }
   bool SyncPivots(int f,const MqlRates &b,datetime end,ENUM_TIMEFRAMES tf)
   {
      SnrFrameClose bar;
      if(!pivots[f].Advance(b,end,b.time>lastHTF[f],bar) || !bar.advanced) return false;
      double lo=b.close,hi=b.close;
      if((bar.pivot_low || bar.pivot_high) && !pivots[f].RecentRange(bar.pivot_index,bar.index,lo,hi)) return false;
      if(!books[f].ApplyClose(bar,b.close,lo,hi)) return false;
      SnrZoneView views[];
      if(!books[f].Snapshot(views)) return false;
      for(int i=ArraySize(slots)-1;i>=0;i--)
      {
         A1Level z=slots[i].level;
         if(z.kind!=L0_PIVOT || z.frame!=tf) continue;
         if(books[f].Status(z.lineage,z.version)!="ACTIVE")
         {
            SnrEndedZone old;
            if(!books[f].Archived(z.lineage,z.version,old)) return false;
            Remove(i,end,old.reason);
         }
         else slots[i].level.age++;
      }
      for(int i=0;i<ArraySize(views);i++)
      {
         SnrZoneView v=views[i];
         if(v.last_index!=bar.index) continue;
         A1Level z={};
         z.kind=L0_PIVOT; z.frame=tf; z.support=v.support; z.lineage=v.id; z.version=v.version;
         z.created=v.created; z.confirmed=end; z.origin=bar.pivot_time;
         z.atr=bar.atr; z.lower=v.lower; z.upper=v.upper;
         if(!Publish(z)) return false;
      }
      return true;
   }
   bool Swing(const A1FrameView &v,ENUM_TIMEFRAMES tf)
   {
      if(!v.confirmed || !A1Measured(v.atr) || v.atr<=0) return true;
      A1Level z={};
      z.kind=L1_SWING; z.frame=tf; z.support=!v.event.high; z.origin=v.event.extreme_open;
      z.created=v.closed; z.confirmed=v.closed; z.version=1; z.atr=v.atr;
      z.lineage=symbol+"/L1/"+EnumToString(tf)+"/"+IntegerToString(z.origin)+(z.support ? "/L" : "/H");
      double half=(tf==PERIOD_H4 ? .35 : .30)*v.atr;
      z.lower=v.event.price-half; z.upper=v.event.price+half;
      // A confirmed directional extreme bounds every intervening close, including a close seed.
      int winner=-1;
      double best=EMPTY_VALUE;
      for(int i=0;i<ArraySize(slots);i++)
      {
         A1Level a=slots[i].level;
         if(a.kind!=L1_SWING || a.frame!=tf || a.support!=z.support ||
            a.upper<z.lower || a.lower>z.upper ||
            MathMax(a.upper,z.upper)-MathMin(a.lower,z.lower)>1.5*v.atr) continue;
         double distance=MathAbs(a.centre-v.event.price);
         if(distance>best) continue;
         if(distance==best && winner>=0)
         {
            A1Level earlier=slots[winner].level;
            if(a.created>earlier.created || (a.created==earlier.created && StringCompare(a.lineage,earlier.lineage)>=0)) continue;
         }
         best=distance; winner=i;
      }
      if(winner>=0)
      {
         A1Level a=slots[winner].level;
         z.lower=MathMin(a.lower,z.lower); z.upper=MathMax(a.upper,z.upper);
         z.created=a.created; z.lineage=a.lineage; z.version=a.version+1;
         Remove(winner,v.closed,"MERGED");
      }
      return Publish(z);
   }
   void Collect(int k,const MqlRates &b,datetime local)
   {
      datetime date=local-local%86400;
      if(k==0 && local>=date+17*3600) date+=86400;
      MqlDateTime d;
      if(!TimeToStruct(date,d) || d.day_of_week==0 || d.day_of_week==6) return;
      datetime start=date+(k==0 ? -7 : 8)*3600,finish=date+(k==2 ? 16 : 17)*3600;
      if(local<start || local>=finish) return;
      datetime utcStart=b.time-(local-start),utcEnd=b.time+(finish-local);
      if(utcStart<origin) return;
      if(!periods[k].bars) { periods[k].start=utcStart; periods[k].finish=utcEnd; }
      periods[k].Add(b);
   }
public:
   bool Init(string pair,A1LevelSource source,datetime start,double predecessor,bool verbose)
   {
      if(pair=="" || start<=0 || !SnrPositive(predecessor)) return false;
      symbol=pair; origin=start; detail=verbose; previous=predecessor;
      observations=0; hourCount=0; m15atr=0; hourATR=EMPTY_VALUE; asof=start; lastM15=start;
      ArrayFree(opening); ArrayFree(slots); ArrayFree(pending); ArrayInitialize(versions,0); ArrayInitialize(rolling,0);
      for(int k=0;k<3;k++) ZeroMemory(periods[k]);
      switch(source)
      {
         case A1_LEVEL_PIVOT_ZONE: selected=L0_PIVOT; break;
         case A1_LEVEL_SWING: selected=L1_SWING; break;
         case A1_LEVEL_ROLLING_24: selected=L2_ROLLING; break;
         case A1_LEVEL_PREVIOUS_DAY: selected=L3_FX_DAY; break;
         default: return false;
      }
      for(int f=0;f<2;f++)
      {
         lastHTF[f]=start;
         ENUM_TIMEFRAMES tf=f==0 ? PERIOD_H1 : PERIOD_H4;
         if(selected==L0_PIVOT && (!pivots[f].Init(pair,tf,start,predecessor) || !books[f].Init(pair,tf))) return false;
      }
      return true;
   }
   bool Active(A1Level &out[],bool include_context=false) const
   {
      int n=0;
      if(ArrayResize(out,ArraySize(slots))!=ArraySize(slots)) return false;
      for(int i=0;i<ArraySize(slots);i++)
         if(include_context || Selected(slots[i].level.kind)) Features(i,asof,out[n++]);
      return ArrayResize(out,n)==n;
   }
   // The snapshot predates the most recent M15 candle and its visit outcomes.
   bool AtOpen(A1Level &out[],bool selected_only=false) const
   {
      int n=ArraySize(opening);
      if(ArrayResize(out,n)!=n) return false;
      int count=0;
      for(int i=0;i<n;i++)
         if(!selected_only || Selected(opening[i].kind)) out[count++]=opening[i];
      return ArrayResize(out,count)==count;
   }
   bool Broken(A1Break &out[]) const
   {
      int n=ArraySize(pending);
      if(ArrayResize(out,n)!=n) return false;
      for(int i=0;i<n;i++) out[i]=pending[i];
      return true;
   }
   void ExpireCutoff(datetime at)
   {
      for(int i=ArraySize(pending)-1;i>=0;i--)
         if(at>=pending[i].cutoff)
         {
            Record(pending[i].original,"CUTOFF",pending[i].cutoff);
            ArrayRemove(pending,i,1);
         }
   }
   bool Through(datetime at)
   {
      if(at<asof) return false;
      asof=at;
      ExpireCutoff(at);
      for(int k=0;k<3;k++)
      {
         A1Extremes p=periods[k];
         if(!p.bars || p.finish>at) continue;
         if(k==0 || (p.bars==(k==1 ? 36 : 32) && p.last==p.finish))
         {
            A1LevelKind kind=(A1LevelKind)((int)L3_FX_DAY+k);
            if(!Replace(kind,false,p.high,p.high_at,p.finish) || !Replace(kind,true,p.low,p.low_at,p.finish)) return false;
         }
         ZeroMemory(periods[k]);
      }
      return true;
   }
   bool Higher(int f,const MqlRates &b,const A1FrameView &v)
   {
      ENUM_TIMEFRAMES tf=f==0 ? PERIOD_H1 : PERIOD_H4;
      if(v.closed!=b.time+PeriodSeconds(tf) || b.time<lastHTF[f] || v.closed<asof) return false;
      if(f==0) hourATR=v.atr;
      if(selected==L0_PIVOT && !SyncPivots(f,b,v.closed,tf)) return false;
      lastHTF[f]=v.closed; asof=v.closed;
      for(int i=ArraySize(slots)-1;i>=0;i--)
      {
         A1Level z=slots[i].level;
         if(z.frame!=tf || z.kind==L0_PIVOT) continue;
         slots[i].level.age++;
         if(z.support ? b.close<z.lower : b.close>z.upper) Remove(i,v.closed,"INVALIDATED");
         else if(z.kind==L1_SWING && slots[i].level.age>=100) Remove(i,v.closed,"EXPIRED");
      }
      if(selected==L1_SWING) return Swing(v,tf);
      if(selected==L2_ROLLING && f==0) return Rolling(b,v.closed);
      return true;
   }
   bool Observe(const MqlRates &b,datetime london,datetime ny,datetime cutoff)
   {
      datetime end=b.time+900;
      if(b.time<lastM15 || end<asof || !Through(b.time)) return false;
      if(!Active(opening,true)) return false;
      double range=MathMax(previous,b.high)-MathMin(previous,b.low);
      m15atr+=(range-m15atr)/MathMin(14,observations+1);
      double atr=observations>=13 ? m15atr : 0;
      for(int i=ArraySize(pending)-1;i>=0;i--)
      {
         A1Break a=pending[i];
         bool wrong=a.bullish ? b.close<a.original.lower : b.close>a.original.upper;
         pending[i].elapsed++;
         if(wrong || end>=a.cutoff || pending[i].elapsed>=16)
         {
            Record(a.original,wrong ? "WRONG_EDGE" : (end>=a.cutoff ? "CUTOFF" : "TIMEOUT"),end);
            ArrayRemove(pending,i,1);
         }
      }
      for(int i=ArraySize(slots)-1;i>=0;i--)
      {
         A1Level z=slots[i].level;
         if(z.confirmed>b.time) continue;
         double beyond=z.support ? z.lower-b.close : b.close-z.upper;
         if(detail && !slots[i].visiting && b.low<=z.upper && b.high>=z.lower &&
            (z.support ? previous>z.upper : previous<z.lower))
         {
            A1Level prior=opening[i];
            PrintFormat("strategy=A1 event=approach id=%s open=%I64d age_seconds=%I64d prior_bounces=%d since_bounce=%I64d rejection_atr=%s round=%s opposing=%s compression=%s",
               prior.id,(long)b.time,prior.age_seconds,prior.bounces,prior.since_bounce,
               A1Number(prior.rejection_atr),A1Number(prior.round_distance),
               A1Number(prior.opposing_distance),A1Number(prior.compression));
         }
         bool crossed=z.support ? b.close<=z.lower-.25*atr : b.close>=z.upper+.25*atr;
         if(!slots[i].tracked && atr>0 && crossed)
         {
            if(Selected(z.kind) && end<cutoff)
            {
               int n=ArraySize(pending);
               if(ArrayResize(pending,n+1,16)!=n+1) return false;
               pending[n].original=opening[i];
               pending[n].state=BROKEN_AWAITING_RETEST; pending[n].bullish=!z.support;
               pending[n].broken=end; pending[n].cutoff=cutoff; pending[n].elapsed=0;
               slots[i].tracked=true;
               Record(z,"BROKEN_AWAITING_RETEST",end);
            }
            else if(z.kind!=L0_PIVOT) slots[i].tracked=true;
         }
         Visit(slots[i],b,atr);
         if(z.frame==PERIOD_M15) slots[i].level.age++;
         if(z.kind!=L0_PIVOT && (slots[i].tracked || (z.kind>=L3_FX_DAY && beyond>0)))
            Remove(i,end,"INVALIDATED");
      }
      Collect(0,b,ny); Collect(1,b,london); Collect(2,b,ny);
      tr[observations%12]=range; observations++; previous=b.close; lastM15=end; asof=end;
      return true;
   }
};
#endif
