#property strict
#include <SnR/Admission.mqh>
void SetRow(SnrObservation &r,const long t)
{
   ZeroMemory(r); r.close_ms=t; r.now_ms=t+1000; r.tick_ms=t+100; r.receipt_ms=t+500;
   r.candidate=true; r.new_tick=true; r.continuity=true;
   r.close_session_ok=true; r.send_session_ok=true; r.version_ok=true; r.owned_clear=true; r.can_trade=true;
   r.ask=101; r.bid=100; r.preflight_ask=101; r.preflight_bid=100;
}
string First(SnrObservation &r)
{
   CSnrAdmission pump;
   SnrObservation rows[7]; ZeroMemory(rows);
   rows[0]=r; SnrAdmission decisions[];
   if(!pump.Seal(rows,60000,0,decisions) || ArraySize(decisions)!=1) return "NONE";
   return decisions[0].reason;
}
void Check(const string name,const bool ok,int &failures)
{ PrintFormat("%s %s",ok ? "PASS" : "FAIL",name); if(!ok) failures++; }
int OnStart()
{
   int f=0; CSnrAdmission pump; const long t=100000;
   SnrObservation rows[7]; ZeroMemory(rows);
   SetRow(rows[0],t); SetRow(rows[1],t); rows[0].new_tick=false;
   SnrAdmission d[];
   Check("A1 GBP actionable while EUR silent",pump.Seal(rows,60000,0,d) && ArraySize(d)==1 && d[0].rank==1,f);
   rows[0].new_tick=true;
   Check("A1 EUR in later batch, GBP consumed",pump.Seal(rows,60000,0,d) && ArraySize(d)==1 && d[0].rank==0,f);
   SetRow(rows[0],t*2); SetRow(rows[1],t*2); SetRow(rows[6],t+1);
   Check("A2 older closes first then canonical rank",pump.Seal(rows,60000,0,d) && ArraySize(d)==3 &&
         d[0].rank==6 && d[1].rank==0 && d[2].rank==1,f);
   SnrObservation r; SetRow(r,t); r.tick_ms=t;
   Check("equal timestamp ambiguous",First(r)=="QUOTE_ORDER_UNKNOWN",f);
   r.exact_close_proven=true; r.now_ms=t+60000;
   Check("proven equal stamp and inclusive deadline",First(r)=="OBSERVATION_ACCEPTED",f);
   r.now_ms++; Check("deadline plus one ms",First(r)=="DEADLINE",f);
   SetRow(r,t); r.replayed=true; Check("recovered tick suppressed",First(r)=="MISSED_OR_REPLAYED",f);
   SetRow(r,t); r.preflight_ask--; Check("improved but changed price rejected",First(r)=="QUOTE_CHANGED_OR_INVALID",f);
   SetRow(r,t); r.missed_tick=true; Check("known missed tick",First(r)=="MISSED_OR_REPLAYED",f);
   SetRow(r,t); r.send_session_ok=false; Check("submission cutoff",First(r)=="SESSION_CLOSED",f);
   long marks[7]; for(int i=0;i<7;i++) marks[i]=pump.Watermark(i);
   CSnrAdmission restored;
   Check("restored decisions stay consumed",restored.Restore(marks) && restored.Seal(rows,60000,0,d) && ArraySize(d)==0,f);
   PrintFormat("Admission fixture failures: %d",f); return f;
}
