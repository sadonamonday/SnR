#ifndef SNR_A1_PATTERN_GEOMETRY
#define SNR_A1_PATTERN_GEOMETRY
#include "Levels.mqh"

enum A1Family { P1_DOUBLE, P2_TRIANGLE, P3_FLAG, P4_WEDGE, P5_CANDLE, P6_INSIDE };
enum A1PatternState { DEVELOPING, CONFIRMED, BROKEN_OUT, INVALIDATED, EXPIRED };
struct A1PatternOptions
{
   bool doubles,triangles,flags,wedges,candles,inside;
   double proximity;
};
struct A1Line
{
   double price,slope;
   int anchor;
   double At(int i) const { return price+slope*(i-anchor); }
};
struct A1Pattern
{
   string id,refs,parent;
   A1Family family;
   A1PatternState state;
   int direction,first,last,detected,age;
   int seconds;
   datetime firstTurn,candleClose;
   double candleHigh,candleLow;
   datetime known,confirmed,breakout,retest,changed;
   double atr,extreme,limit;
   A1Line upper,lower;
   bool pin,engulf,big_shadow;
};
string A1SwingKey(const A1Swing &s)
{
   return (s.high ? "H" : "L")+IntegerToString(s.extreme_open)+"@"+IntegerToString(s.confirmed);
}
bool A1Double(const A1Swing &a,const A1Swing &b,const A1Swing &c,double atr,A1Pattern &p)
{
   if(a.high==b.high || a.high!=c.high || c.index-a.index<4 || c.index-a.index>40 ||
      MathAbs(a.price-c.price)>.5*atr) return false;
   int d=a.high ? -1 : 1;
   if(d*(b.price-a.price)<atr || d*(b.price-c.price)<atr) return false;
   ZeroMemory(p);
   p.family=P1_DOUBLE; p.direction=d; p.atr=atr; p.first=a.index; p.last=c.index;
   p.extreme=d>0 ? MathMin(a.price,c.price) : MathMax(a.price,c.price);
   p.upper.price=d>0 ? b.price : p.extreme;
   p.lower.price=d>0 ? p.extreme : b.price;
   p.refs=A1SwingKey(a)+"/"+A1SwingKey(b)+"/"+A1SwingKey(c);
   return true;
}

// Fit in originating bar indices. Two observations give the exact connecting line.
bool A1Fit(const A1Swing &s[],int start,int n,bool high,A1Line &line)
{
   double x=0,y=0,xy=0,xx=0;
   int count=0;
   for(int j=start;j<n;j++)
   {
      if(s[j].high!=high) continue;
      if(count==0) { line.anchor=s[j].index; line.price=s[j].price; }
      double dx=s[j].index-line.anchor,dy=s[j].price-line.price;
      x+=dx; y+=dy; xx+=dx*dx; xy+=dx*dy; count++;
   }
   double denom=count*xx-x*x;
   if(count<2 || denom<=0) return false;
   line.slope=(count*xy-x*y)/denom;
   line.price+=(y-line.slope*x)/count;
   return true;
}
bool A1Channel(const A1Swing &s[],int n,double atr,A1Family family,A1Pattern &p)
{
   int start=n-4;
   if(start<0) return false;
   int span=s[n-1].index-s[start].index;
   if(span<6 || span>40) return false;
   ZeroMemory(p);
   p.family=family; p.first=s[start].index; p.last=s[n-1].index; p.atr=atr;
   if(!A1Fit(s,start,n,true,p.upper) || !A1Fit(s,start,n,false,p.lower)) return false;
   int h=s[start].high ? start : start+1,l=s[start].high ? start+1 : start;
   double dh=s[h+2].price-s[h].price,dl=s[l+2].price-s[l].price;
   if(family==P2_TRIANGLE)
   {
      if(MathAbs(dh)<=.30*atr && dl>=.25*atr)
      {
         p.direction=1; p.upper.slope=0; p.upper.price=(s[h].price+s[h+2].price)/2;
      }
      else if(MathAbs(dl)<=.30*atr && dh<=-.25*atr)
      {
         p.direction=-1; p.lower.slope=0; p.lower.price=(s[l].price+s[l+2].price)/2;
      }
      else return false;
   }
   else
   {
      if(p.lower.slope<=p.upper.slope) return false;
      if(p.upper.slope>0) p.direction=-1;
      else if(p.lower.slope<0) p.direction=1;
      else return false;
   }
   int left=s[start+1].index,right=s[n-2].index;
   double initial=p.upper.At(left)-p.lower.At(left),finalWidth=p.upper.At(right)-p.lower.At(right);
   if(right<=left || initial<=0 || finalWidth<=0 || finalWidth>.75*initial) return false;
   p.extreme=p.direction>0 ? s[l+2].price : s[h+2].price;
   for(int j=start;j<n;j++) p.refs+="/"+A1SwingKey(s[j]);
   return true;
}
enum A1FlagResult { NOT_ENOUGH_SWINGS, IMPULSE_SIZE, IMPULSE_DURATION, CONSOLIDATION_LENGTH,
                    PULLBACK_RANGE, SLOPE_DIRECTION, SLOPE_PARALLEL, WIDTH, OTHER, FLAG_OK };
A1FlagResult A1FlagCheck(const A1Swing &s[],int start,int n,int now,double atr,double pullback,A1Pattern &p)
{
   if(n-start<5) return NOT_ENOUGH_SWINGS;
   A1Swing a=s[start],b=s[start+1];
   int d=a.high ? -1 : 1;
   double impulse=d*(b.price-a.price);
   int duration=b.index-a.index,consolidation=now-b.index;
   if(duration<1 || duration>10) return IMPULSE_DURATION;
   if(impulse<2*atr) return IMPULSE_SIZE;
   if(consolidation<3 || consolidation>15) return CONSOLIDATION_LENGTH;
   if(d*(b.price-pullback)<.2*impulse || d*(b.price-pullback)>.5*impulse) return PULLBACK_RANGE;
   ZeroMemory(p);
   p.family=P3_FLAG; p.direction=d; p.first=a.index; p.last=s[n-1].index; p.atr=atr;
   if(!A1Fit(s,start+1,n,true,p.upper) || !A1Fit(s,start+1,n,false,p.lower)) return OTHER;
   if(d*p.upper.slope>=0 || d*p.lower.slope>=0) return SLOPE_DIRECTION;
   if(MathAbs(p.upper.slope-p.lower.slope)>.10*atr) return SLOPE_PARALLEL;
   if(p.upper.At(b.index)<=p.lower.At(b.index) || p.upper.At(now)<=p.lower.At(now)) return WIDTH;
   p.limit=(a.price+b.price)/2; p.extreme=pullback;
   for(int j=start;j<n;j++) p.refs+="/"+A1SwingKey(s[j]);
   return FLAG_OK;
}
bool A1Flag(const A1Swing &s[],int start,int n,int now,double atr,double pullback,A1Pattern &p)
{
   return A1FlagCheck(s,start,n,now,atr,pullback,p)==FLAG_OK;
}

bool A1Candle(const MqlRates &b,const MqlRates &prior,double atr,int direction,A1Pattern &p)
{
   double range=b.high-b.low;
   if(range<=0) return false;
   bool up=direction>0;
   double wick=up ? MathMin(b.open,b.close)-b.low : b.high-MathMax(b.open,b.close);
   ZeroMemory(p);
   p.family=P5_CANDLE; p.direction=direction; p.atr=atr;
   p.pin=A1Measured(atr) && atr>0 && 3*wick>=2*range && range>=.5*atr;
   bool directional=direction*(b.close-b.open)>0;
   if(prior.time>0 && directional)
   {
      p.engulf=direction*(prior.close-prior.open)<0 && direction*(b.open-prior.close)<=0 &&
               direction*(b.close-prior.open)>=0;
      p.big_shadow=b.high>prior.high && b.low<prior.low &&
                   3*(up ? b.high-b.close : b.close-b.low)<=range;
   }
   p.candleHigh=b.high; p.candleLow=b.low;
   p.upper.price=b.high; p.lower.price=b.low; p.extreme=up ? b.low : b.high;
   p.refs=IntegerToString(b.time);
   return p.pin || p.engulf || p.big_shadow;
}
#endif
