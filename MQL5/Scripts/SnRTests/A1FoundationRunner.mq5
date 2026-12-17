#property strict
#include <SnR/A1/Foundation.mqh>

int failures=0;
void Check(bool condition,string name)
{
   Print(condition ? "PASS " : "FAIL ",name);
   if(!condition) failures++;
}

int OnStart()
{
   A1Config c={false,false,false,A1_LEVEL_PIVOT_ZONE,A1_REGIME_OFF,A1_PATTERN_OFF,
               A1_ENTRY_MARKET,0.50,0.10,A1_TARGET_FIXED_R,A1_POSITION_FIXED,A1_JOURNAL_CONFIG};
   string reason;
   Check(A1InitStatus(c,true,false,reason)==INIT_SUCCEEDED && reason=="","configuration-only init");
   Check(A1InitStatus(c,false,false,reason)==INIT_FAILED,"outside tester");
   Check(A1InitStatus(c,true,true,reason)==INIT_FAILED,"optimizer");
   for(int mask=0;mask<8;mask++)
   {
      c.reversal=(mask&1)!=0; c.breakout_retest=(mask&2)!=0; c.trend_continuation=(mask&4)!=0;
      Check(A1ConfigError(c)=="","independent setup mask "+IntegerToString(mask));
   }
   c.levels=A1_LEVEL_NONE;
   Check(A1InitStatus(c,true,false,reason)==INIT_PARAMETERS_INCORRECT && reason=="LEVEL_SOURCE_REQUIRED","setup without levels");
   c.reversal=false; c.breakout_retest=false; c.trend_continuation=false;
   Check(A1ConfigError(c)=="","empty configuration");
   c.target=A1_TARGET_OPPOSING_LEVEL;
   Check(A1ConfigError(c)=="LEVEL_SOURCE_REQUIRED","target without levels");
   c.levels=A1_LEVEL_PREVIOUS_DAY; c.management=A1_POSITION_MANAGED; c.entry=A1_ENTRY_PENDING_STOP;
   c.pattern=A1_PATTERN_REQUIRED; c.regime=A1_REGIME_REQUIRED; c.journal=A1_JOURNAL_SUMMARY;
   Check(A1ConfigError(c)=="","alternate selectors");
   c.stop_buffer_atr=-1; Check(A1ConfigError(c)=="INVALID_STOP_BUFFER","negative buffer");
   c.stop_buffer_atr=0; c.spread_to_stop=-0.1; Check(A1ConfigError(c)=="INVALID_SPREAD_RATIO","negative ratio");
   c.spread_to_stop=1.1; Check(A1ConfigError(c)=="INVALID_SPREAD_RATIO","ratio above one");
   c.spread_to_stop=0; Check(A1ConfigError(c)=="","zero boundaries");
   c.entry=(A1EntryMode)42; Check(A1ConfigError(c)=="UNKNOWN_MODE","invalid enum");
   PrintFormat("fixture failures: %d",failures);
   return failures;
}
