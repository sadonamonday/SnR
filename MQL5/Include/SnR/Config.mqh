#ifndef SNR_CONFIG_MQH
#define SNR_CONFIG_MQH
#include "Types.mqh"

bool SnrId(const string value)
{
   int n=StringLen(value);
   if(n<1 || n>64) return false;
   for(int i=0;i<n;i++)
   {
      ushort c=StringGetCharacter(value,i);
      if(!((c>='A' && c<='Z') || (c>='a' && c<='z') ||
           (c>='0' && c<='9') || c=='_' || c=='-')) return false;
   }
   return true;
}

bool SnrDigest(const string value)
{
   if(StringLen(value)!=64) return false;
   for(int i=0;i<64;i++)
   {
      ushort c=StringGetCharacter(value,i);
      if(!((c>='0' && c<='9') || (c>='A' && c<='F'))) return false;
   }
   return true;
}

// Canonical digests are uppercase SHA-256 over UTF-8 without a trailing NUL.
bool SnrUtf8(const string value,uchar &bytes[])
{
   int n=StringToCharArray(value,bytes,0,WHOLE_ARRAY,CP_UTF8);
   if(n<=1 || ArrayResize(bytes,n-1)!=n-1) return false;
   return CharArrayToString(bytes,0,n-1,CP_UTF8)==value;
}

string SnrHash(const string value)
{
   uchar bytes[],key[],digest[];
   if(!SnrUtf8(value,bytes) || CryptEncode(CRYPT_HASH_SHA256,bytes,key,digest)!=32)
      return "";
   string hex="";
   for(int i=0;i<32;i++) hex+=StringFormat("%02X",digest[i]);
   return hex;
}

bool SnrConfigHash(const SnrConfig &cfg,string &hash,string &error)
{
   hash="";
   error="";
   if(cfg.profile!="synthetic" || !SnrId(cfg.run_id) || ArraySize(cfg.series_ids)==0)
   {
      error="Invalid synthetic profile, run ID or empty series list";
      return false;
   }
   string canonical="config/1\n"+cfg.profile+"\n"+cfg.run_id;
   for(int i=0;i<ArraySize(cfg.series_ids);i++)
   {
      if(!SnrId(cfg.series_ids[i])) { error="Invalid series ID"; return false; }
      for(int j=0;j<i;j++)
         if(cfg.series_ids[i]==cfg.series_ids[j]) { error="Duplicate series"; return false; }
      canonical+="\n"+cfg.series_ids[i];
   }
   hash=SnrHash(canonical);
   if(hash=="") error="Unable to hash configuration";
   return hash!="";
}

// Inputs are actual content fingerprints supplied by the calling data reader.
bool SnrValidateManifest(const SnrConfig &cfg,const SnrManifest &m,
                         const string source,const string input_hash,const string calendar,
                         string &identity,string &error)
{
   identity="";
   string config_hash;
   if(!SnrConfigHash(cfg,config_hash,error)) return false;
   if(m.schema!=1 || m.revision!="P51-R1" || m.config_sha256!=config_hash ||
      !SnrDigest(source) || !SnrDigest(input_hash) || !SnrDigest(calendar) ||
      m.source_sha256!=source || m.input_sha256!=input_hash || m.calendar_sha256!=calendar ||
      m.coverage_from<0 || m.coverage_until<=m.coverage_from ||
      m.coverage_until>SNR_MAX_DATETIME)
   {
      error="Manifest schema, identity, coverage or evidence mismatch";
      return false;
   }
   identity=SnrHash("manifest/1\n"+m.revision+"\n"+config_hash+"\n"+source+
                    "\n"+input_hash+"\n"+calendar+"\n"+IntegerToString((long)m.coverage_from)+
                    "\n"+IntegerToString((long)m.coverage_until));
   if(identity=="") error="Unable to hash manifest";
   return identity!="";
}
#endif
