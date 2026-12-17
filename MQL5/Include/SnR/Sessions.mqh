#ifndef SNR_SESSIONS_MQH
#define SNR_SESSIONS_MQH
#include "Clock.mqh"
#include "Config.mqh"

struct SnrBrokerWindow
{
   datetime open_utc,close_utc;
};
struct SnrSessionDay
{
   string symbol;
   datetime ny_date;  // Civil midnight of the NY calendar date.
   bool holiday;
   datetime broker_close_utc;
   datetime entry_cutoff_utc; // Zero only when the dated schedule has no separate cutoff.
};
struct SnrSessionResult
{
   bool eligible;
   datetime cutoff_utc,flatten_utc,boundary_utc;
   string reason;
};

bool SnrSessionAt(const string symbol,const datetime utc,const SnrSessionDay &day,
                  const SnrOffsetInterval &london[],const SnrOffsetInterval &ny[],
                  const SnrBrokerWindow &windows[],SnrSessionResult &out,const int cutoff_minutes=960)
{
   ZeroMemory(out);
   out.reason="UNVERIFIED_CALENDAR";
   datetime uk_local,ny_local;
   if(cutoff_minutes<0 || cutoff_minutes>1005 || StringLen(symbol)==0 || day.symbol!=symbol || day.ny_date<=0 || (long)day.ny_date%86400!=0 ||
      day.ny_date>SNR_MAX_DATETIME-86400 ||
      SnrConvertTime(ny,utc,false,ny_local)!=SNR_TIME_OK ||
      SnrConvertTime(london,utc,false,uk_local)!=SNR_TIME_OK ||
      ny_local<day.ny_date || ny_local>=day.ny_date+86400) return false;
   datetime regular_cut,regular_flat;
   if(SnrConvertTime(ny,day.ny_date+cutoff_minutes*60,true,regular_cut)!=SNR_TIME_OK ||
      SnrConvertTime(ny,day.ny_date+16*3600+45*60,true,regular_flat)!=SNR_TIME_OK ||
      SnrConvertTime(ny,day.ny_date+17*3600,true,out.boundary_utc)!=SNR_TIME_OK) return false;
   int n=ArraySize(windows);
   if(day.holiday)
   {
      if(n!=0 || day.broker_close_utc!=0 || day.entry_cutoff_utc!=0) return false;
      out.reason="BROKER_HOLIDAY"; return true;
   }
   if(n==0 || day.broker_close_utc<=900 || day.entry_cutoff_utc<0 ||
      day.entry_cutoff_utc>day.broker_close_utc ||
      windows[n-1].close_utc!=day.broker_close_utc) return false;
   bool broker_open=false;
   for(int i=0;i<n;i++)
   {
      if(windows[i].open_utc<0 || windows[i].close_utc<=windows[i].open_utc ||
         (i>0 && windows[i].open_utc<windows[i-1].close_utc)) return false;
      if(utc>=windows[i].open_utc && utc<windows[i].close_utc) broker_open=true;
   }
   out.flatten_utc=(datetime)MathMin(regular_flat,day.broker_close_utc-900);
   out.cutoff_utc=(datetime)MathMin(regular_cut,out.flatten_utc);
   if(day.entry_cutoff_utc>0 && day.entry_cutoff_utc<out.cutoff_utc) out.cutoff_utc=day.entry_cutoff_utc;
   MqlDateTime uk,us;
   if(!TimeToStruct(uk_local,uk) || !TimeToStruct(ny_local,us)) return false;
   if(us.day_of_week==0 || us.day_of_week==6) out.reason="NY_WEEKEND";
   else if(utc>=out.cutoff_utc) out.reason="ENTRY_CUTOFF";
   else if(!broker_open) out.reason="BROKER_CLOSED";
   else if(!(uk.day_of_week>=1 && uk.day_of_week<=5 && uk.hour>=8 && uk.hour<17) &&
           !(us.hour>=8 && us.hour*60+us.min<cutoff_minutes)) out.reason="OUTSIDE_SESSION";
   else { out.eligible=true; out.reason="SESSION_OPEN"; }
   return true;
}

// One record per owned exposure/working intent. The coordinator persists this
// with its identity before sending and restores it before admissions resume.
class CSnrClosure
{
private:
   datetime deadline,boundary,first_due,overnight,flat_at;
public:
   CSnrClosure(void) { Reset(); }
   void Reset(void) { deadline=0; boundary=0; first_due=0; overnight=0; flat_at=0; }
   bool Arm(const SnrSessionResult &day)
   {
      if(deadline!=0 || !day.eligible || day.flatten_utc<=0 || day.flatten_utc>=day.boundary_utc) return false;
      deadline=day.flatten_utc; boundary=day.boundary_utc; return true;
   }
   // Caller supplies reconciled, ticket-specific evidence. While ownership is
   // uncertain the deadline survives; no ticket-level command is authorized.
   bool Observe(const datetime utc,const bool verified_flat,const bool ownership_proven,
                const bool command_outstanding)
   {
      if(deadline==0 || flat_at>0 || utc<=0) return false;
      if(verified_flat) { if(ownership_proven) flat_at=utc; return false; }
      if(utc>=deadline && first_due==0) first_due=utc;
      if(utc>=boundary && ownership_proven && overnight==0) overnight=utc;
      return utc>=deadline && ownership_proven && !command_outstanding;
   }
   bool Overdue(const datetime utc) const { return deadline>0 && utc>=deadline && flat_at==0; }
   datetime FirstDue(void) const { return first_due; }
   datetime Overnight(void) const { return overnight; }
   datetime FlatAt(void) const { return flat_at; }
   string Save(void) const
   {
      return "closure1|"+IntegerToString(deadline)+"|"+IntegerToString(boundary)+"|"+
             IntegerToString(first_due)+"|"+IntegerToString(overnight)+"|"+IntegerToString(flat_at);
   }
   bool Restore(const string record)
   {
      if(deadline!=0) return false;
      string f[];
      if(StringSplit(record,'|',f)!=6 || f[0]!="closure1") return false;
      long v[5];
      for(int i=0;i<5;i++)
      {
         v[i]=StringToInteger(f[i+1]);
         if(IntegerToString(v[i])!=f[i+1] || v[i]<0 || v[i]>SNR_MAX_DATETIME) return false;
      }
      if(v[0]<=0 || v[1]<=v[0] || (v[2]>0 && v[2]<v[0]) ||
         (v[3]>0 && (v[3]<v[1] || v[2]==0 || v[3]<v[2])) ||
         (v[4]>0 && (v[4]<v[2] || v[4]<v[3]))) return false;
      deadline=(datetime)v[0]; boundary=(datetime)v[1]; first_due=(datetime)v[2];
      overnight=(datetime)v[3]; flat_at=(datetime)v[4]; return true;
   }
};
#endif
