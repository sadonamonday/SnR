#property strict
#include <SnR/Sizing.mqh>
#include <SnR/SignalA0.mqh>
#include <SnR/TesterFeed.mqh>
#include <SnR/Admission.mqh>
void Check(string name,bool ok,int &f) { Print((ok?"PASS ":"FAIL ")+name); if(!ok) f++; }
void Terms(SnrSizingInput &p)
{
   ZeroMemory(p);
   p.buy=true;
   p.bid_points=110090; p.ask_points=110100; p.tick_points=1; p.stops_level_points=90;
   p.zone_low_points=110005; p.zone_high_points=110025; p.atr_points=10; p.point=0.00001;
   p.equity=10000; p.cash_per_price_unit_per_lot=300000; p.adverse_slippage_per_lot=10;
   p.commission_per_lot=10; p.minimum_commission=0;
   p.volume_unit=0.01; p.min_units=1; p.max_units=100; p.step_units=1;
   p.free_margin=1000; p.margin_per_lot=1000;
}

int OnStart()
{
 int f=0; SnrSizingInput p; Terms(p); SnrSizedTrade a,b;
 Check("baseline bracket and risk unchanged",SnrSizePlan(p,a) && SnrSizePlan(p,b,2,.1,.5) &&
 a.stop_points==110000 && b.stop_points==a.stop_points && b.target_points==110300 && b.volume_units==15 && b.planned_loss==48,f);
 Check("research reward target",SnrSizePlan(p,b,3,.1,.5) && b.target_points==110400 && b.planned_loss==a.planned_loss,f);
 Check("spread stricter rejects",!SnrSizePlan(p,b,2,.09,.5) && b.reason=="SPREAD_LIMIT",f);
 p.bid_points--; p.stops_level_points=0;
 Check("spread relaxed accepts with same cap",SnrSizePlan(p,b,2,.11,.5) && b.planned_loss<=.005*p.equity,f);
 Terms(p); p.stops_level_points=0;
 Check("ATR buffer changes stop and resizes",SnrSizePlan(p,b,2,.2,.1) && b.stop_points==110004 && b.planned_loss<=.005*p.equity,f);
 Check("invalid reward rejected",!SnrSizePlan(p,b,0,.1,.5),f);
 Check("negative spread rejected",!SnrSizePlan(p,b,2,-.1,.5),f);
 Check("negative buffer rejected",!SnrSizePlan(p,b,2,.1,-.5),f);
 long target;
 Check("actual fill buy reward",SnrTargetPoints(true,110105,110000,1,target,3) && target==110420,f);
 Check("actual fill sell reward",SnrTargetPoints(false,110000,110100,1,target,3) && target==109700,f);
 SnrTrend direction;
 Check("strict default aligned",SnrAlignedDirection(SNR_TREND_BULL,SNR_TREND_BULL,SNR_ALIGN_STRICT,direction) && direction==SNR_TREND_BULL,f);
 Check("strict mismatch rejected",!SnrAlignedDirection(SNR_TREND_BEAR,SNR_TREND_BULL,SNR_ALIGN_STRICT,direction),f);
 Check("H1 only",SnrAlignedDirection(SNR_TREND_BEAR,SNR_TREND_BULL,SNR_ALIGN_H1_ONLY,direction) && direction==SNR_TREND_BULL,f);
 Check("H4 only",SnrAlignedDirection(SNR_TREND_BEAR,SNR_TREND_BULL,SNR_ALIGN_H4_ONLY,direction) && direction==SNR_TREND_BEAR,f);
 CSnrTesterFeed feed;
 Check("feed defaults retained",feed.entry_cutoff_minutes==960 && feed.analytics.alignment==SNR_ALIGN_STRICT,f);
 SnrOffsetInterval ny[1],uk[1];
 ny[0].from_utc=D'2024.01.01'; ny[0].until_utc=D'2025.01.01'; ny[0].offset_seconds=-14400;
 uk[0]=ny[0]; uk[0].offset_seconds=0;
 datetime date=D'2024.03.11';
 SnrSessionDay day={}; day.symbol="EURUSD"; day.ny_date=date; day.broker_close_utc=date+21*3600;
 SnrBrokerWindow w[1]; w[0].open_utc=date+4*3600; w[0].close_utc=day.broker_close_utc;
 SnrSessionResult s;
 Check("baseline 16 NY cutoff",SnrSessionAt("EURUSD",date+20*3600,day,uk,ny,w,s) && !s.eligible && s.cutoff_utc==date+20*3600,f);
 Check("earlier research cutoff",SnrSessionAt("EURUSD",date+19*3600,day,uk,ny,w,s,900) && !s.eligible,f);
 Check("later cutoff within NY window",SnrSessionAt("EURUSD",date+20*3600,day,uk,ny,w,s,990) && s.eligible && s.flatten_utc==date+20*3600+2700,f);
 Check("cutoff never delays EOD",SnrSessionAt("EURUSD",date+20*3600+2700,day,uk,ny,w,s,1005) && !s.eligible,f);
 day.entry_cutoff_utc=date+19*3600;
 Check("broker cutoff retained",SnrSessionAt("EURUSD",date+19*3600,day,uk,ny,w,s,990) && !s.eligible,f);
 Check("unsafe cutoff rejected",!SnrSessionAt("EURUSD",date+20*3600,day,uk,ny,w,s,1006),f);
 SnrObservation rows[7]; ZeroMemory(rows); SnrAdmission decisions[]; CSnrAdmission admission;
 rows[0].candidate=true; rows[0].close_ms=100000; rows[0].now_ms=100000; rows[0].tick_ms=100000;
 rows[0].new_tick=true; rows[0].continuity=true; rows[0].close_session_ok=true; rows[0].send_session_ok=true;
 Check("equal close quote still rejected and consumed",admission.Seal(rows,5000,999,decisions) && ArraySize(decisions)==1 && decisions[0].reason=="QUOTE_ORDER_UNKNOWN" && admission.Watermark(0)==100000,f);
 PrintFormat("Research fixture failures: %d",f); return f;
}
