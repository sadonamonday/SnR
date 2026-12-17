#ifndef SNR_JOURNAL_MQH
#define SNR_JOURNAL_MQH
#include "Config.mqh"

#ifdef SNR_JOURNAL_FIXTURES
enum SnrJournalFault { SNR_NO_FAULT, SNR_SHORT_DIGEST, SNR_LOST_FLUSH_ACK };
#endif

// Exclusive sandbox-local binary stream. Each frame stores byte count, UTF-8
// body, and SHA-256(body). Identity, sequence and kind are inside the digest.
class CSnrJournal
{
private:
   int file;
   string identity;
   long last;
   long cursor;
   ulong checkpoint_offset;
   long checkpoint_sequence;
#ifdef SNR_JOURNAL_FIXTURES
   SnrJournalFault next_fault;
#endif

   bool Stop(const string reason,string &error)
   {
      error=reason;
      Close();
      return false;
   }

   bool ReadFrame(const long expected,string &kind,string &payload)
   {
      ulong size=FileSize(file), pos=FileTell(file);
      if(size<pos || size-pos<4) return false;
      int n=FileReadInteger(file,INT_VALUE);
      if(n<1 || n>1048576 || size-pos-4<(ulong)n+32) return false;
      uchar data[],stored[],digest[],key[];
      if(ArrayResize(data,n)!=n || ArrayResize(stored,32)!=32) return false;
      if(FileReadArray(file,data,0,n)!=(uint)n || FileReadArray(file,stored,0,32)!=32)
         return false;
      if(CryptEncode(CRYPT_HASH_SHA256,data,key,digest)!=32 || ArrayCompare(digest,stored)!=0)
         return false;
      string body=CharArrayToString(data,0,n,CP_UTF8);
      // Reject lossy decoding, including a valid-looking prefix followed by NUL.
      uchar canonical[];
      if(!SnrUtf8(body,canonical) || ArrayCompare(data,canonical)!=0) return false;
      string prefix="SNR1\n"+identity+"\n"+IntegerToString(expected)+"\n";
      if(StringFind(body,prefix)!=0) return false;
      int p=StringLen(prefix);
      kind=StringSubstr(body,p,1);
      if(StringSubstr(body,p+1,1)!="\n") return false;
      payload=StringSubstr(body,p+2);
      if(expected==0) return kind=="H" && payload=="";
      return (kind=="E" || kind=="C") && StringLen(payload)>0;
   }

   bool WriteFrame(const long seq,const string kind,const string payload,string &error)
   {
      string body="SNR1\n"+identity+"\n"+IntegerToString(seq)+"\n"+kind+"\n"+payload;
      uchar data[],digest[],key[];
      if(!SnrUtf8(body,data) || ArraySize(data)>1048576 ||
         CryptEncode(CRYPT_HASH_SHA256,data,key,digest)!=32)
      {
         error="Invalid or oversized journal frame";
         return false;
      }
      int n=ArraySize(data);
      if(!FileSeek(file,0,SEEK_END)) return Stop("Journal seek failed",error);
      ulong start=FileTell(file);
      ResetLastError();
      int digest_count=32;
#ifdef SNR_JOURNAL_FIXTURES
      SnrJournalFault fault=next_fault;
      next_fault=SNR_NO_FAULT;
      if(fault==SNR_SHORT_DIGEST) digest_count=31;
#endif
      if(FileWriteInteger(file,n,INT_VALUE)!=4 || FileWriteArray(file,data)!=(uint)n ||
         FileWriteArray(file,digest,0,digest_count)!=32) return Stop("Incomplete journal write",error);
      FileFlush(file);
#ifdef SNR_JOURNAL_FIXTURES
      if(fault==SNR_LOST_FLUSH_ACK) return Stop("Unconfirmed journal flush",error);
#endif
      if(GetLastError()!=0 || FileTell(file)!=start+4+(ulong)n+32)
         return Stop("Unconfirmed journal flush",error);
      string actual_kind,actual_payload;
      if(!FileSeek(file,(long)start,SEEK_SET) || !ReadFrame(seq,actual_kind,actual_payload) ||
         actual_kind!=kind || actual_payload!=payload)
         return Stop("Journal readback failed",error);
      if(kind=="C") { checkpoint_offset=start; checkpoint_sequence=seq; }
      last=seq;
      cursor=seq+1;
      return true;
   }

public:
   CSnrJournal(void)
   {
      file=INVALID_HANDLE; last=-1; cursor=0; checkpoint_sequence=0; checkpoint_offset=0;
#ifdef SNR_JOURNAL_FIXTURES
      next_fault=SNR_NO_FAULT;
#endif
   }
#ifdef SNR_JOURNAL_FIXTURES
   void FailNextFrame(const SnrJournalFault fault) { next_fault=fault; }
#endif
   ~CSnrJournal(void) { Close(); }
   void Close(void)
   {
      if(file!=INVALID_HANDLE) FileClose(file);
      file=INVALID_HANDLE;
   }

   // create_new must be chosen explicitly. A failed recovery never initializes
   // an empty run. Keep the run path stable across manifest changes.
   bool Open(const string run_id,const string manifest_hash,const bool create_new,string &error,
             const long confirmed_high_water=-1,const bool a1_tester=false)
   {
      error="";
      if(file!=INVALID_HANDLE || !SnrId(run_id) || !SnrDigest(manifest_hash) ||
         confirmed_high_water < -1 || (create_new && confirmed_high_water>=0))
      { error="Invalid open parameters or journal already open"; return false; }
      string path="SnR-foundation-"+run_id+".bin";
      // A1 tester agents may discard local files at process shutdown.
      // All existing callers retain the original local path and access flags.
      int location=0;
      if(a1_tester)
      {
         if(!MQLInfoInteger(MQL_TESTER)) { error="Tester storage only"; return false; }
         path="SnR_A1\\state\\"+path;
         location=FILE_COMMON;
      }
      bool exists=FileIsExist(path,location);
      if(exists==create_new) { error="Unexpected journal existence"; return false; }
      file=FileOpen(path,FILE_BIN|FILE_READ|FILE_WRITE|location);
      if(file==INVALID_HANDLE) { error="Exclusive journal open failed"; return false; }
      identity=manifest_hash;
      last=-1;
      cursor=0;
      checkpoint_sequence=0;
      checkpoint_offset=0;
      if(create_new)
      {
         if(FileSize(file)!=0) return Stop("Existing journal cannot be initialized",error);
         if(!WriteFrame(0,"H","",error)) { Close(); return false; }
         return true;
      }
      ulong end=FileSize(file);
      while(FileTell(file)<end)
      {
         ulong pos=FileTell(file);
         string kind,payload;
         if(!ReadFrame(last+1,kind,payload)) return Stop("Invalid identity, sequence or frame",error);
         last++;
         if(kind=="C") { checkpoint_offset=pos; checkpoint_sequence=last; }
      }
      if(last<0) return Stop("Missing journal header",error);
      if(last<confirmed_high_water) return Stop("Journal predates confirmed high-water mark",error);
      return BeginReplay(error);
   }

   // A checkpoint is an append-only full snapshot. Earlier generations remain
   // in the stream. A torn or corrupt stream blocks all further writes.
   bool BeginReplay(string &error)
   {
      error="";
      if(file==INVALID_HANDLE) { error="Journal closed"; return false; }
      if(!FileSeek(file,(long)checkpoint_offset,SEEK_SET)) return Stop("Replay seek failed",error);
      cursor=checkpoint_sequence;
      if(cursor==0)
      {
         string kind,payload;
         if(!ReadFrame(0,kind,payload)) return Stop("Invalid journal header",error);
         cursor=1;
      }
      return true;
   }

   bool Next(SnrJournalRecord &record,bool &available,string &error)
   {
      available=false;
      error="";
      if(file==INVALID_HANDLE) { error="Journal closed"; return false; }
      if(cursor>last) return true;
      string kind,payload;
      if(!ReadFrame(cursor,kind,payload)) return Stop("Invalid replay frame",error);
      record.sequence=cursor++;
      record.checkpoint=(kind=="C");
      record.payload=payload;
      available=true;
      return true;
   }

   bool Append(const long expected_sequence,const bool checkpoint,const string payload,string &error)
   {
      error="";
      if(file==INVALID_HANDLE || cursor<=last || expected_sequence!=last+1 || payload=="")
      { error="Journal closed, replay pending, sequence mismatch or empty payload"; return false; }
      return WriteFrame(expected_sequence,checkpoint ? "C" : "E",payload,error);
   }
};
#endif
