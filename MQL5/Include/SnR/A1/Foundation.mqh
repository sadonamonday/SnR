#ifndef SNR_A1_FOUNDATION_MQH
#define SNR_A1_FOUNDATION_MQH
#include <SnR/Sizing.mqh>

enum A1LevelSource { A1_LEVEL_NONE, A1_LEVEL_PIVOT_ZONE, A1_LEVEL_PREVIOUS_DAY, A1_LEVEL_SWING, A1_LEVEL_ROLLING_24 };
enum A1RegimeFilter { A1_REGIME_OFF, A1_REGIME_SETUP_SPECIFIC };
enum A1PatternFilter { A1_PATTERN_OFF, A1_PATTERN_ALIGNED, A1_PATTERN_GEOMETRIC_ONLY, A1_PATTERN_CANDLE_ONLY };
enum A1EntryMode { A1_MARKET_CONFIRMATION, A1_STOP_CONFIRMATION };
// Preserve the original Part 1 source names and preset ordinals.
#define A1_REGIME_REQUIRED A1_REGIME_SETUP_SPECIFIC
#define A1_PATTERN_REQUIRED A1_PATTERN_ALIGNED
#define A1_ENTRY_MARKET A1_MARKET_CONFIRMATION
#define A1_ENTRY_PENDING_STOP A1_STOP_CONFIRMATION
enum A1TargetMode { A1_TARGET_FIXED_R, A1_TARGET_STRUCTURAL, A1_TARGET_MEASURED_MOVE };
#define A1_TARGET_OPPOSING_LEVEL A1_TARGET_STRUCTURAL
enum A1PositionMode { M0_FIXED, M1_PARTIAL_FIXED, M2_PARTIAL_BE_TRAIL, M3_STRUCTURE_TRAIL };
#define A1_POSITION_FIXED M0_FIXED
#define A1_POSITION_MANAGED M1_PARTIAL_FIXED
enum A1JournalLevel { A1_JOURNAL_SUMMARY, A1_JOURNAL_RESEARCH, A1_JOURNAL_DEBUG };
#define A1_JOURNAL_CONFIG A1_JOURNAL_RESEARCH

struct A1Config
{
   bool reversal,breakout_retest,trend_continuation;
   A1LevelSource levels;
   A1RegimeFilter regime;
   A1PatternFilter pattern;
   A1EntryMode entry;
   double stop_buffer_atr,spread_to_stop;
   A1TargetMode target;
   A1PositionMode management;
   A1JournalLevel journal;
};

// Validate the configuration independently of terminal or account state.
string A1ConfigError(const A1Config &c)
{
   if(c.levels<A1_LEVEL_NONE || c.levels>A1_LEVEL_ROLLING_24 ||
      c.regime<A1_REGIME_OFF || c.regime>A1_REGIME_SETUP_SPECIFIC ||
      c.pattern<A1_PATTERN_OFF || c.pattern>A1_PATTERN_CANDLE_ONLY ||
      c.entry<A1_MARKET_CONFIRMATION || c.entry>A1_STOP_CONFIRMATION ||
      c.target<A1_TARGET_FIXED_R || c.target>A1_TARGET_MEASURED_MOVE ||
      c.management<A1_POSITION_FIXED || c.management>M3_STRUCTURE_TRAIL ||
      c.journal<A1_JOURNAL_SUMMARY || c.journal>A1_JOURNAL_DEBUG)
      return "UNKNOWN_MODE";
   if(!SnrNonnegative(c.stop_buffer_atr)) return "INVALID_STOP_BUFFER";
   if(!SnrNonnegative(c.spread_to_stop) || c.spread_to_stop>1) return "INVALID_SPREAD_RATIO";
   if(c.levels==A1_LEVEL_NONE &&
      (c.reversal || c.breakout_retest || c.trend_continuation || c.target!=A1_TARGET_FIXED_R))
      return "LEVEL_SOURCE_REQUIRED";
   if(c.target==A1_TARGET_MEASURED_MOVE && c.reversal && !c.breakout_retest && !c.trend_continuation)
      return "MEASURED_REQUIRES_BREAKOUT_OR_CONTINUATION";
   return "";
}

int A1InitStatus(const A1Config &c,const bool tester,const bool optimizing,string &reason)
{
   if(!tester || optimizing) { reason="ISOLATED_TESTER_REQUIRED"; return INIT_FAILED; }
   reason=A1ConfigError(c);
   return reason=="" ? INIT_SUCCEEDED : INIT_PARAMETERS_INCORRECT;
}
#endif


