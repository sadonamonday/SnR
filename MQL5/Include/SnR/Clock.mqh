#ifndef SNR_CLOCK_MQH
#define SNR_CLOCK_MQH
#include "Types.mqh"

enum SnrTimeStatus
{
   SNR_TIME_OK, SNR_TIME_NO_COVERAGE, SNR_TIME_AMBIGUOUS, SNR_TIME_INVALID
};

// Gaps are permitted and produce NO_COVERAGE. UTC overlaps are invalid.
bool SnrValidIntervals(const SnrOffsetInterval &rows[])
{
   if(ArraySize(rows)==0) return false;
   for(int i=0;i<ArraySize(rows);i++)
   {
      if(rows[i].from_utc<0 || rows[i].until_utc<=rows[i].from_utc ||
         rows[i].until_utc>SNR_MAX_DATETIME ||
         rows[i].offset_seconds<=-86400 || rows[i].offset_seconds>=86400) return false;
      if(i>0 && rows[i].from_utc<rows[i-1].until_utc) return false;
   }
   return true;
}

SnrTimeStatus SnrConvertTime(const SnrOffsetInterval &rows[],const datetime stamp,
                             const bool local_to_utc,datetime &converted)
{
   converted=0;
   if(!SnrValidIntervals(rows) || stamp<0 || stamp>SNR_MAX_DATETIME)
      return SNR_TIME_INVALID;
   bool found=false;
   datetime result=0;
   for(int i=0;i<ArraySize(rows);i++)
   {
      long utc=(long)stamp;
      if(local_to_utc) utc-=rows[i].offset_seconds;
      if(utc<(long)rows[i].from_utc || utc>=(long)rows[i].until_utc) continue;
      if(found) return SNR_TIME_AMBIGUOUS;
      long value=local_to_utc ? utc : utc+rows[i].offset_seconds;
      if(value<0 || value>(long)SNR_MAX_DATETIME) return SNR_TIME_INVALID;
      result=(datetime)value;
      found=true;
   }
   if(!found) return SNR_TIME_NO_COVERAGE;
   converted=result;
   return SNR_TIME_OK;
}
// Only adjacent, continuous UTC intervals can explain a local DST gap/fold.
// Bounds are for safety servicing, never market-data or entry timestamps.
bool SnrTransitionBounds(const SnrOffsetInterval &rows[],datetime stamp,datetime &lower,datetime &upper)
{
   lower=0; upper=0;
   datetime ignored;
   SnrTimeStatus status=SnrConvertTime(rows,stamp,true,ignored);
   if(status!=SNR_TIME_NO_COVERAGE && status!=SNR_TIME_AMBIGUOUS) return false;
   for(int i=1;i<ArraySize(rows);i++)
   {
      if(rows[i-1].until_utc!=rows[i].from_utc) continue;
      int a=rows[i-1].offset_seconds,b=rows[i].offset_seconds;
      if(MathAbs(a-b)!=3600) continue;
      long transition=(long)rows[i].from_utc;
      long lo=transition+(long)MathMin(a,b),hi=transition+(long)MathMax(a,b);
      if((long)stamp<lo || (long)stamp>=hi) continue;
      lower=(datetime)((long)stamp-(long)MathMax(a,b));
      upper=(datetime)((long)stamp-(long)MathMin(a,b));
      return true;
   }
   return false;
}
bool SnrSafetyClock(datetime lower,datetime upper,datetime previous,datetime &now)
{
   if(lower<=0 || upper<lower || previous>upper) return false;
   now=previous>lower ? previous : lower;
   return true;
}
#endif
