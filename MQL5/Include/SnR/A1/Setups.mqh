#ifndef SNR_A1_SETUPS
#define SNR_A1_SETUPS
#include "Patterns.mqh"

// Enum order is the owner's arbitration order.
enum A1SetupFamily { BREAKOUT_RETEST, REVERSAL, TREND_CONTINUATION };
struct A1SetupFrame
{
   MqlRates bar,previous;
   A1FrameView h4,h1,beforeH1,m15;
   double priorATR;
   datetime cutoff,day;
   bool session,warm;
};
struct A1Candidate
{
   string id,lineage,classification,patterns,breakPatterns,reason,confirmedAligned;
   A1SetupFamily family;
   int direction;
   A1Level zone,originOpposite;
   A1SetupFrame signal;
   A1Swing a,b;
   MqlRates breakout;
   A1FrameView breakoutContext,breakoutH4;
   datetime contact;
   double invalidation,frozenATR;
   int mask,alignedMask,developing,confirmedMask;
   bool geometric,candle,patternConflict;
};
struct A1RetestWatch
{
   A1Level zone,originOpposite;
   MqlRates bar;
   A1FrameView context,h4;
   string patterns;
   double atr;
   int direction,expires;
   datetime cutoff;
};
struct A1Pullback
{
   A1Swing a,b;
   int direction,start;
   double atr,extreme;
   A1Level zone;
   datetime contact;
};

bool A1SetupRegime(A1SetupFamily family,int d,A1Regime label,A1RegimeFilter mode)
{
   if(label==REG_UNKNOWN) return false;
   if(mode==A1_REGIME_OFF) return true;
   if(family==REVERSAL) return label==REG_RANGE;
   if(family==BREAKOUT_RETEST) return label==REG_COMPRESSION || label==REG_TRANSITIONAL;
   return label==(d>0 ? REG_BULLISH_TREND : REG_BEARISH_TREND);
}
bool A1Nearer(const A1Level &a,const A1Level &b,double close)
{
   double da=MathAbs(close-a.centre),db=MathAbs(close-b.centre);
   if(da!=db) return da<db;
   if(a.created!=b.created) return a.created<b.created;
   return StringCompare(a.id,b.id)<0;
}
bool A1PatternGate(A1Candidate &c,const A1Pattern &patterns[],A1PatternFilter mode,double tolerance)
{
   c.patternConflict=false;
   c.mask=0; c.alignedMask=0; c.developing=0; c.confirmedMask=0;
   c.confirmedAligned=""; c.patterns=""; c.geometric=false; c.candle=false;
   for(int i=0;i<ArraySize(patterns);i++)
   {
      A1Pattern p=patterns[i];
      if(p.known>c.signal.m15.closed || p.confirmed>c.signal.m15.closed ||
         p.breakout>c.signal.m15.closed || p.changed>c.signal.m15.closed ||
         p.state==EXPIRED || p.state==INVALIDATED) continue;
      int bit=1<<(int)p.family;
      c.mask|=bit;
      if(p.state==DEVELOPING) c.developing|=bit;
      else c.confirmedMask|=bit;
      if(InpA1PatternGateV2==ON)
      {
         datetime signal=c.signal.m15.closed;
         double pad=tolerance*c.signal.m15.atr;
         double lo=c.zone.lower-pad,hi=c.zone.upper+pad;
         int at=p.detected+p.age;
         double boundary=p.direction>0 ? p.upper.At(at) : p.lower.At(at);
         if(p.family==P5_CANDLE)
         {
            if(!(p.pin || p.engulf || p.big_shadow) || p.candleClose>signal ||
               (p.seconds==900 ? p.candleClose!=signal : p.seconds!=3600 || signal-p.candleClose>1800) ||
               p.candleHigh<lo || p.candleLow>hi) continue;
         }
         else if(p.family==P6_INSIDE)
         {
            if(p.state!=BROKEN_OUT || !p.breakout || signal-p.breakout>1800 || boundary<lo || boundary>hi) continue;
         }
         else if((p.extreme<lo || p.extreme>hi) && (boundary<lo || boundary>hi)) continue;
         if(p.family==P1_DOUBLE && p.state==DEVELOPING && p.firstTurn>0 &&
            p.firstTurn==c.zone.origin && p.seconds==PeriodSeconds(c.zone.frame)) continue;
         if(p.direction==-c.direction && (p.state==CONFIRMED || p.state==BROKEN_OUT))
            c.patternConflict=true;
      }
      if(p.direction!=c.direction) continue;
      bool geometric=p.family<=P4_WEDGE;
      if(geometric)
      {
         if(c.family==REVERSAL && p.family!=P1_DOUBLE && p.family!=P4_WEDGE) continue;
         if(c.family==BREAKOUT_RETEST && p.family==P1_DOUBLE) continue;
         if(c.family==TREND_CONTINUATION && p.family!=P3_FLAG) continue;
         int index=p.detected+p.age;
         double line=p.direction>0 ? p.upper.At(index) : p.lower.At(index);
         double lo=c.zone.lower-tolerance*c.signal.m15.atr,hi=c.zone.upper+tolerance*c.signal.m15.atr;
         if((p.extreme<lo || p.extreme>hi) && (line<lo || line>hi)) continue;
         c.geometric=true;
      }
      else
      {
         if(p.family==P6_INSIDE && (p.state!=BROKEN_OUT || !p.breakout)) continue;
         if(p.family==P5_CANDLE && !(p.pin || p.engulf || p.big_shadow)) continue;
         if(mode!=A1_PATTERN_CANDLE_ONLY && ((c.family==REVERSAL && p.family==P6_INSIDE) ||
            (c.family==BREAKOUT_RETEST && p.family==P5_CANDLE))) continue;
         c.candle=true;
      }
      if(p.state==CONFIRMED || p.state==BROKEN_OUT)
      {
         string subtype=EnumToString(p.family);
         if(p.family==P1_DOUBLE) subtype=p.direction>0 ? "BOTTOM" : "TOP";
         if(p.pin) subtype+="/PIN";
         if(p.engulf) subtype+="/ENGULF";
         if(p.big_shadow) subtype+="/BIG_SHADOW";
         c.confirmedAligned+=p.id+"="+subtype+"|";
      }
      c.alignedMask|=bit;
      c.patterns+=p.id;
      if(p.pin) c.patterns+="/PIN";
      if(p.engulf) c.patterns+="/ENGULF";
      if(p.big_shadow) c.patterns+="/BIG_SHADOW";
      c.patterns+="|";
   }
   if(mode==A1_PATTERN_OFF) return true;
   if(c.patternConflict) return false;
   if(mode==A1_PATTERN_GEOMETRIC_ONLY) return c.geometric;
   if(mode==A1_PATTERN_CANDLE_ONLY) return c.candle;
   return c.geometric || c.candle;
}

int A1Arbitrate(A1Candidate &list[],string &suppressed)
{
   suppressed="";
   int winner=-1;
   bool conflict=false;
   for(int i=0;i<ArraySize(list);i++)
   {
      if(StringLen(list[i].reason)>0) continue;
      if(winner<0) { winner=i; continue; }
      if(list[i].direction!=list[winner].direction) conflict=true;
      if(list[i].family<list[winner].family ||
         (list[i].family==list[winner].family && A1Nearer(list[i].zone,list[winner].zone,list[i].signal.bar.close)))
         winner=i;
   }
   if(conflict) winner=-1;
   for(int i=0;i<ArraySize(list);i++)
   {
      if(StringLen(list[i].reason)>0) continue;
      if(i==winner) list[i].reason="SELECTED";
      else
      {
         list[i].reason=conflict ? "OPPOSING_SETUPS" : "SUPPRESSED";
         suppressed+=list[i].id+"|";
      }
   }
   return winner;
}

class CA1Setups
{
private:
   A1Config config;
   double proximity;
   A1Swing last;
   A1RetestWatch watches[];
   A1Pullback pulls[];
   datetime watermark;

   bool Add(A1Candidate &c,const A1SetupFrame &f,const A1Pattern &patterns[])
   {
      c.signal=f; c.reason="";
      c.id=c.zone.symbol+"/"+EnumToString(c.family)+"/"+c.lineage+"/"+IntegerToString(f.m15.closed);
      for(int j=0;j<ArraySize(candidates);j++)
         if(candidates[j].id==c.id) { c.id+="/"+IntegerToString(ArraySize(candidates)); break; }
      A1Regime label=c.family==BREAKOUT_RETEST ? c.breakoutContext.regime : f.h1.regime;
      bool aligned=A1PatternGate(c,patterns,config.pattern,proximity);
      if(!A1SetupRegime(c.family,c.direction,label,config.regime)) c.reason="REGIME";
      else if(!aligned) c.reason=c.patternConflict ? "PATTERN_CONFLICT" : "PATTERN";
      else if(!f.warm) c.reason="WARMUP";
      else if(!f.session || f.m15.closed>=f.cutoff) c.reason="SESSION";
      int n=ArraySize(candidates);
      if(ArrayResize(candidates,n+1,8)!=n+1) return false;
      candidates[n]=c;
      return true;
   }
   bool Reversal(const A1Level &z,const A1SetupFrame &f,const A1Pattern &patterns[])
   {
      MqlRates bar=f.bar;
      int d=z.support ? 1 : -1;
      double edge=z.support ? z.upper : z.lower,far=z.support ? z.lower : z.upper;
      double tip=z.support ? bar.low : bar.high;
      double range=bar.high-bar.low,tail=z.support ? bar.high-bar.close : bar.close-bar.low;
      if(range<=0 || d*(f.previous.close-edge)<=0 || d*(tip-edge)>0 ||
         d*(tip-(far-d*.50*f.priorATR))<0 || d*(bar.close-edge)<=0 || tail>.35*range) return true;
      A1Candidate c={};
      c.family=REVERSAL; c.direction=d; c.zone=z; c.lineage=z.lineage;
      c.classification=d*(tip-far)<0 ? "SPRING" : "BOUNCE";
      c.invalidation=z.support ? MathMin(tip,far) : MathMax(tip,far);
      c.frozenATR=f.priorATR; c.contact=bar.time;
      return Add(c,f,patterns);
   }
   bool Register(const A1Level &z,const A1SetupFrame &f,const A1Pattern &patterns[],const A1Level &zones[])
   {
      int d=z.support ? -1 : 1;
      double edge=z.support ? z.lower : z.upper,range=f.bar.high-f.bar.low;
      if(f.m15.closed>=f.cutoff || range<=0 || d*(f.previous.close-edge)>0 ||
         d*(f.bar.close-(edge+d*.25*f.priorATR))<=0 || d*(f.bar.close-f.bar.open)<.5*range ||
         !A1SetupRegime(BREAKOUT_RETEST,d,f.beforeH1.regime,config.regime)) return true;
      int n=ArraySize(watches);
      for(int i=0;i<n;i++) if(watches[i].zone.lineage==z.lineage) return true;
      if(ArrayResize(watches,n+1,8)!=n+1) return false;
      A1Candidate atBreak={};
      atBreak.family=BREAKOUT_RETEST; atBreak.direction=d; atBreak.zone=z; atBreak.signal=f;
      A1PatternGate(atBreak,patterns,A1_PATTERN_OFF,proximity);
      watches[n].patterns=atBreak.patterns; watches[n].h4=f.h4;
      ZeroMemory(watches[n].originOpposite);
      for(int j=0;j<ArraySize(zones);j++)
      {
         A1Level other=zones[j];
         if(other.support==z.support || other.confirmed>f.bar.time || d*(z.centre-other.centre)<=0) continue;
         if(!watches[n].originOpposite.confirmed || A1Nearer(other,watches[n].originOpposite,z.centre))
            watches[n].originOpposite=other;
      }
      watches[n].zone=z; watches[n].context=f.beforeH1; watches[n].atr=f.priorATR;
      watches[n].direction=d; watches[n].bar=f.bar; watches[n].cutoff=f.cutoff;
      watches[n].expires=f.m15.bars+16;
      return true;
   }
   bool Retests(const A1SetupFrame &f,const A1Pattern &patterns[])
   {
      for(int i=ArraySize(watches)-1;i>=0;i--)
      {
         A1RetestWatch w=watches[i];
         int d=w.direction;
         double edge=d>0 ? w.zone.upper : w.zone.lower,far=d>0 ? w.zone.lower : w.zone.upper;
         double tip=d>0 ? f.bar.low : f.bar.high,range=f.bar.high-f.bar.low;
         double tail=d>0 ? f.bar.high-f.bar.close : f.bar.close-f.bar.low;
         if(f.m15.closed>=w.cutoff || f.m15.bars>w.expires || d*(f.bar.close-far)<0)
         { ArrayRemove(watches,i,1); continue; }
         if(f.bar.time>w.bar.time && range>0 && d*(tip-(edge+d*.10*w.atr))<=0 &&
            d*(f.bar.close-edge)>0 && tail<=.40*range)
         {
            A1Candidate c={};
            c.family=BREAKOUT_RETEST; c.zone=w.zone; c.lineage=w.zone.lineage; c.direction=d;
            c.originOpposite=w.originOpposite;
            c.breakPatterns=w.patterns; c.breakoutH4=w.h4;
            c.breakout=w.bar; c.breakoutContext=w.context; c.frozenATR=w.atr;
            c.contact=f.bar.time; c.classification="RETEST";
            c.invalidation=d>0 ? MathMin(tip,far) : MathMax(tip,far);
            if(!Add(c,f,patterns)) return false;
            ArrayRemove(watches,i,1);
         }
         else if(f.m15.bars==w.expires) ArrayRemove(watches,i,1);
      }
      return true;
   }
   void Contact(A1Pullback &p,const A1SetupFrame &f,const A1Level &zones[],double low,double high)
   {
      int d=p.direction;
      double margin=proximity*f.m15.atr;
      for(int j=0;j<ArraySize(zones);j++)
      {
         A1Level z=zones[j];
         if(z.support!=(d>0) || z.confirmed>f.bar.time ||
            low>z.upper+margin || high<z.lower-margin) continue;
         if(!p.contact || A1Nearer(z,p.zone,f.bar.close)) { p.zone=z; p.contact=f.bar.time; }
      }
   }
   bool Continuations(const A1SetupFrame &f,const A1Level &zones[],const A1Pattern &patterns[])
   {
      for(int i=ArraySize(pulls)-1;i>=0;i--)
      {
         A1Pullback p=pulls[i];
         int age=f.m15.bars-p.start,d=p.direction;
         p.extreme=d>0 ? MathMin(p.extreme,f.bar.low) : MathMax(p.extreme,f.bar.high);
         double retrace=(p.b.price-p.extreme)/(p.b.price-p.a.price);
         if(age>12 || retrace>.60 || d*(p.extreme-p.a.price)<0) { ArrayRemove(pulls,i,1); continue; }
         Contact(p,f,zones,f.bar.low,f.bar.high);
         pulls[i]=p;
         double range=f.bar.high-f.bar.low;
         bool trigger=d>0 ? f.bar.close>f.previous.high : f.bar.close<f.previous.low;
         if(age>=2 && retrace>=.20 && p.contact && trigger && range>0 && d*(f.bar.close-f.bar.open)>=.5*range)
         {
            A1Candidate c={};
            c.family=TREND_CONTINUATION; c.direction=d; c.zone=p.zone; c.contact=p.contact;
            c.a=p.a; c.b=p.b; c.frozenATR=p.atr; c.invalidation=p.extreme;
            c.lineage=A1SwingKey(p.a)+"/"+A1SwingKey(p.b); c.classification="PULLBACK";
            if(!Add(c,f,patterns)) return false;
            ArrayRemove(pulls,i,1);
         }
         else if(age==12) ArrayRemove(pulls,i,1);
      }
      if(!f.m15.confirmed) return true;
      A1Swing b=f.m15.event;
      int d=b.high ? 1 : -1;
      if(last.confirmed && last.high!=b.high && b.index>last.index && b.index-last.index<=12 &&
         d*(b.price-last.price)>=2*f.m15.atr)
      {
         double extreme=b.counter_price>0 ? b.counter_price : b.price;
         double retrace=(b.price-extreme)/(b.price-last.price);
         if(retrace>.60 || d*(extreme-last.price)<0) { last=b; return true; }
         int n=ArraySize(pulls);
         if(ArrayResize(pulls,n+1,8)!=n+1) return false;
         ZeroMemory(pulls[n]);
         pulls[n].a=last; pulls[n].b=b; pulls[n].direction=d; pulls[n].start=f.m15.bars;
         pulls[n].atr=f.m15.atr; pulls[n].extreme=extreme;
         if(b.counter_price>0)
            Contact(pulls[n],f,zones,d>0 ? extreme : f.bar.low,d>0 ? f.bar.high : extreme);
      }
      last=b;
      return true;
   }
public:
   A1Candidate candidates[];
   int chosen;
   void Expire(datetime at)
   {
      for(int i=ArraySize(watches)-1;i>=0;i--)
         if(at>=watches[i].cutoff) ArrayRemove(watches,i,1);
   }
   string suppressed;
   A1PatternFilter Filter() const { return config.pattern; }
   double Tolerance() const { return proximity; }
   void Init(const A1Config &cfg,double tolerance)
   {
      config=cfg; proximity=tolerance; watermark=0; chosen=-1; ZeroMemory(last);
      ArrayFree(candidates); ArrayFree(pulls); ArrayFree(watches);
   }
   bool Advance(const A1SetupFrame &f,const A1Level &zones[],const A1Pattern &patterns[])
   {
      if(f.m15.closed<=watermark || f.m15.closed!=f.bar.time+900 || f.h1.closed>f.m15.closed ||
         f.h4.closed>f.m15.closed || f.beforeH1.closed>f.bar.time ||
         (f.m15.confirmed && (f.m15.event.confirmed!=f.m15.closed ||
            f.m15.event.index>=f.m15.bars || f.m15.event.extreme_open>f.bar.time))) return false;
      watermark=f.m15.closed; chosen=-1; suppressed=""; ArrayResize(candidates,0);
      if(!A1Measured(f.m15.atr) || f.m15.atr<=0 || !f.previous.time)
      { ArrayFree(watches); ArrayFree(pulls); ZeroMemory(last); return true; }
      if(config.breakout_retest && !Retests(f,patterns)) return false;
      if(config.trend_continuation && !Continuations(f,zones,patterns)) return false;
      if(A1Measured(f.priorATR) && f.priorATR>0)
         for(int i=0;i<ArraySize(zones);i++)
         {
            if(zones[i].confirmed>f.bar.time) continue;
            if(config.reversal && !Reversal(zones[i],f,patterns)) return false;
            if(config.breakout_retest && !Register(zones[i],f,patterns,zones)) return false;
         }
      chosen=A1Arbitrate(candidates,suppressed);
      return true;
   }
};
#endif

