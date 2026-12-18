#ifndef SNR_PORTFOLIO_RISK_MQH
#define SNR_PORTFOLIO_RISK_MQH
#include "Config.mqh"
#include "Sizing.mqh"

// Remaining downside starts at the current liquidation quote. Supply only
// costs still outstanding for the held volume and conversion at this mark.
bool SnrRemainingDownside(const bool buy,const long bid,const long ask,const long stop,
                          const double cash_per_point_per_lot,const double lots,
                          const double remaining_fees,const double adverse_slippage,double &out)
{
   out=0;
   if(bid<=0 || ask<bid || ask>SNR_MAX_POINTS || stop<=0 || stop>SNR_MAX_POINTS ||
      !SnrPositive(cash_per_point_per_lot) || !SnrPositive(lots) ||
      !SnrNonnegative(remaining_fees) || !SnrNonnegative(adverse_slippage)) return false;
   double loss=(double)(buy ? bid-stop : stop-ask)*cash_per_point_per_lot*lots+
               remaining_fees+adverse_slippage;
   if(!MathIsValidNumber(loss)) return false;
   out=MathMax(0,loss);
   return true;
}

struct SnrRiskSlot
{
   string intent;
   bool buy;
   double open_initial,residual,downside;
   long marked;
};

class CSnrPortfolioRisk
{
private:
   string run_id;
   double peak,day_reference,equity;
   long observed,boundary,observation_sequence;
   bool peak_latch,day_latch,day_missed,cash_quarantine,reliable_now,overdue_now;
   SnrRiskSlot book[7];

   bool Money(const double x) const { return MathIsValidNumber(x) && x>=0; }
   string Pair(const int i) const
   {
      string pairs[7]={"EURUSD","GBPUSD","USDJPY","USDCHF","USDCAD","AUDUSD","NZDUSD"};
      return pairs[i];
   }
   int Index(const string symbol) const
   {
      for(int i=0;i<7;i++) if(Pair(i)==symbol) return i;
      return -1;
   }
   string Currency(const int i,const bool buy,const bool long_side) const
   { return StringSubstr(Pair(i),buy==long_side ? 0 : 3,3); }
   string Decimal(const double x) const { return DoubleToString(x,-16); }
   string Bit(const bool value) const { return value ? "1" : "0"; }
   bool Block(string &reason,const string value) const { reason=value; return false; }
#ifdef SNR_A1_PEAK_RESEARCH
   bool observeOnly;
#endif
   bool CapitalReady(void) const
   {
      return run_id!="" && reliable_now && !overdue_now && day_reference>0 &&
             !day_missed && !PeakBlocks() && !day_latch && !cash_quarantine;
   }
public:
   CSnrPortfolioRisk(void)
   {
#ifdef SNR_A1_PEAK_RESEARCH
      observeOnly=false;
#endif
      run_id=""; peak=0; day_reference=0; equity=0;
      observed=0; boundary=0; observation_sequence=0;
      peak_latch=false; day_latch=false; day_missed=false; cash_quarantine=false;
      reliable_now=false; overdue_now=false;
      for(int i=0;i<7;i++) ZeroMemory(book[i]);
   }
   // Only a freshly authorized run may use StartNew. Restart uses Restore.
   bool StartNew(const string run,const double starting_equity)
   {
      if(run_id!="" || !SnrId(run) || !Money(starting_equity) || starting_equity<=0) return false;
      run_id=run; peak=starting_equity; equity=starting_equity; return true;
   }
   int Slots(void) const
   {
      int n=0;
      for(int i=0;i<7;i++) if(StringLen(book[i].intent)>0) n++;
      return n;
   }
   double OpenRisk(void) const
   {
      double total=0;
      for(int i=0;i<7;i++) total+=book[i].open_initial;
      return total;
   }
   double ReservedRisk(void) const
   {
      double total=0;
      for(int i=0;i<7;i++) total+=book[i].residual;
      return total;
   }
   double BucketRisk(const string currency,const bool long_side) const
   {
      double total=0;
      for(int i=0;i<7;i++)
         if(StringLen(book[i].intent)>0 && currency==Currency(i,book[i].buy,long_side))
            total+=book[i].open_initial+book[i].residual;
      return total;
   }
#ifdef SNR_A1_PEAK_RESEARCH
   bool EnablePeakResearch()
   {
      if(run_id=="" || observed!=0 || peak_latch || !MQLInfoInteger(MQL_TESTER) ||
         MQLInfoInteger(MQL_OPTIMIZATION)) return false;
      observeOnly=true;
      return true;
   }
#endif
   bool PeakBlocks(void) const
   {
#ifdef SNR_A1_PEAK_RESEARCH
      if(observeOnly) return false;
#endif
      return peak_latch;
   }
   bool PeakLatched(void) const { return peak_latch; }
   bool DailyLatched(void) const { return day_latch; }
   bool NeedsLiquidation(void) const { return PeakBlocks() || day_latch || overdue_now; }
   double Peak(void) const { return peak; }
   double DayReference(void) const { return day_reference; }
   bool Ready(void) const
   {
      if(!CapitalReady()) return false;
      for(int i=0;i<7;i++) if(StringLen(book[i].intent)>0 &&
         (book[i].marked<0 || (book[i].open_initial>0 && book[i].marked!=observation_sequence))) return false;
      return true;
   }
   bool Drifted(void) const
   {
      if(!reliable_now || equity<=0) return false;
      if(OpenRisk()+ReservedRisk()>0.015*equity) return true;
      for(int i=0;i<7;i++)
         if(StringLen(book[i].intent)>0 && (BucketRisk(Currency(i,book[i].buy,true),true)>0.01*equity ||
                                  BucketRisk(Currency(i,book[i].buy,false),false)>0.01*equity)) return true;
      return false;
   }
   // 'reliable' includes identity, inventory, cash reconciliation and fresh
   // liquidation marks. Nonpositive verified equity still triggers emergency.
   bool Observe(const long tick_ms,const long latest_boundary_ms,const double current_equity,
                const bool reliable,const bool verified_flat,const bool overdue,const bool external_flow)
   {
      reliable_now=false;
      if(run_id=="" || tick_ms<observed || latest_boundary_ms<=0 ||
         latest_boundary_ms>tick_ms || latest_boundary_ms<boundary) return false;
      if(external_flow) cash_quarantine=true;
      observed=tick_ms;
      if(overdue) overdue_now=true;
      else if(reliable && verified_flat && Slots()==0) overdue_now=false;
      if(latest_boundary_ms>boundary)
      {
         boundary=latest_boundary_ms; day_reference=0; day_missed=false;
      }
      if(day_reference==0 && (overdue_now || (reliable && !verified_flat && Slots()>0) ||
                              tick_ms-boundary>60000)) day_missed=true;
      if(!reliable || !MathIsValidNumber(current_equity)) return false;
      equity=current_equity;
      peak=MathMax(peak,equity);
      if(equity<=0.90*peak)
      {
#ifdef SNR_A1_PEAK_RESEARCH
         if(!observeOnly)
#endif
            peak_latch=true;
      }
      if(day_reference>0 && equity<=0.985*day_reference) day_latch=true;
      if(equity<=0) { day_latch=true; return true; }
      if(day_reference==0 && !day_missed && verified_flat && Slots()==0 && !cash_quarantine)
      { day_reference=equity; day_latch=false; }
      observation_sequence++;
      reliable_now=true;
      return true;
   }
   bool Reserve(const string symbol,const bool buy,const string intent,const double planned_loss,
                string &reason)
   {
      reason="";
      if(!CapitalReady()) return Block(reason,"CAPITAL_STATE_BLOCKED");
      int i=Index(symbol);
      if(i<0 || !SnrId(intent) || !Money(planned_loss) || planned_loss<=0)
         return Block(reason,"INVALID_RESERVATION");
      if(planned_loss>0.005*equity) return Block(reason,"TRADE_RISK");
      if(StringLen(book[i].intent)>0) return Block(reason,"SYMBOL_OCCUPIED");
      for(int j=0;j<7;j++)
         if(book[j].intent==intent) return Block(reason,"DUPLICATE_INTENT");
      if(Slots()>=3) return Block(reason,"SLOT_LIMIT");
      if(OpenRisk()+ReservedRisk()+planned_loss>0.015*equity) return Block(reason,"PORTFOLIO_RISK");
      if(BucketRisk(Currency(i,buy,true),true)+planned_loss>0.01*equity ||
         BucketRisk(Currency(i,buy,false),false)+planned_loss>0.01*equity)
         return Block(reason,"CURRENCY_RISK");
      double remaining=planned_loss;
      for(int j=0;j<7;j++)
      {
         if(StringLen(book[j].intent)>0 && book[j].marked<0) return Block(reason,"RECONCILIATION_REQUIRED");
         if(book[j].open_initial>0 && book[j].marked!=observation_sequence)
            return Block(reason,"MISSING_DOWNSIDE_MARK");
         remaining+=book[j].residual+book[j].downside;
      }
      if(equity-remaining<0.985*day_reference) return Block(reason,"DAILY_HEADROOM");
      book[i].intent=intent; book[i].buy=buy; book[i].residual=planned_loss;
      return true;
   }
   // Reconciled owned broker evidence must include the unfilled residual.
   // Zero balances do not by themselves prove that an ambiguous intent ended.
   bool Reconcile(const string symbol,const string intent,const double open_initial,
                  const double residual_reserved,const double remaining_downside,const bool terminal_flat)
   {
      int i=Index(symbol);
      if(i<0 || intent=="" || book[i].intent!=intent) return false;
      // A failed valuation invalidates this previous mark immediately.
      book[i].marked=-1;
      if(!Money(open_initial) || !Money(residual_reserved) || !Money(remaining_downside) ||
         (open_initial==0 && remaining_downside!=0)) return false;
      if(terminal_flat)
      {
         if(open_initial!=0 || residual_reserved!=0 || remaining_downside!=0) return false;
         ZeroMemory(book[i]);
         return true;
      }
      if(open_initial+residual_reserved<=0) return false;
      book[i].open_initial=open_initial; book[i].residual=residual_reserved;
      book[i].downside=remaining_downside; book[i].marked=observation_sequence;
      return true;
   }

   // Store this complete record as a manifest-bound journal checkpoint. A
   // decoded restart always requires fresh reconciliation and account equity.
   string ExportState(void) const
   {
      if(run_id=="") return "";
      string s="RISK1|"+run_id+"|"+Decimal(peak)+"|"+Decimal(day_reference)+"|"+
               Decimal(equity)+"|"+IntegerToString(observed)+"|"+IntegerToString(boundary)+
               "|"+Bit(peak_latch)+"|"+Bit(day_latch)+"|"+Bit(day_missed)+"|"+Bit(cash_quarantine)+
               "|"+Bit(overdue_now);
      for(int i=0;i<7;i++)
         s+="|"+(StringLen(book[i].intent)==0 ? "." : book[i].intent)+"|"+Bit(book[i].buy)+"|"+
            Decimal(book[i].open_initial)+"|"+Decimal(book[i].residual)+"|"+Decimal(book[i].downside);
      string digest=SnrHash(s);
      return digest=="" ? "" : s+"|"+digest;
   }
   bool Restore(const string expected_run,const string state)
   {
      if(run_id!="" || !SnrId(expected_run)) return false;
      string a[];
      if(StringSplit(state,'|',a)!=48 || a[0]!="RISK1" || a[1]!=expected_run ||
         !SnrDigest(a[47]) || SnrHash(StringSubstr(state,0,StringLen(state)-65))!=a[47]) return false;
      double p=StringToDouble(a[2]),d=StringToDouble(a[3]),e=StringToDouble(a[4]);
      long t=StringToInteger(a[5]),b=StringToInteger(a[6]);
      if(!Money(p) || p<=0 || !Money(d) || !MathIsValidNumber(e) || p<e || d>p ||
         b<0 || t<b || (b==0 && d!=0)) return false;
      if(Decimal(p)!=a[2] || Decimal(d)!=a[3] || Decimal(e)!=a[4] ||
         IntegerToString(t)!=a[5] || IntegerToString(b)!=a[6]) return false;
      for(int k=7;k<12;k++) if(a[k]!="0" && a[k]!="1") return false;
      if((e<=0.9*p && a[7]!="1") || (d>0 && e<=0.985*d && a[8]!="1") ||
         (d>0 && a[9]=="1")) return false;
      SnrRiskSlot restored[7];
      int slots=0;
      for(int i=0;i<7;i++)
      {
         int k=12+5*i;
         ZeroMemory(restored[i]);
         string id=a[k];
         if((id!="." && !SnrId(id)) || (a[k+1]!="0" && a[k+1]!="1")) return false;
         double open=StringToDouble(a[k+2]),res=StringToDouble(a[k+3]),down=StringToDouble(a[k+4]);
         if(!Money(open) || !Money(res) || !Money(down) || (open==0 && down!=0)) return false;
         if(Decimal(open)!=a[k+2] || Decimal(res)!=a[k+3] || Decimal(down)!=a[k+4]) return false;
         if(id==".") { if(open!=0 || res!=0 || a[k+1]!="0") return false; continue; }
         if(open+res<=0 || ++slots>3) return false;
         for(int j=0;j<i;j++) if(restored[j].intent==id) return false;
         restored[i].intent=id; restored[i].buy=a[k+1]=="1"; restored[i].open_initial=open;
         restored[i].residual=res; restored[i].downside=down; restored[i].marked=-1;
      }
      run_id=expected_run; peak=p; day_reference=d; equity=e; observed=t; boundary=b;
      peak_latch=a[7]=="1"; day_latch=a[8]=="1"; day_missed=a[9]=="1";
      cash_quarantine=a[10]=="1"; overdue_now=a[11]=="1"; reliable_now=false;
      for(int i=0;i<7;i++) book[i]=restored[i];
      return true;
   }
};
#endif

