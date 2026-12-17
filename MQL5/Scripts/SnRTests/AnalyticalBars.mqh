#ifndef SNR_ANALYTICAL_FIXTURE_BARS
#define SNR_ANALYTICAL_FIXTURE_BARS
MqlRates Bar(const int i,const bool changed)
{
   MqlRates bar={};
   bar.time=D'2024.01.01'+900*i;
   bar.close=105+i*0.0001;
   if(changed) bar.close+=20;
   bar.open=bar.close;
   bar.high=bar.close+(i%192==100 ? 6 : (i%32==4 ? 4 : 0.4));
   bar.low=bar.close-(i%192==20 ? 6 : (i%32==20 ? 4 : 0.4));
   return bar;
}
void Aggregate(MqlRates &out,const MqlRates &bar,const bool first)
{
   if(first) { out=bar; return; }
   out.high=MathMax(out.high,bar.high);
   out.low=MathMin(out.low,bar.low);
   out.close=bar.close;
}
#endif
