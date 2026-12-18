#ifndef SNR_A1_PATTERNS
#define SNR_A1_PATTERNS
#include "PatternGeometry.mqh"

struct A1Confluence
{
   A1Pattern pattern;
   string zone,opposing;
   double distance,boundary;
   bool near_zone,extreme_hit,boundary_hit;
   A1FrameView h4,h1;
};

class CA1Patterns
{
private:
   string prefix;
   int period,index,count;
   datetime end;
   A1PatternOptions options;
   A1Swing swings[18];
   A1Pattern live[],events[];
   MqlRates previous,history[16];
   bool tested,abandoned;
   double testATR;
   string testID;

   bool Emit(const A1Pattern &p)
   {
      int n=ArraySize(events);
      if(ArrayResize(events,n+1,16)!=n+1) return false;
      events[n]=p;
      return true;
   }
   bool Publish(A1Pattern &p,bool developing=false)
   {
      p.id=prefix+EnumToString(p.family)+"/"+IntegerToString(p.direction)+"/"+p.refs;
      p.seconds=period;
      if(p.family==P5_CANDLE) p.candleClose=end;
      p.known=end; p.changed=end; p.detected=index;
      p.state=developing ? DEVELOPING : CONFIRMED;
      if(!developing) p.confirmed=end;
      int n=ArraySize(live);
      if(ArrayResize(live,n+1,32)!=n+1) return false;
      live[n]=p;
      return Emit(p);
   }
   bool PublishChannel(A1Pattern &p,const MqlRates &b)
   {
      double top=p.upper.At(index),bottom=p.lower.At(index);
      if(top<=bottom) return true;
      double buffer=p.family==P3_FLAG ? 0 : .25*p.atr;
      if(p.direction>0 ? b.close<bottom-buffer : b.close>top+buffer) return true;
      return Publish(p);
   }
   bool Update(A1Pattern &p,const MqlRates &b,bool swing)
   {
      p.age=index-p.detected;
      if(p.state==DEVELOPING)
      {
         if(abandoned || p.direction*(b.close-p.extreme)<-.25*p.atr) { p.state=INVALIDATED; abandoned=true; }
         else if(swing) return true;
         else if(index-p.first>40) { p.state=EXPIRED; abandoned=true; }
         else return true;
      }
      else if(p.family==P5_CANDLE) p.state=EXPIRED;
      else
      {
         double top=p.upper.At(index),bottom=p.lower.At(index);
         double boundary=p.direction>0 ? top : bottom;
         int ttl=p.family==P6_INSIDE ? 3600/period : 12;
         bool wrong=p.direction>0 ? b.close<bottom-.25*p.atr : b.close>top+.25*p.atr;
         if(p.family==P3_FLAG)
            wrong=p.direction>0 ? b.low<p.limit || b.close<bottom : b.high>p.limit || b.close>top;
         if(p.family==P6_INSIDE) wrong=false;
         if(top<=bottom || wrong) p.state=INVALIDATED;
         else if(p.state==BROKEN_OUT)
         {
            if(p.age<=ttl && !p.retest && b.low<=boundary && b.high>=boundary)
            {
               p.retest=end; p.changed=end;
               if(!Emit(p)) return false;
            }
            if(p.age<ttl) return true;
            p.state=EXPIRED;
         }
         else
         {
            bool broke=p.direction>0 ? b.close>top+.10*p.atr : b.close<bottom-.10*p.atr;
            if(p.family==P6_INSIDE)
            {
               broke=b.close>top || b.close<bottom;
               if(broke) p.direction=b.close>top ? 1 : -1;
            }
            if(broke) { p.state=BROKEN_OUT; p.breakout=end; }
            else if(p.age>=ttl) p.state=EXPIRED;
            else return true;
         }
      }
      p.changed=end;
      return Emit(p);
   }
   bool Develop(const MqlRates &b,double atr)
   {
      if(!options.doubles || abandoned || tested || count<2) return true;
      A1Swing a=swings[count-2],middle=swings[count-1];
      int d=a.high ? -1 : 1;
      if(index-a.index<4 || index-a.index>40 || d*(middle.price-a.price)<atr ||
         b.low>a.price+.5*atr || b.high<a.price-.5*atr || d*(b.close-a.price)<-.25*atr) return true;
      A1Pattern p={};
      p.family=P1_DOUBLE; p.firstTurn=a.extreme_open; p.direction=d; p.first=a.index; p.last=index;
      p.atr=atr; p.extreme=a.price; p.refs=A1SwingKey(a)+"/"+A1SwingKey(middle);
      p.upper.price=d>0 ? middle.price : a.price;
      p.lower.price=d>0 ? a.price : middle.price;
      if(!Publish(p,true)) return false;
      tested=true; testATR=atr; testID=p.id;
      return true;
   }
   bool Detect(const A1Swing &s,double atr,const MqlRates &b)
   {
      // Each append introduces a unique final confirmed swing. Old sequences are never rescanned.
      if(count==18)
      {
         for(int j=1;j<count;j++) swings[j-1]=swings[j];
         count--;
      }
      swings[count++]=s;
      A1Pattern p;
      bool qualifies=options.doubles && !abandoned && count>=3 &&
                     A1Double(swings[count-3],swings[count-2],s,tested ? testATR : atr,p);
      if(tested && !abandoned)
      {
         for(int j=ArraySize(live)-1;j>=0;j--)
         {
            if(live[j].id!=testID) continue;
            if(!qualifies)
            {
               live[j].state=INVALIDATED; live[j].changed=end;
               if(!Emit(live[j])) return false;
            }
            ArrayRemove(live,j,1);
            break;
         }
      }
      if(qualifies)
      {
         p.parent=testID;
         if(!Publish(p)) return false;
      }
      tested=false; abandoned=false; testID="";
      if(options.doubles && count>=2)
      {
         A1Swing first=swings[count-2];
         abandoned=(first.high ? -1 : 1)*(b.close-first.price)<-.25*atr;
      }
      bool triangle=A1Channel(swings,count,atr,P2_TRIANGLE,p);
      if(options.triangles && triangle && !PublishChannel(p,b)) return false;
      if(!triangle && options.wedges && A1Channel(swings,count,atr,P4_WEDGE,p) &&
         !PublishChannel(p,b)) return false;
      if(options.flags)
      {
         if(count<5) flags[NOT_ENOUGH_SWINGS]++;
         for(int j=count-5;j>=0;j--)
         {
            A1Swing pole=swings[j+1];
            if(index-pole.index>15)
            {
               flags[A1FlagCheck(swings,j,count,index,atr,0,p)]++;
               break;
            }
            double pullback=pole.price;
            for(int k=pole.index+1;k<=index;k++)
               pullback=pole.high ? MathMin(pullback,history[k%16].low) : MathMax(pullback,history[k%16].high);
            A1FlagResult result=A1FlagCheck(swings,j,count,index,atr,pullback,p);
            if(result==FLAG_OK)
            {
               int before=ArraySize(live);
               if(!PublishChannel(p,b)) return false;
               if(before==ArraySize(live)) result=OTHER;
            }
            flags[result]++;
         }
      }
      return true;
   }
public:
   long flags[10];
   void Init(string symbol,int seconds,const A1PatternOptions &settings)
   {
      ArrayInitialize(flags,0);
      prefix=symbol+"/"+IntegerToString(seconds)+"/";
      period=seconds; options=settings; count=0; index=-1; end=0;
      tested=false; abandoned=false; testID=""; ZeroMemory(previous); ArrayFree(live); ArrayFree(events);
   }
   bool Advance(const MqlRates &b,const A1FrameView &v)
   {
      if(v.closed!=b.time+period || b.time<end || v.bars!=index+2) return false;
      if(v.confirmed && (v.event.confirmed!=v.closed || v.event.extreme_open>=v.closed ||
         v.event.index<0 || v.event.index>=v.bars || (count>0 &&
         (swings[count-1].high==v.event.high || swings[count-1].index>v.event.index ||
          swings[count-1].confirmed>=v.event.confirmed)))) return false;
      ArrayResize(events,0);
      end=v.closed; index++; history[index%16]=b;
      if(options.doubles && count>=2 && A1Measured(v.atr) && v.atr>0)
      {
         A1Swing a=swings[count-2];
         if((a.high ? -1 : 1)*(b.close-a.price)<-.25*(tested ? testATR : v.atr)) abandoned=true;
      }
      for(int i=ArraySize(live)-1;i>=0;i--)
      {
         if(!Update(live[i],b,v.confirmed)) return false;
         if(live[i].state==EXPIRED || live[i].state==INVALIDATED) ArrayRemove(live,i,1);
      }
      if(A1Measured(v.atr) && v.atr>0)
      {
         if(v.confirmed)
         {
            if(!Detect(v.event,v.atr,b)) return false;
         }
         else if(!Develop(b,v.atr)) return false;
      }
      A1Pattern p;
      if(options.candles)
         for(int d=-1;d<=1;d+=2)
            if(A1Candle(b,previous,v.atr,d,p))
            {
               p.first=index; p.last=index;
               if(!Publish(p)) return false;
            }
      if(options.inside && previous.time>0 && b.high<previous.high && b.low>previous.low)
      {
         ZeroMemory(p);
         p.family=P6_INSIDE; p.atr=v.atr; p.first=index-1; p.last=index;
         p.upper.price=previous.high; p.lower.price=previous.low;
         p.refs=IntegerToString(previous.time)+"/"+IntegerToString(b.time);
         if(!Publish(p)) return false;
      }
      previous=b;
      return true;
   }
   int Count() const { return ArraySize(live); }
   int EventCount() const { return ArraySize(events); }
   A1Pattern Event(int i) const { return events[i]; }
   A1Pattern Current(int i) const { return live[i]; }
   bool Append(A1Pattern &out[]) const
   {
      int n=ArraySize(out);
      if(ArrayResize(out,n+Count())!=n+Count()) return false;
      for(int i=0;i<Count();i++) out[n+i]=live[i];
      return true;
   }
};

void A1Describe(const A1Pattern &p,const A1Pattern &all[],const A1Level &levels[],
                const A1FrameView &h4,const A1FrameView &h1,double m15atr,double tolerance,A1Confluence &out)
{
   ZeroMemory(out);
   out.pattern=p; out.h4=h4; out.h1=h1; out.distance=EMPTY_VALUE;
   int i=p.detected+p.age;
   out.boundary=p.direction>0 ? p.upper.At(i) : p.lower.At(i);
   for(int j=0;j<ArraySize(all);j++)
      if(p.direction*all[j].direction<0) out.opposing+=all[j].id+"|";
   for(int j=0;j<ArraySize(levels);j++)
   {
      A1Level z=levels[j];
      double extreme=p.family==P6_INSIDE ? (p.direction>0 ? p.lower.price : p.upper.price) : p.extreme;
      double a=MathMax(0,MathMax(z.lower-extreme,extreme-z.upper));
      double b=MathMax(0,MathMax(z.lower-out.boundary,out.boundary-z.upper));
      double distance=MathMin(a,b);
      if(distance>out.distance || (distance==out.distance && StringCompare(z.id,out.zone)>=0)) continue;
      out.zone=z.id; out.distance=distance; out.extreme_hit=a==0; out.boundary_hit=b==0;
   }
   out.near_zone=out.zone!="" && A1Measured(m15atr) && m15atr>0 && out.distance<=tolerance*m15atr;
}
#endif
