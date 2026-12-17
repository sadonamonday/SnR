#ifndef SNR_CONFIG_CLOCK_FIXTURES_MQH
#define SNR_CONFIG_CLOCK_FIXTURES_MQH

// Byte vectors computed independently with .NET UTF-8 and SHA-256.
void SnrConfigFixtures(int &failures)
{
   SnrCheck("ASCII SHA-256",SnrHash("abc")==
            "BA7816BF8F01CFEA414140DE5DAE2223B00361A396177A9CB410FF61F20015AD",failures);
   SnrCheck("UTF-8 SHA-256",SnrHash(ShortToString(0x00e9))==
            "4A99557E4033C3539DE2EB65472017CAD5F9557F7A0625A09F1C3F6E2BA69C4C",failures);
   SnrConfig cfg;
   cfg.profile="synthetic";
   cfg.run_id="verify-01";
   ArrayResize(cfg.series_ids,2);
   cfg.series_ids[0]="A";
   cfg.series_ids[1]="B";
   string hash,error,identity;
   SnrManifest m;
   SnrCheck("canonical configuration",SnrConfigHash(cfg,m.config_sha256,error) &&
            m.config_sha256=="3DC5C01580F286875ACED4078D9836F985DF10B8506217562E84196462CD51F9",failures);
   m.schema=1;
   m.revision="P51-R1";
   m.coverage_from=10000;
   m.coverage_until=20000;
   string source=SnrHash("source"),data=SnrHash("input"),calendar=SnrHash("calendar");
   m.source_sha256=source;
   m.input_sha256=data;
   m.calendar_sha256=calendar;
   SnrCheck("canonical manifest",SnrValidateManifest(cfg,m,source,data,calendar,identity,error) &&
            identity=="462499EA602FE5B87F718B8F45BD6E13E1B9D93E8E4E8AA9FE39DB35FC24A994",failures);
   m.coverage_until=(datetime)((long)SNR_MAX_DATETIME+1);
   SnrCheck("manifest disallows out-of-domain coverage",
            !SnrValidateManifest(cfg,m,source,data,calendar,identity,error) && identity=="" && error!="",failures);
   m.coverage_until=m.coverage_from;
   SnrCheck("manifest rejects empty coverage",!SnrValidateManifest(cfg,m,source,data,calendar,identity,error),failures);
   m.coverage_until=20000;
   m.schema=2;
   SnrCheck("unknown schema",!SnrValidateManifest(cfg,m,source,data,calendar,identity,error),failures);
   m.schema=1;
   m.revision="other";
   SnrCheck("unrecognized revision",!SnrValidateManifest(cfg,m,source,data,calendar,identity,error),failures);
   m.revision="P51-R1";
   SnrCheck("incorrect source",!SnrValidateManifest(cfg,m,calendar,data,calendar,identity,error),failures);
   SnrCheck("incorrect calendar",!SnrValidateManifest(cfg,m,source,data,source,identity,error),failures);
   m.source_sha256="invalid";
   SnrCheck("matching malformed fingerprints fail",
            !SnrValidateManifest(cfg,m,"invalid",data,calendar,identity,error),failures);
   m.source_sha256=source;
   cfg.series_ids[0]="B";
   cfg.series_ids[1]="A";
   SnrCheck("ordered series identity",SnrConfigHash(cfg,hash,error) && hash!=m.config_sha256 &&
            !SnrValidateManifest(cfg,m,source,data,calendar,identity,error),failures);
   cfg.series_ids[1]="B";
   SnrCheck("duplicate series",!SnrConfigHash(cfg,hash,error) && hash=="" && error!="",failures);
   cfg.series_ids[1]="bad\nseries";
   SnrCheck("canonical delimiter in ID",!SnrConfigHash(cfg,hash,error),failures);
   cfg.series_ids[1]="A";
   cfg.profile="live";
   SnrCheck("synthetic profile restriction",!SnrConfigHash(cfg,hash,error),failures);
   cfg.profile="synthetic";
   ArrayResize(cfg.series_ids,0);
   SnrCheck("empty series",!SnrConfigHash(cfg,hash,error),failures);
}

void SnrClockFixtures(int &failures)
{
   // Fixed 2024 NY transition examples independently checked with TimeZoneInfo.
   SnrOffsetInterval ny[3];
   ny[0].from_utc=D'2024.01.01 00:00:00';
   ny[0].until_utc=D'2024.03.10 07:00:00';
   ny[0].offset_seconds=-18000;
   ny[1].from_utc=ny[0].until_utc;
   ny[1].until_utc=D'2024.11.03 06:00:00';
   ny[1].offset_seconds=-14400;
   ny[2].from_utc=ny[1].until_utc;
   ny[2].until_utc=D'2025.01.01 00:00:00';
   ny[2].offset_seconds=-18000;
   datetime stamp,recovered;
   SnrCheck("spring before change",SnrConvertTime(ny,D'2024.03.10 06:59:59',false,stamp)==SNR_TIME_OK &&
            stamp==D'2024.03.10 01:59:59',failures);
   SnrCheck("spring boundary round trip",SnrConvertTime(ny,ny[1].from_utc,false,stamp)==SNR_TIME_OK &&
            stamp==D'2024.03.10 03:00:00' && SnrConvertTime(ny,stamp,true,recovered)==SNR_TIME_OK &&
            recovered==ny[1].from_utc,failures);
   SnrCheck("spring missing civil hour",SnrConvertTime(ny,D'2024.03.10 02:30:00',true,stamp)==SNR_TIME_NO_COVERAGE &&
            stamp==0,failures);
   SnrCheck("fall first occurrence",SnrConvertTime(ny,D'2024.11.03 05:30:00',false,stamp)==SNR_TIME_OK &&
            stamp==D'2024.11.03 01:30:00',failures);
   SnrCheck("fall second occurrence",SnrConvertTime(ny,D'2024.11.03 06:30:00',false,stamp)==SNR_TIME_OK &&
            stamp==D'2024.11.03 01:30:00',failures);
   SnrCheck("fall ambiguous civil hour",SnrConvertTime(ny,D'2024.11.03 01:30:00',true,stamp)==SNR_TIME_AMBIGUOUS &&
            stamp==0,failures);
   SnrOffsetInterval london[3];
   london[0].from_utc=ny[0].from_utc;
   london[0].until_utc=D'2024.03.31 01:00:00';
   london[0].offset_seconds=0;
   london[1].from_utc=london[0].until_utc;
   london[1].until_utc=D'2024.10.27 01:00:00';
   london[1].offset_seconds=3600;
   london[2].from_utc=london[1].until_utc;
   london[2].until_utc=ny[2].until_utc;
   london[2].offset_seconds=0;
   SnrCheck("UK spring transition",SnrConvertTime(london,london[1].from_utc,false,stamp)==SNR_TIME_OK &&
            stamp==D'2024.03.31 02:00:00',failures);
   SnrCheck("UK autumn fold",SnrConvertTime(london,D'2024.10.27 01:00:00',true,stamp)==SNR_TIME_AMBIGUOUS,failures);
   datetime mismatch[]={D'2024.03.11 12:00:00',D'2024.10.28 12:00:00'};
   for(int i=0;i<ArraySize(mismatch);i++)
      SnrCheck("UK/US offset mismatch "+TimeToString(mismatch[i],TIME_DATE),
               SnrConvertTime(london,mismatch[i],false,stamp)==SNR_TIME_OK && stamp==mismatch[i] &&
               SnrConvertTime(ny,mismatch[i],false,stamp)==SNR_TIME_OK && stamp==mismatch[i]-14400,failures);
   ny[1].from_utc=ny[0].until_utc+1;
   SnrCheck("gap in UTC table",SnrConvertTime(ny,ny[0].until_utc,false,stamp)==SNR_TIME_NO_COVERAGE,failures);
   ny[1].from_utc=ny[0].until_utc-1;
   SnrCheck("overlap invalidates whole table",SnrConvertTime(ny,ny[0].from_utc,false,stamp)==SNR_TIME_INVALID,failures);
   ny[1].from_utc=ny[0].until_utc;
   ny[1].offset_seconds=86400;
   SnrCheck("invalid offset",!SnrValidIntervals(ny),failures);
   ny[1].offset_seconds=-14400;
   ny[0].from_utc=0;
   SnrCheck("conversion underflow",SnrConvertTime(ny,0,false,stamp)==SNR_TIME_INVALID && stamp==0,failures);
   SnrOffsetInterval empty[];
   SnrCheck("empty interval table",SnrConvertTime(empty,1,true,stamp)==SNR_TIME_INVALID,failures);
}

void SnrConfigClockFixtures(int &failures)
{
   SnrConfigFixtures(failures);
   SnrClockFixtures(failures);
}
#endif
