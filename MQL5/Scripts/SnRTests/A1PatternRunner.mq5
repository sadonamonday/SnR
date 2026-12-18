#property strict
#include <SnR/A1/ContextFeed.mqh>
#include "A1ContextSample.mqh"
int failures=0;
const datetime origin4=D'2024.01.08 00:00';
void Check(bool pass,string name)
{
   if(!pass) failures++;
   Print(pass ? "PASS " : "FAIL ",name);
}
MqlRates Bar4(int i,double o,double h,double l,double c,int period=900)
{
   MqlRates b={}; b.time=origin4+i*period;
   b.open=o; b.high=h; b.low=l; b.close=c; return b;
}
A1Swing Turn(int i,bool high,double price,int at)
{
   A1Swing s={}; s.index=i; s.high=high; s.price=price;
   s.extreme_open=origin4+i*900; s.confirmed=origin4+(at+1)*900;
   return s;
}
bool Step(CA1Patterns &book,int i,const MqlRates &b,double atr=1,int pivot=-1,bool high=false,double price=0,int seconds=900)
{
   A1FrameView v={}; v.bars=i+1; v.closed=b.time+seconds; v.atr=atr;
   if(pivot>=0) { v.confirmed=true; v.event=Turn(pivot,high,price,i); }
   return book.Advance(b,v);
}
void Mirror(A1Swing &s[])
{
   for(int i=0;i<ArraySize(s);i++) { s[i].high=!s[i].high; s[i].price=220-s[i].price; }
}
void Geometry4()
{
   for(int d=-1;d<=1;d+=2)
   {
      A1PatternOptions opt={false,true,true,true,false,false,.5};
      CA1Patterns book; book.Init("EURUSD",900,opt);
      double prices[4]={1,1.004,1.0018,1.0042};
      bool ok=true;
      for(int i=0;i<=15;i++)
      {
         double x=prices[i/5],mid=d>0 ? 1.0035 : 1.0065;
         ok=ok && Step(book,i,Bar4(i,mid,mid+.001,mid-.001,mid),.001,i%5==0 ? i : -1,
                       (i/5%2==1)==(d>0),d>0 ? x : 2.01-x);
      }
      Check(ok && book.Count()==1 && book.Current(0).family==P2_TRIANGLE &&
            book.Current(0).direction==d && book.flags[NOT_ENOUGH_SWINGS]==4,"triangle excludes wedge, P3 short history");
   }
   A1Pattern p;
   A1Swing s[4];
   s[0]=Turn(0,true,110,1); s[1]=Turn(2,false,102,3);
   s[2]=Turn(6,true,110,7); s[3]=Turn(8,false,106,9);
   Check(A1Channel(s,4,1,P2_TRIANGLE,p) && p.direction==1 && p.upper.price==110 &&
      MathAbs(p.lower.At(5)-104)<1e-10,"P2 ascending on actual uneven indices");
   Mirror(s);
   Check(A1Channel(s,4,1,P2_TRIANGLE,p) && p.direction==-1,"P2 descending mirror");
   Mirror(s); s[3].price=103;
   Check(!A1Channel(s,4,1,P2_TRIANGLE,p),"P2 inadequate common-interval narrowing");
   s[2].price=112; s[3].price=108;
   Check(A1Channel(s,4,1,P4_WEDGE,p) && p.direction==-1,"P4 rising bearish");
   Mirror(s);
   Check(A1Channel(s,4,1,P4_WEDGE,p) && p.direction==1,"P4 falling bullish");
   Mirror(s); s[3].price=104;
   Check(!A1Channel(s,4,1,P4_WEDGE,p),"P4 parallel lines rejected");
   A1Swing f[5];
   f[0]=Turn(0,false,100,1); f[1]=Turn(4,true,110,5); f[2]=Turn(6,false,107,7);
   f[3]=Turn(8,true,109,9); f[4]=Turn(10,false,106,11);
   Check(A1Flag(f,0,5,11,1,106,p) && p.direction==1 && p.limit==105 &&
         p.upper.slope==-.25 && p.lower.slope==-.25,"P3 bull flag fitted parallel pullback");
   Check(!A1Flag(f,0,5,11,1,104.99,p) && !A1Flag(f,0,5,20,1,106,p),"P3 deep and overlong pullbacks rejected");
   Mirror(f);
   Check(A1Flag(f,0,5,11,1,114,p) && p.direction==-1,"P3 bear flag mirror");
   A1Swing a=Turn(0,true,110,1),b=Turn(2,false,108,3),c=Turn(4,true,110.5,5);
   Check(A1Double(a,b,c,1,p) && p.direction==-1 && p.lower.price==108,"P1 double top four-bar minimum and inclusive tolerance");
   c.price=110.51;
   Check(!A1Double(a,b,c,1,p),"P1 excessive separation rejected");
}
void Doubles4()
{
   A1PatternOptions opt={true,false,false,false,false,false,.5};
   CA1Patterns book;
   book.Init("EURUSD",900,opt);
   Check(Step(book,0,Bar4(0,1,1.001,1,1),.001,0,false,1) &&
      Step(book,1,Bar4(1,1,1.002,1,1.002),.001,1,true,1.002) &&
      Step(book,2,Bar4(2,1.002,1.002,.9996,.9997),.001) &&
      Step(book,3,Bar4(3,1,1.001,1,1.0001),.001) &&
      Step(book,4,Bar4(4,1,1.001,1,1.0001),.001) && !book.Count(),"failed first turn stays abandoned");
   for(int scenario=0;scenario<4;scenario++)
   {
      book.Init("EURUSD",900,opt);
      bool ok=Step(book,0,Bar4(0,101,102,100,101),1,0,false,100);
      ok=ok && Step(book,1,Bar4(1,101,103,101,102)) &&
         Step(book,2,Bar4(2,102,104,102,103),1,2,true,104) &&
         Step(book,3,Bar4(3,103,103,101,102)) &&
         Step(book,4,Bar4(4,102,102,100.2,100.5));
      Check(ok && book.Count()==1 && book.Current(0).state==DEVELOPING && !book.Current(0).confirmed,
            "P1 observed second test before C");
      A1Pattern prior=book.Current(0);
      if(scenario==3)
      {
         Check(Step(book,5,Bar4(5,100,101,99,99.5)) && book.Count()==0 &&
            book.Event(0).state==INVALIDATED,"P1 developing A breach");
         continue;
      }
      ok=Step(book,5,Bar4(5,100.5,102,100.4,102),2,4,false,100.2);
      Check(ok && book.Count()==1 && book.Current(0).state==CONFIRMED && book.Current(0).atr==1 &&
         book.Current(0).parent==prior.id && prior.state==DEVELOPING && book.Current(0).confirmed==origin4+5400,
         "P1 frozen detection ATR and distinct later C reference");
      Check(!Step(book,5,Bar4(5,100,105,99,104)) && book.Count()==1,"duplicate bar cannot redraw");
      if(scenario==0)
      {
         Check(Step(book,6,Bar4(6,102,105,101,104.1)) && book.Current(0).state==CONFIRMED,
            "strict neckline buffer");
         Check(Step(book,7,Bar4(7,104,106,103,105),5) && book.Current(0).state==BROKEN_OUT &&
            !book.Current(0).retest,"subsequent breakout without same-bar retest");
         Check(Step(book,8,Bar4(8,105,106,104,105)) && book.Current(0).retest==origin4+8100,
            "later retest timestamp");
      }
      if(scenario==1)
         Check(Step(book,6,Bar4(6,102,103,99,99.7)) && !book.Count() &&
            book.Event(0).state==INVALIDATED,"P1 confirmed wrong-side close invalidates");
      if(scenario==2)
      {
         for(int i=6;i<=17;i++) ok=ok && Step(book,i,Bar4(i,102,103,101,102));
         Check(ok && !book.Count() && book.Event(0).state==EXPIRED,"12 originating closes expire unused geometry");
         Check(Step(book,18,Bar4(18,103,106,102,105)) && !book.Count(),"expired geometry never resurrected");
      }
   }
}
void Candle4()
{
   A1Pattern p;
   MqlRates prior=Bar4(0,1.12348,1.12349,1.12344,1.12345);
   MqlRates curr=Bar4(1,1.12345,1.12351,1.12330,1.12350);
   Check(A1Candle(curr,prior,.00030,1,p) && p.pin && p.engulf && p.big_shadow,"P5 native precision pin, engulf and BIG_SHADOW");
   curr.high=prior.high; curr.close=prior.high;
   Check(A1Candle(curr,prior,1,1,p) && !p.pin && !p.big_shadow && p.engulf,"strict outer range and independent engulf");
   prior=Bar4(0,102,105,101,104); curr=Bar4(1,104,113,100,101);
   Check(A1Candle(curr,prior,10,-1,p) && p.pin && p.engulf && p.big_shadow,"P5 bearish mirror");
   curr=Bar4(1,104,104,104,104);
   Check(!A1Candle(curr,prior,1,1,p),"zero range rejected");
   A1PatternOptions opt={false,false,false,false,false,true,.5};
   CA1Patterns book;
   for(int mode=0;mode<4;mode++)
   {
      int sec=mode==3 ? 3600 : 900;
      book.Init("USDJPY",sec,opt);
      bool ok=Step(book,0,Bar4(0,102,105,99,103,sec),1,-1,false,0,sec) &&
         Step(book,1,Bar4(1,102,104,100,101,sec),1,-1,false,0,sec);
      Check(ok && book.Count()==1 && book.Current(0).direction==0 && book.Current(0).upper.price==105,
         "P6 neutral with frozen mother");
      if(mode<2)
      {
         ok=Step(book,2,Bar4(2,101,107,98,mode==0 ? 106 : 98));
         Check(ok && book.Current(0).direction==(mode==0 ? 1 : -1) && book.Current(0).state==BROKEN_OUT,"P6 close chooses direction");
      }
      else
      {
         for(int j=2;j<=1+3600/sec;j++) ok=ok && Step(book,j,Bar4(j,102,105,99,105,sec),1,-1,false,0,sec);
         Check(ok && book.Count()==0 && book.Event(0).state==EXPIRED,"P6 equality and timeframe-equivalent expiry");
      }
   }
   opt.inside=false; book.Init("EURUSD",900,opt);
   Check(Step(book,0,prior) && Step(book,1,Bar4(1,102,104,101.1,103)) && !book.Count(),"disabled families suppressed");
}
void Projection4()
{
   A1PatternOptions opt={false,true,false,false,false,false,.5};
   CA1Patterns book;
   for(int scenario=0;scenario<3;scenario++)
   {
      book.Init("EURUSD",900,opt);
      bool ok=true;
      for(int i=0;i<=8;i++)
      {
         bool high=i==0 || i==6,low=i==2 || i==8;
         double price=high ? 110 : (i==2 ? 102 : 106);
         MqlRates b=Bar4(i,108,high ? 110 : 109,low ? price : 107,108);
         ok=ok && Step(book,i,b,1,high || low ? i : -1,high,price);
      }
      Check(ok && book.Count()==1 && book.Current(0).state==CONFIRMED,"P2 geometry precedes directional close");
      if(scenario==0)
         Check(Step(book,9,Bar4(9,108,111,107,110.2),4) && book.Current(0).state==BROKEN_OUT,
            "triangle break uses frozen ATR");
      if(scenario==1)
         Check(Step(book,9,Bar4(9,108,109,106,106.3)) && !book.Count() && book.Event(0).state==INVALIDATED,
            "projected opposite boundary breach");
      if(scenario==2)
      {
         for(int i=9;i<=14;i++) ok=ok && Step(book,i,Bar4(i,110,110,110,110));
         Check(ok && !book.Count() && book.Event(0).state==INVALIDATED,"projected apex ends geometry");
      }
   }
   opt.triangles=false; opt.flags=true;
   book.Init("EURUSD",900,opt);
   bool ok=true;
   for(int i=0;i<=10;i++)
   {
      bool high=i==4 || i==8,low=i==0 || i==6 || i==10;
      double price=i==0 ? 100 : (i==4 ? 110 : (i==6 ? 107 : (i==8 ? 109 : 106)));
      double close=i<4 ? 102 : 108;
      MqlRates b=Bar4(i,close,high ? price : close,low ? price : close,close);
      ok=ok && Step(book,i,b,1,high || low ? i : -1,high,price);
   }
   Check(ok && book.Count()==1 && book.Current(0).family==P3_FLAG,"flag published from confirmed impulse and consolidation");
   Check(Step(book,11,Bar4(11,108,108,104.9,107)) && !book.Count() &&
      book.Event(0).state==INVALIDATED,"intrabar pullback beyond half invalidates flag");
}
void Conflict4()
{
   A1Pattern all[2];
   ZeroMemory(all);
   all[0].direction=1; all[0].extreme=100; all[0].upper.price=110;
   all[1].direction=-1; all[1].id="opposing";
   A1FrameView h4={},h1={}; h4.regime=REG_RANGE; h1.regime=REG_BULLISH_TREND;
   A1Level zones[1]; zones[0].id="support"; zones[0].lower=98; zones[0].upper=99;
   A1Confluence c;
   A1Describe(all[0],all,zones,h4,h1,2,.5,c);
   Check(c.near_zone && c.distance==1 && !c.extreme_hit && c.opposing=="opposing|" &&
      c.h4.regime==REG_RANGE && c.h1.regime==REG_BULLISH_TREND,"conflict and inclusive M15 tolerance preserve both contexts");
   zones[0].lower=110; zones[0].upper=111;
   A1Describe(all[0],all,zones,h4,h1,1,.5,c);
   Check(c.boundary_hit && !c.extreme_hit && c.distance==0,"zone intersects breakout boundary");
}
bool Stream4(int length,string &prefix)
{
   CA1ContextFeed feed;
   feed.pair="EURUSD";
   A1Thresholds cfg={1,.8,25,20,.05};
   A1PatternOptions opt={true,true,true,true,true,true,.5};
   feed.EnablePatterns(opt);
   if(!feed.SeedFrames(1.06774,origin4)) return false;
   prefix="";
   for(int i=0;i<length;i++)
   {
      MqlRates bars[3];
      datetime due[3]={};
      bars[0]=Bar4(i,sampleOHLC[i][0],sampleOHLC[i][1],sampleOHLC[i][2],sampleOHLC[i][3]);
      due[0]=bars[0].time+900;
      if(i%4==3)
      {
         bars[1]=bars[0]; bars[1].time-=2700; bars[1].open=sampleOHLC[i-3][0];
         for(int j=i-3;j<i;j++)
         {
            bars[1].high=MathMax(bars[1].high,sampleOHLC[j][1]);
            bars[1].low=MathMin(bars[1].low,sampleOHLC[j][2]);
         }
         due[1]=due[0];
      }
      string why;
      if(!feed.ApplyClosed(due[0],due,bars,cfg,false,why)) return false;
      A1Pattern patterns[];
      if(!feed.Patterns(patterns)) return false;
      for(int j=0;j<ArraySize(patterns);j++)
      {
         A1Pattern p=patterns[j];
         if(p.known>due[0] || p.confirmed>due[0] || p.breakout>due[0] || p.retest>due[0]) return false;
         if(i<40) prefix+=IntegerToString(i)+p.id+EnumToString(p.state)+A1Number(p.atr)+A1Number(p.extreme);
      }
   }
   return true;
}
int OnStart()
{
   Geometry4(); Doubles4(); Candle4(); Projection4(); Conflict4();
   string shorter,full;
   Check(Stream4(40,shorter) && Stream4(64,full) && StringLen(shorter)>0 && shorter==full,
      "truncated pattern replay matches longer prefix through A1 feed");
   PrintFormat("fixture failures: %d",failures);
   return failures;
}
