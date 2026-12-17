#ifndef SNR_ADMISSION_MQH
#define SNR_ADMISSION_MQH
// One sealed row per canonical pair per poll. All times are mapped UTC ms.
// Clock precision/freshness are verified run inputs. A silent row is revisited
// only until the absolute deadline. Consuming a row exhausts that signal.
struct SnrObservation
{
   long close_ms,tick_ms,receipt_ms,now_ms;
   bool candidate,new_tick,missed_tick,replayed,exact_close_proven,continuity;
   bool close_session_ok,send_session_ok,version_ok,can_trade,owned_clear;
   long bid,ask,preflight_bid,preflight_ask;
};
struct SnrAdmission
{
   int rank;
   long close_ms;
   string reason;
};
class CSnrAdmission
{
private:
   long consumed[7];
public:
   CSnrAdmission(void) { ArrayInitialize(consumed,0); }
   long Watermark(const int rank) const { return rank>=0 && rank<7 ? consumed[rank] : -1; }
   bool Restore(const long &marks[])
   {
      if(ArraySize(marks)!=7) return false;
      for(int i=0;i<7;i++) if(marks[i]<consumed[i]) return false;
      for(int i=0;i<7;i++) consumed[i]=marks[i];
      return true;
   }
   bool Seal(const SnrObservation &rows[],const long freshness_ms,const long precision_ms,
             SnrAdmission &result[])
   {
      ArrayFree(result);
      if(ArraySize(rows)!=7 || freshness_ms<0 || precision_ms<0) return false;
      for(int i=0;i<7;i++)
         if(rows[i].candidate && (rows[i].close_ms<=0 || rows[i].now_ms<rows[i].close_ms)) return false;
      if(ArrayResize(result,7)!=7) return false;
      int count=0;
      for(int i=0;i<7;i++)
      {
         SnrObservation r=rows[i];
         if(!r.candidate || r.close_ms<=consumed[i]) continue;
         string reason="OBSERVATION_ACCEPTED";
         if(!r.close_session_ok || !r.send_session_ok) reason="SESSION_CLOSED";
         else if(r.now_ms-r.close_ms>60000) reason="DEADLINE";
         else if(r.replayed || r.missed_tick || !r.continuity) reason="MISSED_OR_REPLAYED";
         else if(!r.new_tick) continue;
         else if(r.tick_ms<r.close_ms || (r.tick_ms==r.close_ms && !r.exact_close_proven))
            reason="QUOTE_ORDER_UNKNOWN";
         else if(r.receipt_ms<r.close_ms || r.receipt_ms>r.now_ms ||
                 r.tick_ms-r.receipt_ms>precision_ms || r.now_ms-r.tick_ms>freshness_ms)
            reason="STALE_OR_UNVERIFIED_QUOTE";
         else if(r.bid<=0 || r.ask<r.bid || r.preflight_bid!=r.bid || r.preflight_ask!=r.ask)
            reason="QUOTE_CHANGED_OR_INVALID";
         else if(!r.version_ok) reason="VERSION_CHANGED";
         else if(!r.owned_clear || !r.can_trade) reason="OWNERSHIP_OR_PERMISSION";
         int j=count;
         while(j>0 && result[j-1].close_ms>r.close_ms) { result[j]=result[j-1]; j--; }
         result[j].rank=i; result[j].close_ms=r.close_ms; result[j].reason=reason; count++;
         consumed[i]=r.close_ms;
      }
      return ArrayResize(result,count)==count;
   }
};
#endif
