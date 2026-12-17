#ifndef SNR_PORTFOLIO_MQH
#define SNR_PORTFOLIO_MQH
#include "Risk.mqh"
#include "Execution.mqh"
#include "Journal.mqh"

// Identity and inventory classified by the synthetic broker adapter. Mixed
// netting ownership or incomplete deal history cannot prove an owned action.
struct SnrOwnerProof
{
   string account,symbol,intent;
   long magic;
   bool dedicated,mixed,complete;
};

class CSnrSyntheticPortfolio
{
private:
   CSnrJournal m_journal;
   CSnrPortfolioRisk m_risk;
   SnrExecutionLedger *m_books[7];
   string m_symbols[7],m_active[7],m_lineage[7],m_seen[],m_locks[],m_deal_ids[],m_deal_records[];
   bool m_verified[7],m_healthy,m_observed,m_quarantine;
   string m_run,m_account;
   long m_magic,m_seq;
   int m_commands;
   double m_equity;

   string I(const long x) const { return IntegerToString(x); }
   string D(const double x) const { return DoubleToString(x,-16); }
   string B(const bool x) const { return x ? "1" : "0"; }
   int Index(const string symbol) const
   {
      for(int i=0;i<7;i++) if(m_symbols[i]==symbol) return i;
      return -1;
   }
   bool Owner(const SnrOwnerProof &p) const
   {
      return p.account==m_account && p.magic==m_magic && p.dedicated && !p.mixed && p.complete &&
             Index(p.symbol)>=0 && SnrId(p.intent);
   }
   bool Lineage(const string symbol,const string key) const
   {
      // Older synthetic journals used simple IDs; zone books use a structured key.
      if(SnrId(key)) return true;
      string fields[];
      if(StringSplit(key,'/',fields)!=4 || fields[0]!=symbol ||
         fields[1]!=IntegerToString((int)PERIOD_H1) || StringLen(fields[2])!=12 ||
         (fields[3]!="H" && fields[3]!="L")) return false;
      for(int i=0;i<12;i++)
      {
         ushort c=StringGetCharacter(fields[2],i);
         if(c<'0' || c>'9') return false;
      }
      return true;
   }
   bool Contains(const string &items[],const string value) const
   {
      for(int n=0;n<ArraySize(items);n++) if(items[n]==value) return true;
      return false;
   }
   bool Add(string &items[],const string value)
   {
      if(Contains(items,value)) return true;
      int n=ArraySize(items);
      if(ArrayResize(items,n+1)!=n+1) return false;
      items[n]=value;
      return true;
   }
   bool Write(const string event,string &reason)
   {
      if(!m_healthy || !m_journal.Append(m_seq+1,false,event,reason))
      { m_healthy=false; return false; }
      m_seq++;
      return true;
   }
   bool Install(const string &a[],const bool replay)
   {
      if(ArraySize(a)!=18) return false;
      const int k=Index(a[1]);
      if(k<0 || !SnrId(a[2]) || !Lineage(a[1],a[3]) || !SnrId(a[4]) || Contains(m_seen,a[2]) ||
         StringLen(m_active[k])>0 || Locked(a[1],a[3],a[4])) return false;
      SnrExecTerms t;
      t.fingerprint=a[2]; t.buy=a[5]=="1"; t.requested_units=StringToInteger(a[6]);
      t.stop_points=StringToInteger(a[7]); t.tick_points=StringToInteger(a[8]);
      t.provisional_tp=StringToInteger(a[9]); t.volume_unit=StringToDouble(a[10]);
      t.planned_loss_per_lot=StringToDouble(a[11]); t.point_cash_per_lot=StringToDouble(a[12]);
      t.fill_cost_per_lot=StringToDouble(a[13]);
      const double reserved=StringToDouble(a[14]);
      if(!SnrPositive(reserved) || StringToInteger(a[15])<=0 ||
         StringToInteger(a[16])<StringToInteger(a[15]) || a[17]!="MARK_SEND") return false;
      string reason;
      if(replay && !m_risk.Reserve(a[1],t.buy,t.fingerprint,reserved,reason)) return false;
      m_books[k]=new SnrExecutionLedger;
      if(CheckPointer(m_books[k])==POINTER_INVALID || !m_books[k].Reserve(t) ||
         !m_books[k].MarkSendAttempt() || !Add(m_seen,a[2])) return false;
      m_active[k]=a[2]; m_lineage[k]=a[3]; m_verified[k]=true;
      return true;
   }
   bool Apply(const string event)
   {
      string a[];
      int n=StringSplit(event,'|',a);
      if(n<2) return false;
      if(a[0]=="Q" && n==2) { m_quarantine=true; return true; }
      if(a[0]=="N") return n==2 && m_risk.StartNew(m_run,StringToDouble(a[1]));
      if(a[0]=="O" && n==8)
      {
         m_equity=StringToDouble(a[3]);
         bool ok=m_risk.Observe(StringToInteger(a[1]),StringToInteger(a[2]),m_equity,
                               a[4]=="1",a[5]=="1",a[6]=="1",a[7]=="1");
         m_observed=ok && a[4]=="1";
         return true; // a stale/unreliable observation explicitly disables admission
      }
      if(a[0]=="I") return Install(a,true);
      if(n<4) return false;
      const int k=Index(a[1]);
      if(k<0 || a[2]!=m_active[k] || m_books[k]==NULL) return false;
      double downside=0;
      bool flat=false;
      if(a[0]=="F" && n==11)
      {
         SnrExecDeal d;
         d.id=(ulong)StringToInteger(a[3]); d.entry=a[4]=="1"; d.units=StringToInteger(a[5]);
         d.price_points=StringToDouble(a[6]); d.gross=StringToDouble(a[7]); d.fees=StringToDouble(a[8]);
         if(!m_books[k].Deal(d)) return false;
         const int next=ArraySize(m_deal_ids);
         if(ArrayResize(m_deal_ids,next+1)!=next+1 || ArrayResize(m_deal_records,next+1)!=next+1) return false;
         m_deal_ids[next]=a[3];
         m_deal_records[next]=StringSubstr(event,0,StringLen(event)-StringLen(a[10])-1);
         if(d.entry && !Add(m_locks,a[1]+"|"+m_lineage[k]+"|"+a[9])) return false;
         downside=StringToDouble(a[10]);
      }
      else if(a[0]=="T" && n==6)
      {
         if(!m_books[k].TerminalEvidence(StringToInteger(a[3]))) return false;
         flat=a[4]=="1"; downside=StringToDouble(a[5]);
      }
      else if(a[0]=="M" && n==5)
      {
         if(!m_books[k].UpdateResidualRate(StringToDouble(a[3]))) return false;
         downside=StringToDouble(a[4]);
      }
      else return false;
      if(m_books[k].HasConflict()) return false;
      if(flat && m_books[k].OccupiesSlot()) return false;
      const double open=m_books[k].OpenRisk(),reserved=m_books[k].ReservedRisk();
      // Zero cash risk before independent terminal-flat proof holds the slot
      // and blocks new admissions. A later T event can complete reconciliation.
      if(!flat && open==0 && reserved==0) { m_verified[k]=false; return downside==0; }
      if(!m_risk.Reconcile(a[1],a[2],open,reserved,downside,flat)) return false;
      m_verified[k]=true;
      if(flat)
      {
         delete m_books[k]; m_books[k]=NULL; m_active[k]=""; m_lineage[k]="";
      }
      return true;
   }
   bool Commit(const string event,string &reason)
   {
      if(!Write(event,reason)) return false;
      if(Apply(event)) return true;
      m_healthy=false; reason="INCONSISTENT_EVIDENCE"; return false;
   }
   bool ActiveEvidence(const SnrOwnerProof &p) const
   {
      const int k=Index(p.symbol);
      return Owner(p) && k>=0 && m_active[k]==p.intent;
   }

public:
   CSnrSyntheticPortfolio()
   {
      string symbols[7]={"EURUSD","GBPUSD","USDJPY","USDCHF","USDCAD","AUDUSD","NZDUSD"};
      for(int i=0;i<7;i++) { m_symbols[i]=symbols[i]; m_books[i]=NULL; m_verified[i]=false; }
      m_healthy=false; m_observed=false; m_quarantine=false; m_seq=0; m_commands=0; m_magic=0; m_equity=0;
   }
   ~CSnrSyntheticPortfolio()
   {
      for(int i=0;i<7;i++) if(CheckPointer(m_books[i])==POINTER_DYNAMIC) delete m_books[i];
   }
   bool Open(const string run,const string manifest,const string account,const long magic,
             const bool create_new,const double start_equity,string &reason)
   {
      if(StringLen(m_run)>0 || !SnrId(run) || !SnrId(account) || magic<=0 || !SnrDigest(manifest) ||
         (create_new && !SnrPositive(start_equity))) return false;
      const string bound=SnrHash("synthetic-portfolio/1\n"+manifest+"\n"+account+"\n"+I(magic));
      if(!m_journal.Open(run,bound,create_new,reason)) return false;
      m_run=run; m_account=account; m_magic=magic; m_healthy=true;
      if(create_new) return Commit("N|"+D(start_equity),reason);
      SnrJournalRecord row;
      bool available;
      while(m_journal.Next(row,available,reason))
      {
         if(!available)
         {
            m_observed=false;
            for(int k=0;k<7;k++) m_verified[k]=false;
            if(m_seq>0) return true;
            break;
         }
         if(row.checkpoint || row.sequence!=m_seq+1 || !Apply(row.payload)) break;
         m_seq=row.sequence;
      }
      m_healthy=false; reason="INVALID_PORTFOLIO_REPLAY"; return false;
   }
   void Close() { m_journal.Close(); m_healthy=false; }
   bool Observe(const long now,const long boundary,const double equity,const bool reliable,const bool flat,
                const bool overdue,const bool external_flow,string &reason)
   {
      if(!MathIsValidNumber(equity)) return false;
      return Commit("O|"+I(now)+"|"+I(boundary)+"|"+D(equity)+"|"+B(reliable)+"|"+B(flat)+"|"+
                    B(overdue)+"|"+B(external_flow),reason);
   }
   bool Locked(const string symbol,const string lineage,const string day) const
   { return Contains(m_locks,symbol+"|"+lineage+"|"+day); }
   bool Ready() const
   {
      if(!m_healthy || !m_observed || m_quarantine || !m_risk.Ready()) return false;
      for(int k=0;k<7;k++) if(StringLen(m_active[k])>0 && !m_verified[k]) return false;
      return true;
   }
   int Commands() const { return m_commands; } // count of synthetic entry invocations in this process
#ifdef SNR_JOURNAL_FIXTURES
   void LoseNextFlushAck() { m_journal.FailNextFrame(SNR_LOST_FLUSH_ACK); }
#endif
   int Slots() const { return m_risk.Slots(); }
   double OpenRisk() const { return m_risk.OpenRisk(); }
   double ReservedRisk() const { return m_risk.ReservedRisk(); }
   bool NeedsLiquidation() const { return m_risk.NeedsLiquidation(); }
   bool Submit(const SnrOwnerProof &p,const string lineage,const string day,const long accepted_bid,
               const long accepted_ask,const SnrSizingInput &current,string &reason)
   {
      reason="";
      if(!Owner(p)) { reason="OWNERSHIP"; return false; }
      if(!Ready()) { reason="PORTFOLIO_BLOCKED"; return false; }
      if(!Lineage(p.symbol,lineage) || !SnrId(day) || current.equity!=m_equity || current.minimum_commission!=0)
      { reason="UNSUPPORTED_OR_STALE_TERMS"; return false; }
      if(Contains(m_seen,p.intent)) { reason="DUPLICATE_INTENT"; return false; }
      if(Locked(p.symbol,lineage,day)) { reason="LINEAGE_LOCKED"; return false; }
      SnrSizedTrade plan;
      if(!SnrPreflightSize(accepted_bid,accepted_ask,current,plan)) { reason=plan.reason; return false; }
      if(!m_risk.Reserve(p.symbol,current.buy,p.intent,plan.planned_loss,reason)) return false;
      const string event="I|"+p.symbol+"|"+p.intent+"|"+lineage+"|"+day+"|"+B(current.buy)+"|"+
         I(plan.volume_units)+"|"+I(plan.stop_points)+"|"+I(current.tick_points)+"|"+I(plan.target_points)+"|"+
         D(current.volume_unit)+"|"+D(plan.planned_loss/plan.lots)+"|"+D(current.point*current.cash_per_price_unit_per_lot)+"|"+
         D(current.adverse_slippage_per_lot+current.commission_per_lot)+"|"+D(plan.planned_loss)+"|"+
         I(accepted_bid)+"|"+I(accepted_ask)+"|MARK_SEND";
      if(!Write(event,reason)) return false;
      string fields[];
      if(StringSplit(event,'|',fields)!=18 || !Install(fields,false))
      { m_healthy=false; reason="INTENT_RECONCILIATION_REQUIRED"; return false; }
      m_commands++; // synthetic broker port; recovery never dispatches a command
      reason="SYNTHETIC_SEND_ATTEMPTED";
      return true;
   }
   bool OnDeal(const SnrOwnerProof &p,const SnrExecDeal &d,const string fill_day,const double downside,string &reason)
   {
      if(!Owner(p) || !SnrId(fill_day) || d.id==0 || d.units<1 || !SnrNonnegative(downside) ||
         !SnrPositive(d.price_points) || !MathIsValidNumber(d.gross) || !MathIsValidNumber(d.fees))
      { reason="INVALID_DEAL_EVIDENCE"; return false; }
      const string id=I((long)d.id);
      const string record="F|"+p.symbol+"|"+p.intent+"|"+id+"|"+B(d.entry)+"|"+I(d.units)+"|"+
                    D(d.price_points)+"|"+D(d.gross)+"|"+D(d.fees)+"|"+fill_day;
      for(int i=0;i<ArraySize(m_deal_ids);i++)
      {
         if(m_deal_ids[i]!=id) continue;
         if(m_deal_records[i]==record) { reason="ALREADY_RECONCILED"; return true; }
         Commit("Q|CONFLICTING_DEAL",reason);
         reason="CONFLICTING_DEAL"; return false;
      }
      if(!ActiveEvidence(p)) { Commit("Q|UNMATCHED_OWNED_FILL",reason); reason="UNMATCHED_INTENT"; return false; }
      return Commit(record+"|"+D(downside),reason);
   }
   bool OnTerminal(const SnrOwnerProof &p,const long filled,const bool verified_flat,
                   const double downside,string &reason)
   {
      if(!ActiveEvidence(p) || !SnrNonnegative(downside)) { reason="INVALID_TERMINAL_EVIDENCE"; return false; }
      return Commit("T|"+p.symbol+"|"+p.intent+"|"+I(filled)+"|"+B(verified_flat)+"|"+D(downside),reason);
   }
   bool Mark(const SnrOwnerProof &p,const double residual_per_lot,const double downside,string &reason)
   {
      if(!ActiveEvidence(p) || !SnrNonnegative(residual_per_lot) || !SnrNonnegative(downside)) return false;
      return Commit("M|"+p.symbol+"|"+p.intent+"|"+D(residual_per_lot)+"|"+D(downside),reason);
   }
};
#endif
