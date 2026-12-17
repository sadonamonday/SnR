#property strict
#include <SnR/Sessions.mqh>
#include <SnR/Journal.mqh>
#include <SnR/Risk.mqh>
void Check(const string name,const bool ok,int &f)
{ PrintFormat("%s %s",ok ? "PASS" : "FAIL",name); if(!ok) f++; }
void Map(SnrOffsetInterval &r[],const datetime spring,const datetime fall,const int winter)
{
   ArrayResize(r,3);
   r[0].from_utc=D'2024.01.01'; r[0].until_utc=spring; r[0].offset_seconds=winter;
   r[1].from_utc=spring; r[1].until_utc=fall; r[1].offset_seconds=winter+3600;
   r[2].from_utc=fall; r[2].until_utc=D'2025.01.01'; r[2].offset_seconds=winter;
}
void Day(const datetime date,const datetime start,const datetime stop,SnrSessionDay &day,SnrBrokerWindow &windows[])
{
   ZeroMemory(day); day.symbol="EURUSD"; day.ny_date=date; day.broker_close_utc=stop;
   ArrayResize(windows,1); windows[0].open_utc=start; windows[0].close_utc=stop;
}
long Ms(const datetime t) { return (long)t*1000; }
int OnStart()
{
   int f=0;
   SnrOffsetInterval ny[],uk[];
   Map(ny,D'2024.03.10 07:00',D'2024.11.03 06:00',-18000);
   Map(uk,D'2024.03.31 01:00',D'2024.10.27 01:00',0);
   SnrSessionDay d; SnrBrokerWindow w[]; SnrSessionResult out;
   datetime dates[]={D'2024.03.11',D'2024.10.28'};
   for(int i=0;i<2;i++)
   {
      datetime date=dates[i]; Day(date,date+4*3600,date+21*3600,d,w);
      Check("London opens 08:00 UTC during mismatch",SnrSessionAt("EURUSD",date+8*3600,d,uk,ny,w,out) &&
            out.eligible && out.cutoff_utc==date+20*3600,f);
      Check("before London opens",SnrSessionAt("EURUSD",date+8*3600-1,d,uk,ny,w,out) && !out.eligible,f);
      Check("NY 16:00 excluded",SnrSessionAt("EURUSD",date+20*3600,d,uk,ny,w,out) &&
            !out.eligible && out.reason=="ENTRY_CUTOFF",f);
   }
   Day(D'2024.11.29',D'2024.11.29 05:00',D'2024.11.29 19:00',d,w);
   d.entry_cutoff_utc=D'2024.11.29 18:30';
   Check("A5 entry 13:29:59 permitted",SnrSessionAt("EURUSD",D'2024.11.29 18:29:59',d,uk,ny,w,out) &&
         out.eligible && out.flatten_utc==D'2024.11.29 18:45',f);
   Check("A5 submission at 13:30 excluded",SnrSessionAt("EURUSD",D'2024.11.29 18:30',d,uk,ny,w,out) &&
         !out.eligible && out.reason=="ENTRY_CUTOFF",f);
   d.entry_cutoff_utc=0;
   Check("A5 earlier flatten constrains admission",SnrSessionAt("EURUSD",D'2024.11.29 18:40',d,uk,ny,w,out) &&
         out.eligible && out.cutoff_utc==D'2024.11.29 18:45',f);
   CSnrClosure record;
   string run="closure-"+IntegerToString(ChartID())+"-"+IntegerToString((long)GetTickCount64());
   CSnrJournal journal;
   string reason,identity=SnrHash("EURUSD:fixture:owned-ticket:1");
   bool created=journal.Open(run,identity,true,reason);
   bool persisted=created && record.Arm(out) && journal.Append(1,true,record.Save(),reason);
   journal.Close();
   SnrJournalRecord event; bool available=false;
   CSnrClosure restart;
   Check("Friday restart restores absolute deadline",persisted && journal.Open(run,identity,false,reason) &&
         journal.Next(event,available,reason) && available && event.checkpoint && restart.Restore(event.payload),f);
   datetime friday=D'2024.11.29 22:05';
   Check("reconnect after NY boundary flags owned exposure",restart.Observe(friday,false,true,false) &&
         restart.Overdue(friday) && restart.Overnight()==friday && restart.FirstDue()==friday,f);
   Check("pending close never duplicates",!restart.Observe(friday+1,false,true,true) && restart.Overdue(friday+1),f);
   Check("failed attempt eligible again after reconciliation",restart.Observe(friday+2,false,true,false),f);
   Check("unknown ownership holds overdue state",!restart.Observe(friday+3,false,false,false) && restart.Overdue(friday+3),f);
   datetime sunday=D'2024.12.01 21:58';
   Check("verified flat retained with incident",!restart.Observe(sunday,true,true,false) &&
         !restart.Overdue(sunday) && restart.FlatAt()==sunday && restart.Overnight()==friday,f);
   journal.Close();
   if(created) Check("clean owned scratch",FileDelete("SnR-foundation-"+run+".bin"),f);
   CSnrPortfolioRisk risk;
   bool capital=risk.StartNew("FridayQA",10000) &&
                risk.Observe(Ms(friday),Ms(D'2024.11.29 22:00'),10000,true,false,true,false);
   Check("late Friday cannot create day reference",capital && !risk.Ready(),f);
   Check("Sunday reconciliation alone cannot re-enable entries",
         risk.Observe(Ms(sunday),Ms(D'2024.11.30 22:00'),10000,true,true,false,false) && !risk.Ready(),f);
   Check("reliable Sunday 17:00 establishes reference",
         risk.Observe(Ms(D'2024.12.01 22:00'),Ms(D'2024.12.01 22:00'),10000,true,true,false,false) && risk.Ready(),f);
   Day(D'2024.12.01',D'2024.12.01 21:55',D'2024.12.01 22:05',d,w);
   Check("Sunday entry stays blocked",SnrSessionAt("EURUSD",D'2024.12.01 22:00',d,uk,ny,w,out) && !out.eligible,f);
   Day(D'2024.12.02',D'2024.12.02 05:00',D'2024.12.02 22:00',d,w);
   Check("Monday 03:00 NY eligible",SnrSessionAt("EURUSD",D'2024.12.02 08:00',d,uk,ny,w,out) && out.eligible,f);
   Check("no implicit next-day calendar",!SnrSessionAt("EURUSD",D'2024.12.03 08:00',d,uk,ny,w,out),f);
   Check("no implicit symbol calendar",!SnrSessionAt("USDJPY",D'2024.12.02 08:00',d,uk,ny,w,out),f);
   ArrayResize(w,2); w[1].open_utc=D'2024.12.02 14:00'; w[1].close_utc=d.broker_close_utc;
   w[0].close_utc=D'2024.12.02 13:00';
   Check("broker break closes admission",SnrSessionAt("EURUSD",D'2024.12.02 13:15',d,uk,ny,w,out) &&
         !out.eligible && out.reason=="BROKER_CLOSED",f);
   d.holiday=true; d.broker_close_utc=0; ArrayFree(w);
   Check("dated holiday",SnrSessionAt("EURUSD",D'2024.12.02 12:00',d,uk,ny,w,out) &&
         out.reason=="BROKER_HOLIDAY" && !out.eligible,f);
   PrintFormat("Session fixture failures: %d",f); return f;
}
