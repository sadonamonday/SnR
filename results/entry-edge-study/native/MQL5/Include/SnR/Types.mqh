#ifndef SNR_TYPES_MQH
#define SNR_TYPES_MQH

// Upper bound shared by manifest coverage and the offset table reader.
const datetime SNR_MAX_DATETIME=D'3000.12.31 23:59:59';

struct SnrConfig
{
   string profile;          // Synthetic foundation profiles only.
   string run_id;
   string series_ids[];     // Ordered, case-sensitive, unique synthetic IDs.
};

struct SnrManifest
{
   int schema;
   string revision;
   string config_sha256;
   string source_sha256;
   string input_sha256;
   string calendar_sha256;
   datetime coverage_from;
   datetime coverage_until; // Exclusive UTC bound.
};

struct SnrOffsetInterval
{
   datetime from_utc;
   datetime until_utc;
   int offset_seconds;
};

struct SnrJournalRecord
{
   long sequence;
   bool checkpoint;         // Complete caller-owned state if true.
   string payload;
};

#endif
