# 03  Six joined trade records

Five DEV trades and one later calendar-year smoke trade, all 0.8 market reversals selected for different pairs and flat inventory at entry. These are not a sample of setup frequencies. Row numbers count the header as row 1. Signal joins use sid, deals use tid within run. Times in the bar table are UTC opens. Deal server_ms is a raw clock timestamp. Bars come from results/entry-edge-study/input/PAIR-SECONDS.txt, columns 1 and 3-6 per capture_bars.py lines 26-44. Last open plus duration no later than signal close. M15 equality is checked against signals.csv. H1 and H4 are independent archive joins, exact tester feed identity UNVERIFIED.

Tests below use the working rule in Setups.mqh 176-191. Positive clearance means the prior close and signal close are on the required side. A nonpositive signed tip gap is contact. A nonnegative penetration margin passes. Prior ATR is recovered by reversing Wilder's update on the logged ATR with archived true range. Cash per lot is implied by recorded risk divided by lots. This checks grid arithmetic, not the historical conversion quote. Flat equity assumes all cash changes are present in trades.csv. Broker margin, actual exchange legs, validation return details beyond the rows, locks before offer, exact receipt clock, competing incomplete setups and unlogged predicate values are UNVERIFIED. A blank field means unavailable or inapplicable, never assumed zero.

## EURUSD · 2023-01-30 09:00:00 UTC · DEAL_REASON_SL · ZAR -496.31

A1-00-DEV-001-1672531200-2023 · position 8

|Seconds|Row|UTC|O|H|L|C|
|---|---|---|---|---|---|---|
|14400|119|2023-01-30 02:00:00|1.0872600000|1.0878600000|1.0863400000|1.0868200000|
|3600|479|2023-01-30 08:00:00|1.0858700000|1.0888600000|1.0858700000|1.0880500000|
|900|1915|2023-01-30 08:30:00|1.0878000000|1.0887300000|1.0877900000|1.0886800000|
|900|1916|2023-01-30 08:45:00|1.0887000000|1.0888600000|1.0879700000|1.0880500000|


Zone [1.08883555539018, 1.09102444460982] v1 · BOUNCE · direction -1. M15 range 0.000890000 > 0, prior ATR 0.0007765455, prior clearance 0.000155555, tip gap -0.000024445, penetration margin 0.002552717, close clearance 0.000785555, tail/range 0.089888 <= 0.35. H1 REG_RANGE with ADX 19.2577847168138 and slope -0.0156911261943987. H4 has no directional veto. Pattern gate off. Session LONDON, 765 minutes to flatten. Warmup and arbitration pass inferred from ADMITTED. Spread ratio 0.047337278106554 <= 0.10.

Raw stop 1.0914167693 before grid rounding. Fill 1.08804, SL 1.09142, TP 1.08128. Reconstructed equity 99519.56 x 0.005 = 497.59780 ZAR. Divide by 5835.230000 ZAR/lot = 0.0852748 lots. Logged 0.085 lots risk 495.99455. Next 0.001 step would risk 501.82978. Exit price appears in DEAL_ENTRY_OUT below.

**signals.csv** 782

|Field|782|
|---|---|
|sid|EURUSD/REVERSAL/EURUSD/L1/PERIOD_H4/1674770400/H/1675069200|
|utc|1675069200|
|pair|EURUSD|
|dir|-1|
|setup|REVERSAL|
|sub|BOUNCE|
|session|LONDON|
|left_min|765|
|h4_s|A1_BEARISH|
|h4_ema|-0.0369649877755972|
|h4_regdir|A1_BEARISH|
|h1_s|A1_BULLISH|
|h1_ema|-0.0156911261943987|
|h1_regdir|A1_BULLISH|
|reg|REG_RANGE|
|adx|19.2577847168138|
|atr_ratio|0.947797635391181|
|atr15|0.000784649421967651|
|src|L1_SWING|
|tf|PERIOD_H4|
|lineage|EURUSD/L1/PERIOD_H4/1674770400/H|
|ver|1|
|lo|1.08883555539018|
|hi|1.09102444460982|
|age|4|
|bounces|1|
|visits|1|
|compression|1.87341772151896|
|opp|0.00576989772948266|
|o|1.0887|
|h|1.08886|
|l|1.08797|
|c|1.08805|
|mask|59|
|aligned|0|
|dev|0|
|conf|59|
|mode|A1_MARKET_CONFIRMATION|
|entry|1.08804|
|inv|1.09102444460982|
|sl|1.09142|
|tp|1.08128|
|spread|0.00016000000000016|
|ratio|0.047337278106554|
|outcome|ADMITTED|
|reason|MARKET|
|suppressed||
|order|8|


**trades.csv** 5

|Field|5|
|---|---|
|sid|EURUSD/REVERSAL/EURUSD/L1/PERIOD_H4/1674770400/H/1675069200|
|tid|8|
|order|8|
|pair|EURUSD|
|dir|-1|
|setup|REVERSAL|
|sub|BOUNCE|
|in_ms|1675069200095|
|out_ms|1675073233293|
|session|LONDON|
|reg|REG_RANGE|
|mask|59|
|aligned|0|
|dev|0|
|conf|59|
|src|L1_SWING|
|lineage|EURUSD/L1/PERIOD_H4/1674770400/H|
|age|4|
|bounces|1|
|fill|1.08804|
|sl|1.09142|
|tp|1.08128|
|lots|0.085|
|risk|495.99455|
|pr|0.00337999999999994|
|spread|0.00016000000000016|
|rr|2|
|gross|-496.31|
|commission|0|
|swap|0|
|net|-496.31|
|r|-1.00063599489148|
|mfe|0.0917159763313722|
|mae|0.994082840236648|
|t05||
|t1||
|t15||
|t2||
|t3||
|part_net|0|
|part_lots|0|
|exit|DEAL_REASON_SL|
|hold_s|4033.198|
|left_min|765|
|model|M0_FIXED|
|target|A1_TARGET_FIXED_R|
|trail|0|
|cut_min|719|
|fill_spread|0.00016000000000016|


**management.csv** 15, 16, 19

|Field|15|16|19|
|---|---|---|---|
|sid|EURUSD/REVERSAL/EURUSD/L1/PERIOD_H4/1674770400/H/1675069200|EURUSD/REVERSAL/EURUSD/L1/PERIOD_H4/1674770400/H/1675069200|EURUSD/REVERSAL/EURUSD/L1/PERIOD_H4/1674770400/H/1675069200|
|tid||8|8|
|utc|1675069200|1675069200|1675073233|
|event|ENTRY_REQUEST|FILL|FINAL_EXIT|
|old||||
|new|1.08804|1.08804||
|lots|0.085|0.085|0.085|
|reason|ACCEPTED|DEAL|DEAL_REASON_SL|
|code|10009|0|0|
|order|8|8|10|


**deals.csv** 8, 10

|Field|8|10|
|---|---|---|
|deal|8|10|
|tid|8|8|
|order|8|10|
|symbol|EURUSD|EURUSD|
|side|-1|1|
|leg|DEAL_ENTRY_IN|DEAL_ENTRY_OUT|
|lots|0.085|0.085|
|price|1.08804|1.09142|
|gross|0|-496.31|
|commission|0|0|
|swap|0|0|
|server_ms|1675076400095|1675080433293|

## USDJPY · 2023-01-31 08:15:00 UTC · DEAL_REASON_SL · ZAR -498.44

A1-00-DEV-001-1672531200-2023 · position 14

|Seconds|Row|UTC|O|H|L|C|
|---|---|---|---|---|---|---|
|14400|125|2023-01-31 02:00:00|130.1240000000|130.3990000000|130.0550000000|130.1790000000|
|3600|502|2023-01-31 07:00:00|130.2440000000|130.3040000000|130.0360000000|130.1410000000|
|900|2008|2023-01-31 07:45:00|130.2430000000|130.2430000000|130.0360000000|130.1410000000|
|900|2009|2023-01-31 08:00:00|130.1420000000|130.2490000000|130.0660000000|130.2400000000|


Zone [129.995347591682, 130.114652408318] v1 · BOUNCE · direction 1. M15 range 0.183000000 > 0, prior ATR 0.1011267505, prior clearance 0.026347592, tip gap -0.048652408, penetration margin 0.121215784, close clearance 0.125347592, tail/range 0.049180 <= 0.35. H1 REG_RANGE with ADX 14.1488832744106 and slope -0.00386725652181349. H4 has no directional veto. Pattern gate off. Session LONDON, 810 minutes to flatten. Warmup and arbitration pass inferred from ADMITTED. Spread ratio 0.0479233226836643 <= 0.10.

Raw stop 129.9418601718 before grid rounding. Fill 130.254, SL 129.941, TP 130.88. Reconstructed equity 98831.60 x 0.005 = 494.15800 ZAR. Divide by 4197.960000 ZAR/lot = 0.1177138 lots. Logged 0.117 lots risk 491.16132. Next 0.001 step would risk 495.35928. Exit price appears in DEAL_ENTRY_OUT below.

**signals.csv** 850

|Field|850|
|---|---|
|sid|USDJPY/REVERSAL/USDJPY/L1/PERIOD_H1/1675130400/L/1675152900|
|utc|1675152900|
|pair|USDJPY|
|dir|1|
|setup|REVERSAL|
|sub|BOUNCE|
|session|LONDON|
|left_min|810|
|h4_s|A1_BEARISH|
|h4_ema|0.0566365186942424|
|h4_regdir|A1_BULLISH|
|h1_s|A1_BULLISH|
|h1_ema|-0.00386725652181349|
|h1_regdir|A1_BEARISH|
|reg|REG_RANGE|
|adx|14.1488832744106|
|atr_ratio|0.861676637959477|
|atr15|0.106974839793324|
|src|L1_SWING|
|tf|PERIOD_H1|
|lineage|USDJPY/L1/PERIOD_H1/1675130400/L|
|ver|1|
|lo|129.995347591682|
|hi|130.114652408318|
|age|3|
|bounces|1|
|visits|1|
|compression|1.09565217391319|
|opp|0.549128813843879|
|o|130.142|
|h|130.249|
|l|130.066|
|c|130.24|
|mask|1|
|aligned|1|
|dev|0|
|conf|1|
|mode|A1_MARKET_CONFIRMATION|
|entry|130.254|
|inv|129.995347591682|
|sl|129.941|
|tp|130.88|
|spread|0.0149999999999864|
|ratio|0.0479233226836643|
|outcome|ADMITTED|
|reason|MARKET|
|suppressed||
|order|14|


**trades.csv** 8

|Field|8|
|---|---|
|sid|USDJPY/REVERSAL/USDJPY/L1/PERIOD_H1/1675130400/L/1675152900|
|tid|14|
|order|14|
|pair|USDJPY|
|dir|1|
|setup|REVERSAL|
|sub|BOUNCE|
|in_ms|1675152900159|
|out_ms|1675171808055|
|session|LONDON|
|reg|REG_RANGE|
|mask|1|
|aligned|1|
|dev|0|
|conf|1|
|src|L1_SWING|
|lineage|USDJPY/L1/PERIOD_H1/1675130400/L|
|age|3|
|bounces|1|
|fill|130.254|
|sl|129.941|
|tp|130.88|
|lots|0.117|
|risk|491.16132|
|pr|0.312999999999988|
|spread|0.0149999999999864|
|rr|2|
|gross|-498.44|
|commission|0|
|swap|0|
|net|-498.44|
|r|-1.01481932657075|
|mfe|0.7507987220448|
|mae|0.93610223642169|
|t05|2820.089|
|t1||
|t15||
|t2||
|t3||
|part_net|0|
|part_lots|0|
|exit|DEAL_REASON_SL|
|hold_s|18907.896|
|left_min|810|
|model|M0_FIXED|
|target|A1_TARGET_FIXED_R|
|trail|0|
|cut_min|764|
|fill_spread||


**management.csv** 26, 27, 30

|Field|26|27|30|
|---|---|---|---|
|sid|USDJPY/REVERSAL/USDJPY/L1/PERIOD_H1/1675130400/L/1675152900|USDJPY/REVERSAL/USDJPY/L1/PERIOD_H1/1675130400/L/1675152900|USDJPY/REVERSAL/USDJPY/L1/PERIOD_H1/1675130400/L/1675152900|
|tid||14|14|
|utc|1675152900|1675152900|1675171808|
|event|ENTRY_REQUEST|FILL|FINAL_EXIT|
|old||||
|new|130.254|130.254||
|lots|0.117|0.117|0.117|
|reason|ACCEPTED|DEAL|DEAL_REASON_SL|
|code|10009|0|0|
|order|14|14|16|


**deals.csv** 14, 16

|Field|14|16|
|---|---|---|
|deal|14|16|
|tid|14|14|
|order|14|16|
|symbol|USDJPY|USDJPY|
|side|1|-1|
|leg|DEAL_ENTRY_IN|DEAL_ENTRY_OUT|
|lots|0.117|0.117|
|price|130.254|129.937|
|gross|0|-498.44|
|commission|0|0|
|swap|0|0|
|server_ms|1675160100159|1675179008055|

## NZDUSD · 2023-02-01 19:15:00 UTC · EOD · ZAR 780.02

A1-00-DEV-001-1672531200-2023 · position 18

|Seconds|Row|UTC|O|H|L|C|
|---|---|---|---|---|---|---|
|14400|134|2023-02-01 14:00:00|0.6452100000|0.6455200000|0.6427400000|0.6433600000|
|3600|537|2023-02-01 18:00:00|0.6433700000|0.6445000000|0.6429700000|0.6434900000|
|900|2147|2023-02-01 18:45:00|0.6436900000|0.6437300000|0.6429700000|0.6434900000|
|900|2148|2023-02-01 19:00:00|0.6434900000|0.6443800000|0.6417300000|0.6437300000|


Zone [0.640751207198349, 0.642044620979208] v2 · BOUNCE · direction 1. M15 range 0.002650000 > 0, prior ATR 0.0007087048, prior clearance 0.001445379, tip gap -0.000314621, penetration margin 0.001333145, close clearance 0.001685379, tail/range 0.245283 <= 0.35. H1 REG_RANGE with ADX 14.8816208348275 and slope -0.049019310830868. H4 has no directional veto. Pattern gate off. Session NY, 150 minutes to flatten. Warmup and arbitration pass inferred from ADMITTED. Spread ratio 0.0911528150134064 <= 0.10.

Raw stop 0.6403275228 before grid rounding. Fill 0.64405, SL 0.64032, TP 0.65151. Reconstructed equity 98424.33 x 0.005 = 492.12165 ZAR. Divide by 6407.540000 ZAR/lot = 0.0768035 lots. Logged 0.076 lots risk 486.97304. Next 0.001 step would risk 493.38058. Exit price appears in DEAL_ENTRY_OUT below.

**signals.csv** 916

|Field|916|
|---|---|
|sid|NZDUSD/REVERSAL/NZDUSD/L1/PERIOD_H1/1675159200/L/1675278900|
|utc|1675278900|
|pair|NZDUSD|
|dir|1|
|setup|REVERSAL|
|sub|BOUNCE|
|session|NY|
|left_min|150|
|h4_s|A1_NEUTRAL|
|h4_ema|-0.0723002538803062|
|h4_regdir|A1_BEARISH|
|h1_s|A1_NEUTRAL|
|h1_ema|-0.049019310830868|
|h1_regdir|A1_BULLISH|
|reg|REG_RANGE|
|adx|14.8816208348275|
|atr_ratio|0.93746175951354|
|atr15|0.000847368760773627|
|src|L1_SWING|
|tf|PERIOD_H1|
|lineage|NZDUSD/L1/PERIOD_H1/1675159200/L|
|ver|2|
|lo|0.640751207198349|
|hi|0.642044620979208|
|age|15|
|bounces|0|
|visits|0|
|compression|1.27114967462035|
|opp|0.00440208591122138|
|o|0.64349|
|h|0.64438|
|l|0.64173|
|c|0.64373|
|mask|57|
|aligned|16|
|dev|0|
|conf|57|
|mode|A1_MARKET_CONFIRMATION|
|entry|0.64405|
|inv|0.640751207198349|
|sl|0.64032|
|tp|0.65151|
|spread|0.000340000000000007|
|ratio|0.0911528150134064|
|outcome|ADMITTED|
|reason|MARKET|
|suppressed|NZDUSD/REVERSAL/NZDUSD/L1/PERIOD_H4/1675159200/L/1675278900\||
|order|18|


**trades.csv** 10

|Field|10|
|---|---|
|sid|NZDUSD/REVERSAL/NZDUSD/L1/PERIOD_H1/1675159200/L/1675278900|
|tid|18|
|order|18|
|pair|NZDUSD|
|dir|1|
|setup|REVERSAL|
|sub|BOUNCE|
|in_ms|1675278900195|
|out_ms|1675287900000|
|session|NY|
|reg|REG_RANGE|
|mask|57|
|aligned|16|
|dev|0|
|conf|57|
|src|L1_SWING|
|lineage|NZDUSD/L1/PERIOD_H1/1675159200/L|
|age|15|
|bounces|0|
|fill|0.64405|
|sl|0.64032|
|tp|0.65151|
|lots|0.076|
|risk|486.97304|
|pr|0.00373000000000001|
|spread|0.000340000000000007|
|rr|2|
|gross|780.02|
|commission|0|
|swap|0|
|net|780.02|
|r|1.60177245130449|
|mfe|1.70777479892761|
|mae|0.65683646112602|
|t05|1502.574|
|t1|1711.703|
|t15|3143.516|
|t2||
|t3||
|part_net|0|
|part_lots|0|
|exit|EOD|
|hold_s|8999.805|
|left_min|150|
|model|M0_FIXED|
|target|A1_TARGET_FIXED_R|
|trail|0|
|cut_min|104|
|fill_spread||


**management.csv** 34, 35, 36, 37, 38

|Field|34|35|36|37|38|
|---|---|---|---|---|---|
|sid|NZDUSD/REVERSAL/NZDUSD/L1/PERIOD_H1/1675159200/L/1675278900|NZDUSD/REVERSAL/NZDUSD/L1/PERIOD_H1/1675159200/L/1675278900|NZDUSD/REVERSAL/NZDUSD/L1/PERIOD_H1/1675159200/L/1675278900|NZDUSD/REVERSAL/NZDUSD/L1/PERIOD_H1/1675159200/L/1675278900|NZDUSD/REVERSAL/NZDUSD/L1/PERIOD_H1/1675159200/L/1675278900|
|tid||18|18|18|18|
|utc|1675278900|1675278900|1675287900|1675287900|1675287900|
|event|ENTRY_REQUEST|FILL|SAFETY|EXIT_REQUEST|FINAL_EXIT|
|old||||||
|new|0.64405|0.64405||||
|lots|0.076|0.076|0.076|0.076|0.076|
|reason|ACCEPTED|DEAL|EOD|EOD|EOD|
|code|10009|0|0|10009|0|
|order|18|18|18|19|19|


**deals.csv** 18, 19

|Field|18|19|
|---|---|---|
|deal|18|19|
|tid|18|18|
|order|18|19|
|symbol|NZDUSD|NZDUSD|
|side|1|-1|
|leg|DEAL_ENTRY_IN|DEAL_ENTRY_OUT|
|lots|0.076|0.076|
|price|0.64405|0.65007|
|gross|0|780.02|
|commission|0|0|
|swap|0|0|
|server_ms|1675286100195|1675295100000|

## USDCHF · 2023-02-07 10:00:00 UTC · DEAL_REASON_SL · ZAR -498.98

A1-00-DEV-001-1672531200-2023 · position 28

|Seconds|Row|UTC|O|H|L|C|
|---|---|---|---|---|---|---|
|14400|156|2023-02-07 06:00:00|0.9265100000|0.9288700000|0.9241500000|0.9260700000|
|3600|624|2023-02-07 09:00:00|0.9271800000|0.9271900000|0.9241500000|0.9260700000|
|900|2494|2023-02-07 09:30:00|0.9251300000|0.9256200000|0.9247900000|0.9248200000|
|900|2495|2023-02-07 09:45:00|0.9248300000|0.9261700000|0.9246500000|0.9260700000|


Zone [0.92230140027507, 0.92475859972493] v1 · BOUNCE · direction 1. M15 range 0.001520000 > 0, prior ATR 0.0008518650, prior clearance 0.000061400, tip gap -0.000108600, penetration margin 0.002774532, close clearance 0.001311400, tail/range 0.065789 <= 0.35. H1 REG_RANGE with ADX 19.8810541246029 and slope -0.0129171399038561. H4 has no directional veto. Pattern gate off. Session LONDON, 705 minutes to flatten. Warmup and arbitration pass inferred from ADMITTED. Spread ratio 0.0474040632054281 <= 0.10.

Raw stop 0.9218516058 before grid rounding. Fill 0.92628, SL 0.92185, TP 0.93514. Reconstructed equity 99999.59 x 0.005 = 499.99795 ZAR. Divide by 8471.420000 ZAR/lot = 0.0590217 lots. Logged 0.059 lots risk 499.81378. Next 0.001 step would risk 508.28520. Exit price appears in DEAL_ENTRY_OUT below.

**signals.csv** 1011

|Field|1011|
|---|---|
|sid|USDCHF/REVERSAL/USDCHF/L1/PERIOD_H4/1675663200/L/1675764000|
|utc|1675764000|
|pair|USDCHF|
|dir|1|
|setup|REVERSAL|
|sub|BOUNCE|
|session|LONDON|
|left_min|705|
|h4_s|A1_BULLISH|
|h4_ema|0.157109972175917|
|h4_regdir|A1_BULLISH|
|h1_s|A1_BULLISH|
|h1_ema|-0.0129171399038561|
|h1_regdir|A1_BEARISH|
|reg|REG_RANGE|
|adx|19.8810541246029|
|atr_ratio|0.942119699862381|
|atr15|0.000899588901207122|
|src|L1_SWING|
|tf|PERIOD_H4|
|lineage|USDCHF/L1/PERIOD_H4/1675663200/L|
|ver|1|
|lo|0.92230140027507|
|hi|0.92475859972493|
|age|3|
|bounces|1|
|visits|1|
|compression|1.23636363636361|
|opp|0.00451638360188067|
|o|0.92483|
|h|0.92617|
|l|0.92465|
|c|0.92607|
|mask|16|
|aligned|16|
|dev|0|
|conf|16|
|mode|A1_MARKET_CONFIRMATION|
|entry|0.92628|
|inv|0.92230140027507|
|sl|0.92185|
|tp|0.93514|
|spread|0.000210000000000043|
|ratio|0.0474040632054281|
|outcome|ADMITTED|
|reason|MARKET|
|suppressed||
|order|28|


**trades.csv** 15

|Field|15|
|---|---|
|sid|USDCHF/REVERSAL/USDCHF/L1/PERIOD_H4/1675663200/L/1675764000|
|tid|28|
|order|28|
|pair|USDCHF|
|dir|1|
|setup|REVERSAL|
|sub|BOUNCE|
|in_ms|1675764000276|
|out_ms|1675791923457|
|session|LONDON|
|reg|REG_RANGE|
|mask|16|
|aligned|16|
|dev|0|
|conf|16|
|src|L1_SWING|
|lineage|USDCHF/L1/PERIOD_H4/1675663200/L|
|age|3|
|bounces|1|
|fill|0.92628|
|sl|0.92185|
|tp|0.93514|
|lots|0.059|
|risk|499.81378|
|pr|0.00443000000000005|
|spread|0.000210000000000043|
|rr|2|
|gross|-498.98|
|commission|0|
|swap|0|
|net|-498.98|
|r|-0.998331818702558|
|mfe|0.22799097065459|
|mae|0.979683972911981|
|t05||
|t1||
|t15||
|t2||
|t3||
|part_net|0|
|part_lots|0|
|exit|DEAL_REASON_SL|
|hold_s|27923.181|
|left_min|705|
|model|M0_FIXED|
|target|A1_TARGET_FIXED_R|
|trail|0|
|cut_min|659|
|fill_spread||


**management.csv** 59, 60, 63

|Field|59|60|63|
|---|---|---|---|
|sid|USDCHF/REVERSAL/USDCHF/L1/PERIOD_H4/1675663200/L/1675764000|USDCHF/REVERSAL/USDCHF/L1/PERIOD_H4/1675663200/L/1675764000|USDCHF/REVERSAL/USDCHF/L1/PERIOD_H4/1675663200/L/1675764000|
|tid||28|28|
|utc|1675764000|1675764000|1675791923|
|event|ENTRY_REQUEST|FILL|FINAL_EXIT|
|old||||
|new|0.92628|0.92628||
|lots|0.059|0.059|0.059|
|reason|ACCEPTED|DEAL|DEAL_REASON_SL|
|code|10009|0|0|
|order|28|28|30|


**deals.csv** 28, 30

|Field|28|30|
|---|---|---|
|deal|28|30|
|tid|28|28|
|order|28|30|
|symbol|USDCHF|USDCHF|
|side|1|-1|
|leg|DEAL_ENTRY_IN|DEAL_ENTRY_OUT|
|lots|0.059|0.059|
|price|0.92628|0.92184|
|gross|0|-498.98|
|commission|0|0|
|swap|0|0|
|server_ms|1675771200276|1675799123457|

## USDCAD · 2023-03-14 10:00:00 UTC · DEAL_REASON_TP · ZAR 948.08

A1-00-DEV-001-1672531200-2023 · position 124

|Seconds|Row|UTC|O|H|L|C|
|---|---|---|---|---|---|---|
|14400|307|2023-03-14 06:00:00|1.3728500000|1.3749200000|1.3701500000|1.3734600000|
|3600|1225|2023-03-14 09:00:00|1.3723300000|1.3749200000|1.3723200000|1.3734600000|
|900|4899|2023-03-14 09:30:00|1.3742700000|1.3743500000|1.3734200000|1.3740200000|
|900|4900|2023-03-14 09:45:00|1.3740300000|1.3743000000|1.3733100000|1.3734600000|


Zone [1.37411241448956, 1.37540758551044] v1 · BOUNCE · direction -1. M15 range 0.000990000 > 0, prior ATR 0.0011905202, prior clearance 0.000092414, tip gap -0.000187586, penetration margin 0.001702846, close clearance 0.000652414, tail/range 0.151515 <= 0.35. H1 REG_RANGE with ADX 13.1218424272063 and slope -0.0468403365110707. H4 has no directional veto. Pattern gate off. Session LONDON, 645 minutes to flatten. Warmup and arbitration pass inferred from ADMITTED. Spread ratio 0.090909090909067 <= 0.10.

Raw stop 1.3759956842 before grid rounding. Fill 1.37347, SL 1.376, TP 1.36841. Reconstructed equity 92878.31 x 0.005 = 464.39155 ZAR. Divide by 3365.360000 ZAR/lot = 0.1379916 lots. Logged 0.137 lots risk 461.05432. Next 0.001 step would risk 464.41968. Exit price appears in DEAL_ENTRY_OUT below.

**signals.csv** 1865

|Field|1865|
|---|---|
|sid|USDCAD/REVERSAL/USDCAD/L1/PERIOD_H1/1678755600/H/1678788000|
|utc|1678788000|
|pair|USDCAD|
|dir|-1|
|setup|REVERSAL|
|sub|BOUNCE|
|session|LONDON|
|left_min|645|
|h4_s|A1_BEARISH|
|h4_ema|-0.0676591978585345|
|h4_regdir|A1_BEARISH|
|h1_s|A1_NEUTRAL|
|h1_ema|-0.0468403365110707|
|h1_regdir|A1_BULLISH|
|reg|REG_RANGE|
|adx|13.1218424272063|
|atr_ratio|0.813323795576564|
|atr15|0.00117619734748223|
|src|L1_SWING|
|tf|PERIOD_H1|
|lineage|USDCAD/L1/PERIOD_H1/1678755600/H|
|ver|1|
|lo|1.37411241448956|
|hi|1.37540758551044|
|age|1|
|bounces|1|
|visits|1|
|compression|0.900337837837788|
|opp|0.00713999999999992|
|o|1.37403|
|h|1.3743|
|l|1.37331|
|c|1.37346|
|mask|0|
|aligned|0|
|dev|0|
|conf|0|
|mode|A1_MARKET_CONFIRMATION|
|entry|1.37347|
|inv|1.37540758551044|
|sl|1.376|
|tp|1.36841|
|spread|0.000229999999999952|
|ratio|0.090909090909067|
|outcome|ADMITTED|
|reason|MARKET|
|suppressed||
|order|124|


**trades.csv** 63

|Field|63|
|---|---|
|sid|USDCAD/REVERSAL/USDCAD/L1/PERIOD_H1/1678755600/H/1678788000|
|tid|124|
|order|124|
|pair|USDCAD|
|dir|-1|
|setup|REVERSAL|
|sub|BOUNCE|
|in_ms|1678788000266|
|out_ms|1678797043856|
|session|LONDON|
|reg|REG_RANGE|
|mask|0|
|aligned|0|
|dev|0|
|conf|0|
|src|L1_SWING|
|lineage|USDCAD/L1/PERIOD_H1/1678755600/H|
|age|1|
|bounces|1|
|fill|1.37347|
|sl|1.376|
|tp|1.36841|
|lots|0.137|
|risk|461.05432|
|pr|0.00252999999999992|
|spread|0.000229999999999952|
|rr|2|
|gross|948.08|
|commission|0|
|swap|0|
|net|948.08|
|r|2.056330369055|
|mfe|1.98814229249022|
|mae|0.324110671936698|
|t05|3671.086|
|t1|4995.398|
|t15|6809.2|
|t2||
|t3||
|part_net|0|
|part_lots|0|
|exit|DEAL_REASON_TP|
|hold_s|9043.59|
|left_min|645|
|model|M0_FIXED|
|target|A1_TARGET_FIXED_R|
|trail|0|
|cut_min|599|
|fill_spread||


**management.csv** 257, 258, 259

|Field|257|258|259|
|---|---|---|---|
|sid|USDCAD/REVERSAL/USDCAD/L1/PERIOD_H1/1678755600/H/1678788000|USDCAD/REVERSAL/USDCAD/L1/PERIOD_H1/1678755600/H/1678788000|USDCAD/REVERSAL/USDCAD/L1/PERIOD_H1/1678755600/H/1678788000|
|tid||124|124|
|utc|1678788000|1678788000|1678797043|
|event|ENTRY_REQUEST|FILL|FINAL_EXIT|
|old||||
|new|1.37347|1.37347||
|lots|0.137|0.137|0.137|
|reason|ACCEPTED|DEAL|DEAL_REASON_TP|
|code|10009|0|0|
|order|124|124|125|


**deals.csv** 124, 125

|Field|124|125|
|---|---|---|
|deal|124|125|
|tid|124|124|
|order|124|125|
|symbol|USDCAD|USDCAD|
|side|-1|1|
|leg|DEAL_ENTRY_IN|DEAL_ENTRY_OUT|
|lots|0.137|0.137|
|price|1.37347|1.36824|
|gross|0|948.08|
|commission|0|0|
|swap|0|0|
|server_ms|1678795200266|1678804243856|

## AUDUSD · 2024-04-10 09:15:00 UTC · DEAL_REASON_TP · ZAR 1005.83

A1smoke222900-1712620800-319 · position 2

|Seconds|Row|UTC|O|H|L|C|
|---|---|---|---|---|---|---|
|14400|1986|2024-04-10 05:00:00|0.6620000000|0.6627300000|0.6618500000|0.6625200000|
|3600|7920|2024-04-10 08:00:00|0.6624800000|0.6626300000|0.6619100000|0.6625200000|
|900|31680|2024-04-10 08:45:00|0.6621000000|0.6626300000|0.6620800000|0.6625200000|
|900|31681|2024-04-10 09:00:00|0.6625300000|0.6626300000|0.6623200000|0.6623700000|


Zone [0.662565915243312, 0.664988449896581] v4 · BOUNCE · direction -1. M15 range 0.000310000 > 0, prior ATR 0.0004158691, prior clearance 0.000045915, tip gap -0.000064085, penetration margin 0.002566384, close clearance 0.000195915, tail/range 0.161290 <= 0.35. H1 REG_RANGE with ADX 13.2415064169295 and slope 0.03890670895789. H4 has no directional veto. Pattern gate off. Session LONDON, 690 minutes to flatten. Warmup and arbitration pass inferred from ADMITTED. Spread ratio 0.0815602836879645 <= 0.10.

Raw stop 0.6651926034 before grid rounding. Fill 0.66238, SL 0.6652, TP 0.65674. Reconstructed equity 100000.00 x 0.005 = 500.00000 ZAR. Divide by 5226.950000 ZAR/lot = 0.0956581 lots. Logged 0.095 lots risk 496.56025. Next 0.001 step would risk 501.78720. Exit price appears in DEAL_ENTRY_OUT below.

**signals.csv** 39

|Field|39|
|---|---|
|sid|AUDUSD/REVERSAL/AUDUSD/L1/PERIOD_H4/1710237600/H/1712740500|
|utc|1712740500|
|pair|AUDUSD|
|dir|-1|
|setup|REVERSAL|
|sub|BOUNCE|
|session|LONDON|
|left_min|690|
|h4_s|A1_BULLISH|
|h4_ema|0.159035531480294|
|h4_regdir|A1_BULLISH|
|h1_s|A1_NEUTRAL|
|h1_ema|0.03890670895789|
|h1_regdir|A1_BEARISH|
|reg|REG_RANGE|
|adx|13.2415064169295|
|atr_ratio|0.886488693822851|
|atr15|0.000408307040000516|
|src|L1_SWING|
|tf|PERIOD_H4|
|lineage|AUDUSD/L1/PERIOD_H4/1710237600/H|
|ver|4|
|lo|0.662565915243312|
|hi|0.664988449896581|
|age|4|
|bounces|10|
|visits|10|
|compression|0.974647887323965|
|opp|0.00228718256994631|
|o|0.66253|
|h|0.66263|
|l|0.66232|
|c|0.66237|
|mask|17|
|aligned|1|
|dev|1|
|conf|17|
|mode|A1_MARKET_CONFIRMATION|
|entry|0.66238|
|inv|0.664988449896581|
|sl|0.6652|
|tp|0.65674|
|spread|0.000230000000000063|
|ratio|0.0815602836879645|
|outcome|ADMITTED|
|reason|MARKET|
|suppressed||
|order|2|


**trades.csv** 2

|Field|2|
|---|---|
|sid|AUDUSD/REVERSAL/AUDUSD/L1/PERIOD_H4/1710237600/H/1712740500|
|tid|2|
|order|2|
|pair|AUDUSD|
|dir|-1|
|setup|REVERSAL|
|sub|BOUNCE|
|in_ms|1712740503000|
|out_ms|1712752323702|
|session|LONDON|
|reg|REG_RANGE|
|mask|17|
|aligned|1|
|dev|1|
|conf|17|
|src|L1_SWING|
|lineage|AUDUSD/L1/PERIOD_H4/1710237600/H|
|age|4|
|bounces|10|
|fill|0.66238|
|sl|0.6652|
|tp|0.65674|
|lots|0.095|
|risk|496.56025|
|pr|0.00281999999999993|
|spread|0.000230000000000063|
|rr|2|
|gross|1005.83|
|commission|0|
|swap|0|
|net|1005.83|
|r|2.02559508136223|
|mfe|1.99645390070931|
|mae|0.141843971631193|
|t05|11698.502|
|t1|11699.423|
|t15|11711.418|
|t2||
|t3||
|part_net|0|
|part_lots|0|
|exit|DEAL_REASON_TP|
|hold_s|11820.702|
|left_min|689|
|model|M0_FIXED|
|target|A1_TARGET_FIXED_R|
|trail|0|
|cut_min|644|
|fill_spread||


**management.csv** 2, 3, 4

|Field|2|3|4|
|---|---|---|---|
|sid|AUDUSD/REVERSAL/AUDUSD/L1/PERIOD_H4/1710237600/H/1712740500|AUDUSD/REVERSAL/AUDUSD/L1/PERIOD_H4/1710237600/H/1712740500|AUDUSD/REVERSAL/AUDUSD/L1/PERIOD_H4/1710237600/H/1712740500|
|tid||2|2|
|utc|1712740503|1712740503|1712752323|
|event|ENTRY_REQUEST|FILL|FINAL_EXIT|
|old||||
|new|0.66238|0.66238||
|lots|0.095|0.095|0.095|
|reason|ACCEPTED|DEAL|DEAL_REASON_TP|
|code|10009|0|0|
|order|2|2|3|


**deals.csv** 2, 3

|Field|2|3|
|---|---|---|
|deal|2|3|
|tid|2|2|
|order|2|3|
|symbol|AUDUSD|AUDUSD|
|side|-1|1|
|leg|DEAL_ENTRY_IN|DEAL_ENTRY_OUT|
|lots|0.095|0.095|
|price|0.66238|0.65668|
|gross|0|1005.83|
|commission|0|0|
|swap|0|0|
|server_ms|1712751303000|1712763123702|

