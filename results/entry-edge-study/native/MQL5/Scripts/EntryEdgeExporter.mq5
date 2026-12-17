#property strict
#include <SnR/TesterFeed.mqh>
SnrOffsetInterval broker_map[],london_map[],ny_map[];
const string pairs[7]={"EURUSD","GBPUSD","USDJPY","USDCHF","USDCAD","AUDUSD","NZDUSD"};
class COfflineFrame
{
public:
 CSnrMarketSeries series;
 MqlRates raw[];
 SnrExpectedBar plan[];
 int cursor,seconds;
 bool Load(string pair,int sec)
 {
  seconds=sec;cursor=0;
  int f=FileOpen("edge\\"+pair+"-"+IntegerToString(sec)+".txt",FILE_READ|FILE_TXT|FILE_ANSI,0,CP_UTF8);
  if(f==INVALID_HANDLE)return false;
  while(!FileIsEnding(f))
  {
   string line=FileReadString(f),x[];if(StringLen(line)==0)continue;
   if(StringSplit(line,'\t',x)!=10){FileClose(f);return false;}
   int n=ArraySize(raw);ArrayResize(raw,n+1,4096);ArrayResize(plan,n+1,4096);
   plan[n].open_utc=(datetime)StringToInteger(x[0]);plan[n].verified_gap_before=StringToInteger(x[9])!=0;
   raw[n].time=(datetime)StringToInteger(x[1]);raw[n].open=StringToDouble(x[2]);raw[n].high=StringToDouble(x[3]);
   raw[n].low=StringToDouble(x[4]);raw[n].close=StringToDouble(x[5]);raw[n].tick_volume=StringToInteger(x[6]);
   raw[n].spread=(int)StringToInteger(x[7]);raw[n].real_volume=StringToInteger(x[8]);
  }
  FileClose(f);string why;
  ENUM_TIMEFRAMES tf=sec==900?PERIOD_M15:(sec==3600?PERIOD_H1:PERIOD_H4);
  if(!series.Init(pair,pair,tf,plan,broker_map,why)){Print("ERROR series ",pair," ",why);return false;}
  return true;
 }
 datetime Next() {return cursor<ArraySize(plan)?plan[cursor].open_utc+seconds:D'2025.01.02';}
 bool Read(datetime end,MqlRates &bar)
 {
  MqlRates one[1],out[];one[0]=raw[cursor];string why;
  if(!series.Normalize(cursor,1,end,one,out,why)){Print("ERROR Normalize ",why);return false;}
  bar=out[0];return true;
 }
};
bool AddOffset(SnrOffsetInterval &rows[],datetime a,datetime b,int offset)
{int n=ArraySize(rows);if(ArrayResize(rows,n+1)!=n+1)return false;rows[n].from_utc=a;rows[n].until_utc=b;rows[n].offset_seconds=offset;return true;}
bool Profile(string pair,CSnrTesterFeed &calendar,bool maps)
{
 int f=FileOpen("edge\\profile.txt",FILE_READ|FILE_TXT|FILE_ANSI,0,CP_UTF8);if(f==INVALID_HANDLE)return false;
 calendar.pair=pair;
 while(!FileIsEnding(f))
 {
  string line=FileReadString(f),x[];int n=StringSplit(line,'\t',x);if(n<2)continue;
  if(x[0]=="O" && maps)
  {
   datetime a=(datetime)StringToInteger(x[1]),b=(datetime)StringToInteger(x[2]);
   AddOffset(broker_map,a,b,(int)StringToInteger(x[3]));AddOffset(london_map,a,b,(int)StringToInteger(x[4]));AddOffset(ny_map,a,b,(int)StringToInteger(x[5]));
  }
  if(x[0]=="W" && x[1]==pair)
  {
   int k=ArraySize(calendar.windows);ArrayResize(calendar.windows,k+1,1024);
   calendar.windows[k].date=(datetime)StringToInteger(x[2]);calendar.windows[k].open=(datetime)StringToInteger(x[3]);
   calendar.windows[k].end=(datetime)StringToInteger(x[4]);calendar.windows[k].cutoff=(datetime)StringToInteger(x[5]);
  }
 }
 FileClose(f);return SnrValidIntervals(broker_map)&&ArraySize(calendar.windows)>0;
}
string SessionName(datetime utc)
{
 datetime uk,ny;SnrConvertTime(london_map,utc,false,uk);SnrConvertTime(ny_map,utc,false,ny);
 MqlDateTime a,b;TimeToStruct(uk,a);TimeToStruct(ny,b);
 bool l=a.day_of_week>=1&&a.day_of_week<=5&&a.hour>=8&&a.hour<17;
 bool n=b.day_of_week>=1&&b.day_of_week<=5&&b.hour>=8&&b.hour<16;
 return l&&n?"Overlap":(l?"London-only":(n?"NY-only":"Outside"));
}
string I(long n){return IntegerToString(n);}
string D(double n){return DoubleToString(n,12);}
bool Replay(string pair,datetime origin,double previous,datetime cutoff,int output,int summary,bool first)
{
 CSnrTesterFeed calendar;if(!Profile(pair,calendar,first))return false;
 COfflineFrame frames[3];int secs[3]={900,3600,14400};
 for(int k=0;k<3;k++)if(!frames[k].Load(pair,secs[k])||frames[k].plan[0].open_utc!=origin)return false;
 CSnrAnalytics analytical;if(!analytical.Init(pair,origin,previous))return false;
 int bars=0,grid=0,signals=0;datetime first_warm=0;
 while(true)
 {
  datetime ends[3];for(int k=0;k<3;k++)ends[k]=frames[k].Next();
  datetime end=(datetime)MathMin(ends[0],MathMin(ends[1],ends[2]));if(end>cutoff)break;
  bool m=ends[0]==end,h=ends[1]==end,f=ends[2]==end;
  MqlRates q={},hour={},four={};
  if((m&&!frames[0].Read(end,q))||(h&&!frames[1].Read(end,hour))||(f&&!frames[2].Read(end,four)))return false;
  datetime ny,boundary; if(SnrConvertTime(ny_map,end,false,ny)!=SNR_TIME_OK)return false;
  datetime civil=ny-ny%86400+17*3600;if(ny<civil)civil-=86400;
  if(SnrConvertTime(ny_map,civil,true,boundary)!=SNR_TIME_OK)return false;
  SnrSignal signal;string why;
  if(m)
  {
   if(!analytical.AdvanceScheduled(frames[0].series,frames[1].series,frames[2].series,q,end,(long)boundary,h,hour,f,four,signal))
   {Print("ERROR analytical ",pair," ",TimeToString(end)," ",signal.reason);return false;}
   bars++;
   if(signal.reason!="WARMUP"&&first_warm==0)first_warm=end;
   bool aligned=signal.trend_h4==signal.trend_h1&&(signal.trend_h1==SNR_TREND_BULL||signal.trend_h1==SNR_TREND_BEAR);
   SnrSessionResult session;
   if(signal.reason!="WARMUP"&&aligned&&signal.confirmation_atr>0&&calendar.Session(end,london_map,ny_map,session)&&session.eligible)
   {
    bool sr=signal.reason=="A0_CANDIDATE";grid++;if(sr)signals++;
    string side=signal.trend_h1==SNR_TREND_BULL?"buy":"sell";
    string id="EDGE1-"+pair+"-"+I((long)end)+"-"+side;
    string row=id+"\t"+pair+"\t"+side+"\t"+I((long)end)+"\t"+I((long)signal.trend_h4)+"\t"+I((long)signal.trend_h1)+"\t"+D(signal.confirmation_atr)+"\t"+I(sr?1:0)+"\t"+signal.reason+"\t"+signal.zone.id+"\t"+I(signal.zone.version)+"\t"+D(signal.zone.lower)+"\t"+D(signal.zone.upper)+"\t"+I((long)signal.zone.created)+"\t"+I(signal.zone.age)+"\t"+I(signal.zone.visits)+"\t"+I(signal.zone.bounces)+"\t"+I(signal.zone.lineage_age)+"\t"+I(signal.zone.constituents)+"\t"+SessionName(end)+"\t"+I((long)session.flatten_utc)+"\t"+I((long)session.cutoff_utc)+"\t"+D(q.open)+"\t"+D(q.high)+"\t"+D(q.low)+"\t"+D(q.close)+"\r\n";
    if(!FileWriteString(output,row))return false;
   }
   frames[0].cursor++;
  }
  else if(!analytical.AdvanceHigherScheduled(frames[1].series,frames[2].series,end,h,hour,f,four,why))
  {Print("ERROR higher ",why);return false;}
  if(h)frames[1].cursor++;if(f)frames[2].cursor++;
 }
 FileWriteString(summary,pair+"\t"+I(bars)+"\t"+I(grid)+"\t"+I(signals)+"\t"+I((long)first_warm)+"\r\n");
 Print("PASS replay ",pair," M15=",bars," grid=",grid," SR=",signals);return true;
}
int OnStart()
{
 // FILE-ONLY research script: no broker connection, quote APIs, order requests or tester.
 int settings=FileOpen("edge\\cutoff.txt",FILE_READ|FILE_TXT|FILE_ANSI);if(settings==INVALID_HANDLE)return 1;
 datetime cutoff=(datetime)StringToInteger(FileReadString(settings));FileClose(settings);
 if(cutoff>D'2025.01.01'||cutoff<D'2023.01.01')return 2;
 int info=FileOpen("edge\\pairs.txt",FILE_READ|FILE_TXT|FILE_ANSI),out=FileOpen("edge\\features.txt",FILE_WRITE|FILE_TXT|FILE_ANSI,0,CP_UTF8),summary=FileOpen("edge\\replay-summary.txt",FILE_WRITE|FILE_TXT|FILE_ANSI);
 if(info==INVALID_HANDLE||out==INVALID_HANDLE||summary==INVALID_HANDLE)return 3;
 bool ok=true;
 for(int k=0;k<7&&ok;k++)
 {
  string row=FileReadString(info),x[];
  ok=StringSplit(row,'\t',x)==3&&x[0]==pairs[k];
  if(ok)ok=Replay(x[0],(datetime)StringToInteger(x[1]),StringToDouble(x[2]),cutoff,out,summary,k==0);
 }
 FileClose(info);FileClose(out);FileClose(summary);
 Print(ok?"EDGE EXPORT COMPLETE":"EDGE EXPORT FAILED");return ok?0:4;
}
