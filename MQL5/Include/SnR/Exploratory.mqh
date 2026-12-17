#ifndef SNR_EXPLORATORY_MQH
#define SNR_EXPLORATORY_MQH
bool SnrCalendarReference(const string reference,const bool exploratory,const bool tester)
{
   if(reference=="") return false;
   if(StringFind(reference,"PROVISIONAL:")==0) return exploratory && tester;
   return true;
}
bool SnrProfileMode(const bool exploratory,const bool marked,const bool tester,const bool optimization)
{ return tester && !optimization && exploratory==marked; }
#endif
