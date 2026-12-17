#property strict
#include <SnR/Zones.mqh>

void ZoneCheck(const string name,const bool passed,int &failures)
{
   if(!passed) failures++;
   PrintFormat("%s %s",passed ? "PASS" : "FAIL",name);
}

datetime ZTime(const int index) { return D'2020.01.01'+3600*index; }

// These tests isolate the zone contract by supplying already confirmed pivots.
bool ZClose(CSnrZoneBook &book,const int index,const double close=104,
            const double low_pivot=0,const double atr=10.0/3.0,
            const double high_pivot=0,const double earlier_close=0,
            const int clock_gap=0)
{
   SnrFrameClose bar;
   ZeroMemory(bar);
   bar.advanced=true; bar.index=index; bar.close_time=ZTime(index)+clock_gap;
   bar.atr_valid=index>=14; bar.atr=atr;
   bar.pivot_low=low_pivot>0; bar.pivot_low_price=low_pivot;
   bar.pivot_high=high_pivot>0; bar.pivot_high_price=high_pivot;
   bar.pivot_index=index-2; bar.pivot_time=ZTime(index-3)+clock_gap;
   double prior=earlier_close>0 ? earlier_close : close;
   return book.ApplyClose(bar,close,MathMin(prior,close),MathMax(prior,close));
}

bool ZRange(CSnrZoneBook &book,const int first,const int last,const double close=104)
{
   for(int i=first;i<=last;i++) if(!ZClose(book,i,close)) return false;
   return true;
}

bool ZInit(CSnrZoneBook &book)
{
   return book.Init("FIX",PERIOD_H1) && ZRange(book,1,19);
}

void ZLifecycle(int &failures)
{
   SnrZoneView s[];
   CSnrZoneBook b;
   SnrPivotDisposition p;
   bool pre=ZInit(b) && ZClose(b,20,104,101,10.0/3.0,0,99);
   ZoneCheck("U03 preconfirmation breach consumed",pre && b.PivotCount()==1 && b.Pivot(0,p) &&
             p.reason=="PRECONFIRMATION_BREACH" && b.Snapshot(s) && ArraySize(s)==0,failures);
   bool created=ZClose(b,21,104,101) && b.Snapshot(s) && ArraySize(s)==1;
   ZoneCheck("U03 confirmation geometry",created && s[0].lower==100 && s[0].upper==102,failures);
   if(!created) return;
   string id=s[0].id;
   bool edge=ZClose(b,22,100,0,80) && b.Snapshot(s) && ArraySize(s)==1;
   ZoneCheck("U03 far edge equality and unchanged bounds after ATR change",
             edge && s[0].lower==100 && s[0].upper==102,failures);
   SnrEndedZone retired;
   ZoneCheck("U03 strict breach retires",ZClose(b,23,99.99) && b.Status(id,1)=="ZONE_RETIRED" &&
             b.Archived(id,1,retired) && retired.reason=="BROKEN",failures);
   CSnrZoneBook overlap;
   bool tied=ZInit(overlap) && ZClose(overlap,20,110,98,2) &&
             ZClose(overlap,21,110,102,2) && ZClose(overlap,22,110,100,5) &&
             overlap.Snapshot(s) && ArraySize(s)==2;
   ZoneCheck("U03 equidistant merge chooses older lineage and one candidate",
             tied && s[0].version==2 && s[1].version==1,failures);
   CSnrZoneBook width;
   bool cap=ZInit(width) && ZClose(width,20,110,100,5) && ZClose(width,21,110,100,2) &&
            width.Snapshot(s) && ArraySize(s)==1;
   ZoneCheck("U03 union exactly 1.5 ATR eligible",cap && s[0].version==2,failures);
   ZoneCheck("U03 over-width union creates second lineage",ZClose(width,22,110,100,1.99) &&
             width.Snapshot(s) && ArraySize(s)==2,failures);
   CSnrZoneBook expiry;
   bool aged=ZInit(expiry) && ZClose(expiry,20,104,101) && ZRange(expiry,21,119) &&
             expiry.Snapshot(s) && ArraySize(s)==1;
   ZoneCheck("U03 age 99 remains active",aged && s[0].age==99,failures);
   if(!aged) return;
   id=s[0].id;
   ZoneCheck("U03 A4 actual bar 100 expires before touching confirmation despite weekend",
             ZClose(expiry,120,104,101,10.0/3.0,0,0,172800) && expiry.Snapshot(s) &&
             ArraySize(s)==1 && s[0].id!=id && s[0].version==1 &&
             expiry.Archived(id,1,retired) && retired.reason=="EXPIRED" && retired.view.age==100,failures);
   CSnrZoneBook dual;
   bool both=ZInit(dual) && ZClose(dual,20,100,99,5,101) && dual.Snapshot(s) && ArraySize(s)==2;
   ZoneCheck("U03 dual confirmation independent high before low",both && !s[0].support && s[1].support &&
             dual.Pivot(0,p) && StringSubstr(p.key,StringLen(p.key)-2)=="/H",failures);
   CSnrZoneBook h4;
   ZoneCheck("U03 independent H4 context book",h4.Init("FIX",PERIOD_H4) && ZRange(h4,1,19) &&
             ZClose(h4,20,104,101,10) && h4.Snapshot(s) && ArraySize(s)==1 && s[0].lower==97.5 &&
             dual.Snapshot(s) && ArraySize(s)==2,failures);
}

void ZVisits(int &failures)
{
   CSnrZoneBook b;
   SnrZoneView s[];
   datetime t=ZTime(20);
   bool ready=ZInit(b) && ZClose(b,20,104,101);
   bool run=ready && b.Observe(t+900,103,104,101,101) &&
            b.Observe(t+1800,101,102,100,102) && b.Observe(t+2700,102,105,101,104);
   SnrZoneVisit e;
   ZoneCheck("U04 multi-candle ordinary bounce with boundary close",
             run && b.Event(0,e) && e.outcome=="BOUNCE" && e.dwell==3 &&
             e.favorable_excursion==3 && e.adverse_excursion==0 && !e.pierced,failures);
   ZoneCheck("U04 pierce and favorable exit is reclaim",
             b.Observe(t+3600,104,106,98,105) && b.Event(1,e) &&
             e.outcome=="RECLAIM" && e.pierced && e.adverse_excursion==2,failures);
   ZoneCheck("U04 adverse close is penetration",b.Observe(t+4500,105,106,98,99) &&
             b.Event(2,e) && e.outcome=="PENETRATION" && b.Snapshot(s) &&
             ArraySize(s)==1 && s[0].visits==3 && s[0].bounces==1,failures);
   CSnrZoneBook resistance;
   bool mirror=ZInit(resistance) && ZClose(resistance,20,100,0,10.0/3.0,103) &&
               resistance.Observe(t+900,100,104,99,101);
   ZoneCheck("U04 resistance equality mirrors ordinary bounce",mirror &&
             resistance.Event(0,e) && e.outcome=="BOUNCE",failures);
   ZoneCheck("U04 censor unfinished visit at observation end",
             resistance.Observe(t+1800,101,104,100,103) && resistance.FinishObservation(t+1800) &&
             resistance.Event(1,e) && e.outcome=="CENSORED_END",failures);
}

void ZBoundary(const bool inside,int &failures)
{
   CSnrZoneBook b;
   SnrZoneView frozen[],next[];
   SnrEndedZone old;
   SnrZoneVisit e;
   datetime t=ZTime(21);
   bool ready=ZInit(b) && ZClose(b,20,104,101) && ZClose(b,21,104,101) &&
              b.Observe(t+900,103,104,101,104) && b.Observe(t+1800,104,104,101,103) &&
              b.Snapshot(frozen) && ArraySize(frozen)==1;
   if(!ready) { ZoneCheck("A4 base construction",false,failures); return; }
   string id=frozen[0].id;
   bool done=b.Lock(id,20200101) && b.Observe(t+3600,103,104,101,inside ? 101 : 104) &&
             ZClose(b,22,inside ? 101 : 104,99) && b.Archived(id,2,old) &&
             b.Snapshot(next) && ArraySize(next)==1;
   ZoneCheck(inside ? "A4 open visit censored at merge" : "A4 closing bounce archived before merge",
             done && old.view.visits==(inside ? 2 : 3) && old.view.bounces==old.view.visits &&
             b.Event(2,e) && e.outcome==(inside ? "CENSORED_MERGED" : "BOUNCE"),failures);
   ZoneCheck("A4 frozen opening version and successor zero counters",
             done && frozen[0].version==2 && frozen[0].visits==2 && frozen[0].bounces==2 &&
             next[0].id==id && next[0].version==3 && next[0].visits==0 && next[0].bounces==0 &&
             next[0].lower==98 && next[0].upper==102 && b.Locked(id,20200101) &&
             !b.Locked(id,20200102) && b.Status(id,2)=="VERSION_CHANGED",failures);
}

bool ZLineage(CSnrZoneBook &b,const int first,const int last)
{
   for(int i=first;i<=last;i++)
   {
      if(!ZClose(b,i,104,(i==20 || i==110 || i==200 || i==290) ? 101 : 0)) return false;
      if(i==110)
      {
         SnrZoneView v[];
         if(!b.Snapshot(v) || ArraySize(v)!=1 || !b.Lock(v[0].id,20200102)) return false;
      }
      if(i==300 && !b.Observe(ZTime(i)+900,104,105,101,104)) return false;
   }
   return true;
}

void ZHistory(int &failures)
{
   CSnrZoneBook full,resumed;
   SnrZoneView a[],b[];
   bool ok=full.Init("FIX",PERIOD_H1) && ZLineage(full,1,150) && resumed.CopyFrom(full) &&
           ZLineage(full,151,310) && ZLineage(resumed,151,310) &&
           full.Snapshot(a) && resumed.Snapshot(b) && ArraySize(a)==1 && ArraySize(b)==1;
   ZoneCheck("A4 four constituents lineage age 290 latest age 20",ok &&
             a[0].first_index==20 && a[0].last_index==290 && a[0].lineage_age==290 &&
             a[0].age==20 && a[0].version==4 && a[0].constituents==4,failures);
   ZoneCheck("A4 checkpoint restores lineage counts and lock",ok &&
             a[0].id==b[0].id && b[0].constituents==4 && b[0].version==4 &&
             a[0].visits==1 && a[0].bounces==1 && b[0].visits==1 && b[0].bounces==1 &&
             resumed.Locked(a[0].id,20200102) && resumed.PivotCount()==4 && resumed.EventCount()==1,failures);
   ZoneCheck("A4 longer replay cannot change captured prefix",ok && ZRange(full,311,390) &&
             full.Status(a[0].id,4)=="ZONE_RETIRED" && a[0].version==4 && a[0].age==20 &&
             resumed.Status(a[0].id,4)=="ACTIVE",failures);
   CSnrZoneBook late;
   SnrZoneView c[];
   bool truncated=late.Init("FIX",PERIOD_H1);
   for(int i=61;i<=310 && truncated;i++)
      truncated=ZClose(late,i-60,104,(i==110 || i==200 || i==290) ? 101 : 0,
                       10.0/3.0,0,0,60*3600);
   ZoneCheck("A4 empty replay from index 61 loses founding pivot",ok && truncated &&
             late.Snapshot(c) && ArraySize(c)==1 && c[0].id!=a[0].id && c[0].version==3 &&
             c[0].constituents==3 && c[0].lineage_age==200 && c[0].age==20,failures);
}

int OnStart(void)
{
   int failures=0;
   ZLifecycle(failures);
   ZVisits(failures);
   ZBoundary(false,failures);
   ZBoundary(true,failures);
   ZHistory(failures);
   PrintFormat("Zone fixture failures: %d",failures);
   return failures;
}
