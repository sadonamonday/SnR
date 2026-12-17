#property strict
#include <SnR/Exploratory.mqh>
void Check(string name,bool ok,int &f) { Print((ok?"PASS ":"FAIL ")+name); if(!ok) f++; }
int OnStart()
{
   int f=0;
   Check("strict mode preserved",SnrProfileMode(false,false,true,false),f);
   Check("strict rejects provisional reference",!SnrCalendarReference("PROVISIONAL:fixture",false,true),f);
   Check("explicit exploratory tester accepted",SnrProfileMode(true,true,true,false) && SnrCalendarReference("PROVISIONAL:fixture",true,true),f);
   Check("live and demo charts rejected",!SnrProfileMode(true,true,false,false) && !SnrCalendarReference("PROVISIONAL:fixture",true,false),f);
   Check("optimisation rejected",!SnrProfileMode(true,true,true,true),f);
   Check("mode profile mismatch rejected",!SnrProfileMode(false,true,true,false) && !SnrProfileMode(true,false,true,false),f);
   Check("missing reference rejected",!SnrCalendarReference("",true,true),f);
   Check("strict evidence reference retained",SnrCalendarReference("dated-source",false,true),f);
   PrintFormat("Exploratory fixture failures: %d",f); return f;
}
