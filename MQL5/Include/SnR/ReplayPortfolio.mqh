#ifndef SNR_REPLAY_PORTFOLIO_MQH
#define SNR_REPLAY_PORTFOLIO_MQH
#include "Analytics.mqh"
#include "Admission.mqh"
#include "Portfolio.mqh"
#include "Sessions.mqh"

struct SnrPollCalendar
{
   SnrSessionDay day;
   SnrBrokerWindow windows[];
};

// Synthetic integration point. Each price/fee profile is supplied by the
// fixture adapter. Only the central portfolio can invoke its mock command port.
class CSnrReplayPortfolio
{
private:
   CSnrAnalytics series[7];
   SnrSignal signals[7];
   CSnrAdmission admission;
   CSnrSyntheticPortfolio capital;
   CSnrJournal batches;
   long sequence,magic;
   string account;
   bool healthy;

public:
   CSnrReplayPortfolio(void) { healthy=false; sequence=0; magic=0; }
   string Pair(const int rank) const
   {
      const string names[7]={"EURUSD","GBPUSD","USDJPY","USDCHF","USDCAD","AUDUSD","NZDUSD"};
      return rank>=0 && rank<7 ? names[rank] : "";
   }
   bool Init(const string run,const string manifest,const string account_id,const long owner_magic,
             const bool create,const double equity,const datetime origin,const double &predecessors[],string &reason)
   {
      if(ArraySize(predecessors)!=7 || StringLen(run)>56) return false;
      account=account_id; magic=owner_magic;
      for(int i=0;i<7;i++)
         if(!series[i].Init(Pair(i),origin,predecessors[i])) return false;
      const string bound=SnrHash(manifest+"\n"+account+"\n"+IntegerToString(magic)+"\nbatches/1");
      if(!batches.Open(run+"-polls",bound,create,reason) ||
         !capital.Open(run,manifest,account,magic,create,equity,reason)) return false;
      sequence=0;
      if(!create)
      {
         SnrJournalRecord rec; bool available;
         for(;;)
         {
            if(!batches.Next(rec,available,reason)) return false;
            if(!available) break;
            string fields[];
            if(rec.checkpoint || rec.sequence!=sequence+1 || StringSplit(rec.payload,'\n',fields)!=8 ||
               fields[0]!="B1") return false;
            long marks[7];
            for(int i=0;i<7;i++)
            {
               string row[];
               if(StringSplit(fields[1+i],'|',row)!=13 || row[0]!=Pair(i)) return false;
               marks[i]=StringToInteger(row[1]);
            }
            if(!admission.Restore(marks)) return false;
            sequence=rec.sequence;
         }
      }
      healthy=true; return true;
   }
   bool CloseBar(const int rank,const MqlRates &bar,const datetime as_of,const long day,
                 const bool has_h1,const MqlRates &hour,const bool has_h4,const MqlRates &four,SnrSignal &signal)
   {
      if(!healthy || rank<0 || rank>=7) return false;
      if(!series[rank].Advance(bar,as_of,day,has_h1,hour,has_h4,four,signal)) return false;
      signals[rank]=signal;
      return true;
   }
   bool Observe(const long now,const long boundary,const double equity,const bool reliable,
                const bool flat,const bool overdue,const bool flow,string &reason)
   { return capital.Observe(now,boundary,equity,reliable,flat,overdue,flow,reason); }
   int Commands() const { return capital.Commands(); }
   int Slots() const { return capital.Slots(); }
   bool Poll(const SnrObservation &inputs[],const SnrSizingInput &terms[],const SnrOwnerProof &proof[],
             const SnrPollCalendar &calendar[],const SnrOffsetInterval &london[],const SnrOffsetInterval &ny[],
             const long freshness,const long precision,SnrAdmission &out[],string &reason)
   {
      if(!healthy || ArraySize(calendar)!=7 || ArraySize(inputs)!=7 || ArraySize(terms)!=7 || ArraySize(proof)!=7)
         return false;
      SnrObservation rows[7];
      SnrSessionResult sessions[7];
      for(int i=0;i<7;i++)
      {
         rows[i]=inputs[i];
         rows[i].candidate=(signals[i].reason=="A0_CANDIDATE" &&
                           rows[i].close_ms==(long)signals[i].scheduled_close*1000);
         rows[i].version_ok=rows[i].candidate &&
             series[i].VersionAtSubmission(signals[i].zone.id,signals[i].zone.version)=="ACTIVE";
         if(!rows[i].candidate) continue;
         SnrSessionResult at_close;
         rows[i].close_session_ok=SnrSessionAt(Pair(i),signals[i].scheduled_close,calendar[i].day,
            london,ny,calendar[i].windows,at_close) && at_close.eligible;
         rows[i].send_session_ok=SnrSessionAt(Pair(i),(datetime)(rows[i].now_ms/1000),calendar[i].day,
            london,ny,calendar[i].windows,sessions[i]) && sessions[i].eligible;
      }
      if(!admission.Seal(rows,freshness,precision,out)) return false;
      if(ArraySize(out)==0) return true;
      string event="B1";
      for(int i=0;i<7;i++)
      {
         string result="SILENT_OR_CONSUMED";
         for(int j=0;j<ArraySize(out);j++) if(out[j].rank==i) result=out[j].reason;
         event+="\n"+Pair(i)+"|"+IntegerToString(admission.Watermark(i))+"|"+
                IntegerToString(rows[i].close_ms)+"|"+IntegerToString(rows[i].tick_ms)+"|"+
                IntegerToString(rows[i].receipt_ms)+"|"+IntegerToString(rows[i].now_ms)+"|"+
                IntegerToString(rows[i].bid)+"|"+IntegerToString(rows[i].ask)+"|"+
                IntegerToString(rows[i].preflight_bid)+"|"+IntegerToString(rows[i].preflight_ask)+"|"+
                IntegerToString(rows[i].new_tick)+"|"+IntegerToString(rows[i].candidate)+"|"+result;
      }
      if(!batches.Append(sequence+1,false,event,reason)) { healthy=false; return false; }
      sequence++;
      for(int j=0;j<ArraySize(out);j++)
      {
         int k=out[j].rank;
         if(out[j].reason!="OBSERVATION_ACCEPTED") continue;
         SnrSizingInput p=terms[k]; SnrOwnerProof owner=proof[k];
         if(owner.symbol!=Pair(k) || p.bid_points!=rows[k].preflight_bid || p.ask_points!=rows[k].preflight_ask ||
            !SnrPositive(p.point)) { out[j].reason="PROFILE_OR_QUOTE_MISMATCH"; continue; }
         owner.intent=Pair(k)+"-"+IntegerToString(out[j].close_ms);
         p.buy=signals[k].zone.support;
         p.zone_low_points=signals[k].zone.lower/p.point;
         p.zone_high_points=signals[k].zone.upper/p.point;
         p.atr_points=signals[k].confirmation_atr/p.point;
         capital.Submit(owner,signals[k].zone.id,IntegerToString(calendar[k].day.ny_date),
                        rows[k].bid,rows[k].ask,p,out[j].reason);
      }
      return true;
   }
   void Close(void) { healthy=false; batches.Close(); capital.Close(); }
};
#endif
