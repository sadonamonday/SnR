import MetaTrader5 as mt
import json
from pathlib import Path
assert mt.initialize(), mt.last_error()
a=mt.account_info()
print({k:getattr(a,k) for k in ['server','currency','margin_mode','leverage']})
p=Path('results/baseline')
symbols={}
for name in ['EURUSD','GBPUSD','USDJPY','USDCHF','USDCAD','AUDUSD','NZDUSD','USDZAR']:
 s=mt.symbol_info(name)
 if s: symbols[name]=s._asdict()
(p/'current-symbol-evidence.json').write_text(json.dumps(symbols,indent=2))
print(mt.terminal_info().data_path)
mt.shutdown()
