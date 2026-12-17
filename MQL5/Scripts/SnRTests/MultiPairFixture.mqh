#ifndef SNR_MULTI_PAIR_FIXTURE
#define SNR_MULTI_PAIR_FIXTURE
#include <SnR/ReplayPortfolio.mqh>
#include "AnalyticalBars.mqh"

void FixtureCalendar(const string pair,const datetime close,SnrPollCalendar &c)
{
   datetime date=(datetime)(((long)close-5*3600)/86400*86400);
   c.day.symbol=pair; c.day.ny_date=date; c.day.holiday=false;
   c.day.broker_close_utc=date+22*3600; c.day.entry_cutoff_utc=0;
   ArrayResize(c.windows,1); c.windows[0].open_utc=date+5*3600;
   c.windows[0].close_utc=c.day.broker_close_utc;
}

void Check(const string name,const bool ok,int &failures)
{ PrintFormat("%s %s",ok ? "PASS" : "FAIL",name); if(!ok) failures++; }
int SnrRunMultiPairFixture()
{
   int f=0;
   CSnrReplayPortfolio test;
   string run="multi-"+IntegerToString((long)GetTickCount64()),reason;
   double seed[7]; ArrayInitialize(seed,100);
   const datetime origin=D'2024.01.01 06:00';
   string manifest=SnrHash("synthetic-seven-series-v1");
   bool ok=test.Init(run,manifest,"qa",17,true,10000,origin,seed,reason);
   Check("dedicated synthetic seven-pair portfolio",ok,f);
   if(!ok) return f;
   MqlRates hour={},four={};
   long candidate_at=0;
   SnrObservation rows[7]; SnrSizingInput terms[7]; SnrOwnerProof proofs[7]; SnrAdmission results[];
   SnrPollCalendar calendar[7];
   SnrOffsetInterval london[1],ny[1];
   london[0].from_utc=origin; london[0].until_utc=D'2024.03.01'; london[0].offset_seconds=0;
   ny[0]=london[0]; ny[0].offset_seconds=-18000;
   ZeroMemory(rows); ZeroMemory(terms); ZeroMemory(proofs);
   for(int i=0;i<5400 && ok && candidate_at==0;i++)
   {
      MqlRates bar=Bar(i,false); bar.time=origin+900*i;
      Aggregate(hour,bar,i%4==0); Aggregate(four,bar,i%16==0);
      for(int k=0;k<7;k++)
      {
         SnrSignal s;
         FixtureCalendar(test.Pair(k),bar.time+900,calendar[k]);
         if(!test.CloseBar(k,bar,bar.time+900,calendar[k].day.ny_date,i%4==3,hour,i%16==15,four,s)) { ok=false; break; }
         if(s.reason!="A0_CANDIDATE") continue;
         SnrSessionResult session;
         if(!SnrSessionAt(test.Pair(k),s.scheduled_close,calendar[k].day,london,ny,calendar[k].windows,session) ||
            !session.eligible)
         {
            if(k==0) PrintFormat("Candidate at %s excluded: %s",TimeToString(s.scheduled_close),session.reason);
            continue;
         }
         candidate_at=(long)s.scheduled_close*1000;
         rows[k].close_ms=candidate_at; rows[k].tick_ms=candidate_at+1;
         rows[k].receipt_ms=candidate_at+2; rows[k].now_ms=candidate_at+3;
         rows[k].new_tick=true; rows[k].continuity=true;
         rows[k].close_session_ok=true; rows[k].send_session_ok=true;
         rows[k].can_trade=true; rows[k].owned_clear=true;
         rows[k].bid=(long)MathRound(bar.close*10000); rows[k].ask=rows[k].bid+1;
         rows[k].preflight_bid=rows[k].bid; rows[k].preflight_ask=rows[k].ask;
         terms[k].equity=10000; terms[k].point=.0001; terms[k].tick_points=1;
         terms[k].bid_points=rows[k].bid; terms[k].ask_points=rows[k].ask;
         terms[k].cash_per_price_unit_per_lot=100; terms[k].volume_unit=.01;
         terms[k].min_units=1; terms[k].step_units=1; terms[k].max_units=10000;
         terms[k].free_margin=10000; terms[k].margin_per_lot=100;
         proofs[k].symbol=test.Pair(k); proofs[k].account="qa"; proofs[k].magic=17;
         proofs[k].dedicated=true; proofs[k].complete=true;
      }
   }
   Check("seven independent analytical signals at one synthetic close",ok && candidate_at>0 && rows[6].close_ms==candidate_at,f);
   long boundary=((long)calendar[0].day.ny_date-86400+22*3600)*1000;
   ok=test.Observe(boundary,boundary,10000,true,true,false,false,reason) &&
      test.Observe(candidate_at,boundary,10000,true,true,false,false,reason) &&
      test.Poll(rows,terms,proofs,calendar,london,ny,1000,0,results,reason);
   if(ok) for(int i=0;i<ArraySize(results);i++) PrintFormat("rank %d %s",results[i].rank,results[i].reason);
   Check("ranked signals share one risk manager and command port",ok && ArraySize(results)==7 &&
         results[0].reason=="SYNTHETIC_SEND_ATTEMPTED" && results[1].reason=="SYNTHETIC_SEND_ATTEMPTED" &&
         results[2].reason=="SYNTHETIC_SEND_ATTEMPTED" && results[3].reason=="SLOT_LIMIT" &&
         test.Slots()==3 && test.Commands()==3,f);
   Check("repeat batch cannot re-issue any command",test.Poll(rows,terms,proofs,calendar,london,ny,1000,0,results,reason) &&
         ArraySize(results)==0 && test.Commands()==3,f);
   test.Close();
   CSnrReplayPortfolio restored;
   Check("cold restart preserves all unresolved reservations",restored.Init(run,manifest,"qa",17,false,0,origin,seed,reason) &&
         restored.Slots()==3 && restored.Commands()==0,f);
   restored.Close();
   Check("remove test-owned journals",FileDelete("SnR-foundation-"+run+".bin") &&
         FileDelete("SnR-foundation-"+run+"-polls.bin"),f);
   PrintFormat("MultiPair fixture failures: %d",f); return f;
}

#endif
