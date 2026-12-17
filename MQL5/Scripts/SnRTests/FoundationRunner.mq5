#property strict
#include <SnR/Config.mqh>
#include <SnR/Clock.mqh>

// Synthetic assertions only. Journal fixtures use terminal-local scratch files.
void SnrCheck(const string name,const bool passed,int &failures)
{
   if(!passed) failures++;
   PrintFormat("%s %s",passed ? "PASS" : "FAIL",name);
}

#include "ConfigClockFixtures.mqh"
#include "JournalFixtures.mqh"

int OnStart(void)
{
   int failures=0;
   SnrConfig cfg;
   cfg.profile="synthetic";
   cfg.run_id="fixture-01";
   ArrayResize(cfg.series_ids,1);
   cfg.series_ids[0]="SERIES-A";

   SnrManifest m;
   string error,identity;
   bool configured=SnrConfigHash(cfg,m.config_sha256,error);
   m.schema=1;
   m.revision="P51-R1";
   m.source_sha256=SnrHash("synthetic-source");
   m.input_sha256=SnrHash("synthetic-input");
   m.calendar_sha256=SnrHash("synthetic-calendar");
   m.coverage_from=10000;
   m.coverage_until=20000;
   SnrCheck("synthetic manifest",configured && SnrValidateManifest(cfg,m,m.source_sha256,
            m.input_sha256,m.calendar_sha256,identity,error),failures);
   SnrCheck("changed input rejected",!SnrValidateManifest(cfg,m,m.source_sha256,
            SnrHash("changed"),m.calendar_sha256,identity,error),failures);

   SnrOffsetInterval table[1];
   table[0].from_utc=m.coverage_from;
   table[0].until_utc=m.coverage_until;
   table[0].offset_seconds=3600;
   datetime result;
   SnrCheck("start inclusive",SnrConvertTime(table,10000,false,result)==SNR_TIME_OK &&
            result==13600,failures);
   SnrCheck("end exclusive",SnrConvertTime(table,20000,false,result)==SNR_TIME_NO_COVERAGE,failures);
   SnrConfigClockFixtures(failures);
   SnrJournalFixtures(failures);
   PrintFormat("Foundation fixture failures: %d",failures);
   return failures;
}
