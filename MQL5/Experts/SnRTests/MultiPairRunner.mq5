#property strict
#include "../../Scripts/SnRTests/MultiPairFixture.mqh"

// Isolated terminal acceptance harness. The adapter accepts synthetic commands.
input bool CloseIsolatedTerminal=false;
int OnInit()
{
   return EventSetTimer(1) ? INIT_SUCCEEDED : INIT_FAILED;
}
void OnTimer()
{
   EventKillTimer();
   const int failures=SnrRunMultiPairFixture();
   PrintFormat("EA fixture completed with %d failures",failures);
   if(CloseIsolatedTerminal) TerminalClose(failures);
   else ExpertRemove();
}
void OnDeinit(const int reason) { EventKillTimer(); }
