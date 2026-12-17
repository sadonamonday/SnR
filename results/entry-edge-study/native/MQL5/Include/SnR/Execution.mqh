#ifndef SNR_EXECUTION_MQH
#define SNR_EXECUTION_MQH
#include "Sizing.mqh"

string SnrExitReason(const ENUM_DEAL_REASON broker_reason,const ulong deal_order,
                     const ulong requested_exit_order,const string requested_reason,const bool at_test_end)
{
   if(broker_reason==DEAL_REASON_SL) return "SL";
   if(broker_reason==DEAL_REASON_TP) return "TP";
   if(deal_order==requested_exit_order && requested_exit_order>0 && requested_reason!="") return requested_reason;
   return at_test_end ? "TEST_END_FORCED" : EnumToString(broker_reason);
}

// One instance belongs to one durable, owned entry intent. Rebuild by
// replaying the bound journal before inspecting any broker observations.
struct SnrExecTerms
{
   string fingerprint;
   bool buy;
   long requested_units,stop_points,tick_points,provisional_tp;
   double volume_unit,planned_loss_per_lot,point_cash_per_lot,fill_cost_per_lot;
};

struct SnrExecDeal
{
   ulong id;
   bool entry;
   long units;
   double price_points,gross,fees;  // signed broker cash flows, fees usually negative
};

class SnrExecutionLedger
{
private:
   SnrExecTerms m_terms;
   SnrExecDeal m_deals[];
   bool m_bound,m_sent,m_conflict,m_terminal;
   long m_filled,m_open,m_expected;
   double m_average,m_residual_rate,m_cash;

public:
   SnrExecutionLedger()
   {
      m_bound=false; m_sent=false; m_conflict=false; m_terminal=false;
      m_filled=0; m_open=0; m_expected=-1; m_average=0; m_residual_rate=0; m_cash=0;
      ZeroMemory(m_terms);
   }
   bool Reserve(const SnrExecTerms &t)
   {
      if(m_bound || t.fingerprint=="" || t.requested_units<=0 || t.requested_units>SNR_MAX_POINTS ||
         t.stop_points<=0 || t.tick_points<=0 || t.stop_points%t.tick_points!=0 ||
         t.provisional_tp<=0 || t.provisional_tp%t.tick_points!=0 ||
         (t.buy ? t.provisional_tp<=t.stop_points : t.provisional_tp>=t.stop_points) ||
         !SnrPositive(t.volume_unit) || !SnrPositive(t.planned_loss_per_lot) ||
         !SnrPositive(t.point_cash_per_lot) || !SnrNonnegative(t.fill_cost_per_lot) ||
         !SnrPositive(t.requested_units*t.volume_unit*t.planned_loss_per_lot)) return false;
      m_terms=t; m_bound=true; m_sent=false; m_conflict=false; m_terminal=false;
      m_open=0; m_filled=0; m_expected=-1; m_average=0; m_cash=0;
      m_residual_rate=t.planned_loss_per_lot;
      ArrayFree(m_deals);
      return true;
   }
   // A write-ahead send marker consumes the only send permit. Replay the same
   // marker after restart even when the broker response was never observed.
   bool MarkSendAttempt()
   {
      if(!m_bound || m_sent || m_conflict || m_terminal) return false;
      m_sent=true;
      return true;
   }
   bool UpdateResidualRate(const double downside_per_lot)
   {
      if(!m_bound || !SnrNonnegative(downside_per_lot)) return false;
      m_residual_rate=MathMax(m_terms.planned_loss_per_lot,downside_per_lot);
      return true;
   }
   bool TerminalEvidence(const long cumulative_filled)
   {
      if(!m_sent || cumulative_filled<0 || cumulative_filled>m_terms.requested_units ||
         cumulative_filled<m_filled || (m_expected>=0 && cumulative_filled!=m_expected))
      { m_conflict=true; return false; }
      m_expected=cumulative_filled;
      m_terminal=(m_filled==m_expected);
      return true;
   }
   bool Deal(const SnrExecDeal &d)
   {
      if(!m_sent || d.id==0 || d.units<1 || d.units>SNR_MAX_POINTS ||
         !SnrPositive(d.price_points) || d.price_points>SNR_MAX_POINTS ||
         !MathIsValidNumber(d.gross) || !MathIsValidNumber(d.fees))
      { m_conflict=true; return false; }
      for(int i=0;i<ArraySize(m_deals);i++)
      {
         if(m_deals[i].id!=d.id) continue;
         if(m_deals[i].entry!=d.entry || m_deals[i].units!=d.units ||
            m_deals[i].price_points!=d.price_points || m_deals[i].gross!=d.gross ||
            m_deals[i].fees!=d.fees) { m_conflict=true; return false; }
         return true;
      }
      if(!d.entry && d.units>m_open)
      { m_conflict=true; return false; } // quarantine until a complete ordered history rebuild
      const int n=ArraySize(m_deals);
      if(ArrayResize(m_deals,n+1)!=n+1) { m_conflict=true; return false; }
      m_deals[n]=d;
      if(d.entry)
      {
         m_average+=(d.price_points-m_average)*((double)d.units/(m_open+d.units));
         m_open+=d.units; m_filled+=d.units;
         if(m_filled>m_terms.requested_units || (m_expected>=0 && m_filled>m_expected))
            m_conflict=true; // keep the actual fill and its risk visible
      }
      else m_open-=d.units;
      m_cash+=d.gross+d.fees;
      if(m_expected>=0 && m_expected==m_filled) m_terminal=true;
      return true;
   }
   bool HasConflict() const { return m_conflict; }
   bool Locked() const { return m_filled>0; }
   long FilledUnits() const { return m_filled; }
   long OpenUnits() const { return m_open; }
   long ResidualUnits() const { return m_terminal ? 0 : (long)MathMax(0,m_terms.requested_units-m_filled); }
   bool OccupiesSlot() const { return m_bound && (m_conflict || !m_terminal || m_open>0); }
   double VWAP() const { return m_average; }
   double ReservedRisk() const { return ResidualUnits()*m_terms.volume_unit*m_residual_rate; }
   double OpenRisk() const
   {
      const double distance=(m_terms.buy ? m_average-m_terms.stop_points : m_terms.stop_points-m_average);
      return m_open*m_terms.volume_unit*(MathMax(0,distance)*m_terms.point_cash_per_lot+m_terms.fill_cost_per_lot);
   }
   double ExecutedBasis() const { return m_filled*m_terms.volume_unit*m_terms.planned_loss_per_lot; }
   // Caller first requests cancellation of any residual, which still consumes
   // capacity until terminal evidence. Both closed and remaining quantities
   // must fit the evidenced broker grid for a partial reduction.
   long ReductionUnits(const double available_cap,const long minimum,const long step) const
   {
      if(m_open<=0) return 0;
      if(!SnrNonnegative(available_cap) || minimum<=0 || step<=0) return m_open;
      const double allowed=available_cap-ReservedRisk(),risk=OpenRisk();
      if(risk<=allowed) return 0;
      if(allowed<=0 || !SnrPositive(risk) || m_open<minimum || m_open-minimum<minimum ||
         (m_open-2*minimum)%step!=0) return m_open;
      long lo=0,hi=(m_open-2*minimum)/step,keep=0;
      while(lo<=hi)
      {
         const long middle=lo+(hi-lo)/2;
         const long units=minimum+middle*step;
         if(risk*((double)units/m_open)<=allowed) { keep=units; lo=middle+1; }
         else hi=middle-1;
      }
      return m_open-keep;
   }
   double NetCash() const { return m_cash; }
   bool NetR(double &result) const
   {
      result=0;
      if(!m_terminal || OccupiesSlot() || ExecutedBasis()<=0) return false;
      result=m_cash/ExecutedBasis();
      return MathIsValidNumber(result);
   }
   long Target() const
   {
      long value;
      if(m_open<=0 || !SnrTargetPoints(m_terms.buy,m_average,m_terms.stop_points,m_terms.tick_points,value)) return 0;
      return value;
   }
};

enum SnrProtectionAction { SNR_PROTECT_HOLD, SNR_PROTECT_AMEND, SNR_PROTECT_LIQUIDATE, SNR_PROTECT_RECONCILE };

// Commands are dispositions for an owned intent. The coordinator persists a
// disposition before dispatch, reconciles unknown acknowledgements and owns
// emergency cancel/close retries. No broker API is called here.
class SnrProtection
{
private:
   long m_deadline,m_last_attempt,m_sent_target,m_confirmed_tp,m_last_receipt;
   int m_attempts;
   bool m_pending,m_fault;
public:
   SnrProtection()
   {
      m_deadline=0; m_last_attempt=-1; m_sent_target=0; m_confirmed_tp=0; m_last_receipt=-1;
      m_attempts=0; m_pending=false; m_fault=false;
   }
   bool Fault() const { return m_fault; }
   int Attempts() const { return m_attempts; }
   long Deadline() const { return m_deadline; }
   // Correlate rejection to the exact attempt. Late/duplicate refusals cannot
   // clear a different outstanding request. A timeout is not a refusal.
   void Refused(const int attempt,const bool permanent)
   {
      if(!m_pending || attempt!=m_attempts) return;
      m_pending=false;
      if(permanent || m_attempts>=2) m_fault=true;
   }
   SnrProtectionAction Observe(const long receipt_ms,const bool owned,const bool tradable,
                              const bool emergency,const SnrExecTerms &t,const double fill_points,const long expected_tp,
                              const long verified_stop,const long verified_tp)
   {
      if(!owned) { m_fault=true; return SNR_PROTECT_RECONCILE; }
      if(emergency) return SNR_PROTECT_LIQUIDATE;
      if(m_fault || receipt_ms<0 || receipt_ms<m_last_receipt ||
         receipt_ms>LONG_MAX-5000 || !SnrPositive(fill_points) || expected_tp<=0 ||
         (t.buy ? verified_tp<=fill_points || verified_stop>=fill_points :
                  verified_tp>=fill_points || verified_stop<=fill_points) || verified_stop!=t.stop_points ||
         verified_tp<=0 || (verified_tp!=expected_tp && verified_tp!=t.provisional_tp &&
         verified_tp!=m_confirmed_tp && verified_tp!=m_sent_target))
      { m_fault=true; return SNR_PROTECT_LIQUIDATE; }
      m_last_receipt=receipt_ms;
      if(verified_tp==expected_tp)
      {
         m_confirmed_tp=verified_tp;
         if(m_pending && verified_tp==m_sent_target) m_pending=false;
         return SNR_PROTECT_HOLD;
      }
      if(m_deadline==0) m_deadline=receipt_ms+5000;
      if(receipt_ms>=m_deadline) { m_fault=true; return SNR_PROTECT_LIQUIDATE; }
      if(m_pending && verified_tp==m_sent_target)
      { m_pending=false; m_confirmed_tp=verified_tp; }
      if(!tradable || m_pending || m_attempts>=2 || receipt_ms<=m_last_attempt) return SNR_PROTECT_HOLD;
      m_attempts++; m_pending=true; m_sent_target=expected_tp; m_last_attempt=receipt_ms;
      return SNR_PROTECT_AMEND;
   }
};
#endif
