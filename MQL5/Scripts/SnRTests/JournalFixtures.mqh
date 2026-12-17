#ifndef SNR_JOURNAL_FIXTURES_MQH
#define SNR_JOURNAL_FIXTURES_MQH
#define SNR_JOURNAL_FIXTURES
#include <SnR/Journal.mqh>
#undef SNR_JOURNAL_FIXTURES

// These helpers act only on the file created by this invocation. The run ID
// selects a scratch path and never enters the deterministic frame vector.
bool SnrReadFixtureBytes(const string path,uchar &bytes[])
{
   int handle=FileOpen(path,FILE_READ|FILE_BIN);
   if(handle==INVALID_HANDLE) return false;
   ulong size=FileSize(handle);
   bool ok=size==665 && ArrayResize(bytes,665)==665;
   if(ok) ok=FileReadArray(handle,bytes,0,665)==665;
   FileClose(handle);
   return ok;
}

bool SnrWriteFixtureBytes(const string path,const uchar &bytes[],const int count)
{
   int handle=FileOpen(path,FILE_WRITE|FILE_BIN);
   if(handle==INVALID_HANDLE) return false;
   bool ok=(count==0 || FileWriteArray(handle,bytes,0,count)==(uint)count);
   FileFlush(handle);
   ok=ok && FileSize(handle)==(ulong)count;
   FileClose(handle);
   return ok;
}

bool SnrJournalState(CSnrJournal &journal,const long sequence,const bool checkpoint,
                     const string payload)
{
   SnrJournalRecord record;
   bool available;
   string error;
   return journal.Next(record,available,error) && available &&
          record.sequence==sequence && record.checkpoint==checkpoint && record.payload==payload;
}

void SnrJournalFixtures(int &failures)
{
   const string id="qa-"+IntegerToString(ChartID())+"-"+IntegerToString((long)GetTickCount64());
   const string path="SnR-foundation-"+id+".bin";
   const string identity="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA";
   string error;
   CSnrJournal journal,contender;
   bool created=journal.Open(id,identity,true,error);
   SnrCheck("journal create exclusive scratch file",created,failures);
   if(!created) return;
   SnrCheck("journal competing writer",!contender.Open(id,identity,false,error),failures);
   SnrCheck("journal rejects sequence gap and empty payload",
            !journal.Append(2,false,"3",error) && !journal.Append(1,false,"",error),failures);
   bool built=journal.Append(1,false,"3",error) && journal.Append(2,true,"3",error) &&
              journal.Append(3,false,"4",error) && journal.Append(4,true,"7",error) &&
              journal.Append(5,false,"2",error);
   SnrCheck("journal five appends",built,failures);
   journal.Close();
   SnrCheck("journal refuses reinitialization",!journal.Open(id,identity,true,error),failures);
   string other=SnrHash("different manifest");
   SnrCheck("journal rejects other manifest",!journal.Open(id,other,false,error),failures);
   bool recovered=journal.Open(id,identity,false,error);
   SnrCheck("journal recovers durable frames",recovered,failures);
   SnrCheck("journal blocks append before replay",!journal.Append(6,false,"1",error),failures);
   SnrCheck("journal latest checkpoint and suffix",
            SnrJournalState(journal,4,true,"7") && SnrJournalState(journal,5,false,"2"),failures);
   SnrJournalRecord record;
   bool available;
   SnrCheck("journal end of replay",journal.Next(record,available,error) && !available,failures);
   journal.Close();

   uchar bytes[],digest[],key[];
   bool read=SnrReadFixtureBytes(path,bytes);
   string hex="";
   if(read && CryptEncode(CRYPT_HASH_SHA256,bytes,key,digest)==32)
      for(int i=0;i<32;i++) hex+=StringFormat("%02X",digest[i]);
   // Generated independently with Python hashlib and struct.pack('<I',length).
   SnrCheck("journal independent 665-byte wire vector",
            hex=="62C29C6738899C80767D2F6ED2145B802823EE06E3323339862CC93102445AFD",failures);
   if(read)
   {
      // Replace only this fixture's bytes. The final frame begins at 554.
      SnrCheck("journal prefix ending at second checkpoint replays same state",
               SnrWriteFixtureBytes(path,bytes,554) && journal.Open(id,identity,false,error) &&
               SnrJournalState(journal,4,true,IntegerToString(3+4)) &&
               journal.Next(record,available,error) && !available,failures);
      journal.Close();
      SnrCheck("complete suffix removal detected against external sequence",
               !journal.Open(id,identity,false,error,5) && error=="Journal predates confirmed high-water mark" &&
               !journal.Append(5,false,"replacement",error),failures);
      int cuts[]={0,1,553,555,558,590,664};
      for(int i=0;i<ArraySize(cuts);i++)
      {
         bool rejected=SnrWriteFixtureBytes(path,bytes,cuts[i]) &&
                       !journal.Open(id,identity,false,error) &&
                       !journal.Append(6,false,"1",error);
         SnrCheck("journal rejects torn stream at byte "+IntegerToString(cuts[i]),rejected,failures);
         journal.Close();
      }
      bytes[120]^=1;  // Earlier event body, before both valid checkpoints.
      SnrCheck("journal rejects corruption before latest checkpoint",
               SnrWriteFixtureBytes(path,bytes,665) && !journal.Open(id,identity,false,error),failures);
      journal.Close();
      bytes[120]^=1;
      uchar invalid_bytes[],body[],replacement[];
      bool encoded=ArrayCopy(invalid_bytes,bytes)==665 && ArrayCopy(body,bytes,0,558,75)==75;
      if(encoded)
      {
         body[74]=0xFF; // Invalid UTF-8, with a deliberately matching digest.
         invalid_bytes[632]=0xFF;
         encoded=CryptEncode(CRYPT_HASH_SHA256,body,key,replacement)==32 &&
                 ArrayCopy(invalid_bytes,replacement,633,0,32)==32;
      }
      SnrCheck("journal rejects malformed UTF-8 even with a matching digest",
               encoded && SnrWriteFixtureBytes(path,invalid_bytes,665) &&
               !journal.Open(id,identity,false,error),failures);
      journal.Close();
      bool restored=SnrWriteFixtureBytes(path,bytes,665) && journal.Open(id,identity,false,error) &&
                    SnrJournalState(journal,4,true,"7") && SnrJournalState(journal,5,false,"2") &&
                    journal.Append(6,false,"1",error);
      journal.Close();
      SnrCheck("journal append after verified recovery survives another restart",
               restored && journal.Open(id,identity,false,error) && SnrJournalState(journal,4,true,"7") &&
               SnrJournalState(journal,5,false,"2") && SnrJournalState(journal,6,false,"1"),failures);
      journal.FailNextFrame(SNR_LOST_FLUSH_ACK);
      bool ambiguous=!journal.Append(7,false,"3",error) && error=="Unconfirmed journal flush" &&
                     !journal.Append(7,false,"3",error);
      SnrCheck("journal flushed but unacknowledged event recovered once",
               ambiguous && journal.Open(id,identity,false,error) &&
               SnrJournalState(journal,4,true,"7") && SnrJournalState(journal,5,false,"2") &&
               SnrJournalState(journal,6,false,"1") && SnrJournalState(journal,7,false,"3") &&
               !journal.Append(7,false,"3",error),failures);
      journal.FailNextFrame(SNR_SHORT_DIGEST);
      bool short_write=!journal.Append(8,false,"1",error) && error=="Incomplete journal write";
      SnrCheck("journal failed write closes handle and leaves torn frame quarantined",
               short_write && !journal.Append(8,false,"1",error) &&
               !journal.Open(id,identity,false,error),failures);
   }
   journal.Close();
   contender.Close();
   SnrCheck("journal scratch cleanup",FileDelete(path),failures);
}
#endif
