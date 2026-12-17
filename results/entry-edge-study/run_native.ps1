param([switch]$Prefix)
$ErrorActionPreference='Stop'
$study=$PSScriptRoot
$portable=Join-Path $env:TEMP ('SnR-EntryEdge-'+[guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $portable | Out-Null
Copy-Item 'C:\Program Files\MetaTrader 5\MetaEditor64.exe','C:\Program Files\MetaTrader 5\terminal64.exe','C:\Program Files\MetaTrader 5\Profiles' $portable -Recurse
New-Item -ItemType Directory -Path "$portable/Bases" | Out-Null
Copy-Item 'C:\Program Files\MetaTrader 5\Bases\Default' "$portable/Bases" -Recurse
Copy-Item "$study/native/MQL5" $portable -Recurse
New-Item -ItemType Directory -Path "$portable/MQL5/Files/edge" -Force | Out-Null
Copy-Item "$study/input/*.txt" "$portable/MQL5/Files/edge"
$end=if($Prefix){1704067200}else{1735689600}
$end | Set-Content "$portable/MQL5/Files/edge/cutoff.txt" -Encoding ascii
if($Prefix){
 Get-ChildItem "$portable/MQL5/Files/edge/*-*.txt" | ForEach-Object {
  $seconds=[int]($_.BaseName.Split('-')[-1])
  $kept=@(Get-Content $_.FullName | Where-Object { [long]($_.Split("`t")[0])+$seconds -le $end })
  $kept | Set-Content $_.FullName -Encoding ascii
 }
}
$tag=if($Prefix){'prefix'}else{'full'}
$tag+': '+$portable | Set-Content "$study/output/$tag-portable.txt"
$build=Start-Process "$portable/MetaEditor64.exe" -ArgumentList '/portable',('/compile:"{0}\MQL5\Scripts\EntryEdgeExporter.mq5"' -f $portable),('/inc:"{0}\MQL5"' -f $portable),('/log:"{0}\build.log"' -f $portable) -WindowStyle Hidden -PassThru
if(!$build.WaitForExit(60000)){throw 'Compiler timed out'}
Copy-Item "$portable/build.log" "$study/output/$tag-build.log"
$buildText=Get-Content "$portable/build.log"
if(!($buildText -match 'Result: 0 errors, 0 warnings,')){throw ($buildText -join "`n")}
@"
[Common]
Login=0
ProxyEnable=1
ProxyType=0
ProxyAddress=127.0.0.1:1
KeepPrivate=0
NewsEnable=0
[Experts]
Enabled=1
AllowLiveTrading=0
AllowDllImport=0
[StartUp]
Script=EntryEdgeExporter
Period=H1
ShutdownTerminal=1
"@ | Set-Content "$portable/export.ini" -Encoding Unicode
$process=Start-Process "$portable/terminal64.exe" -ArgumentList '/portable',('/config:"{0}\export.ini"' -f $portable) -WorkingDirectory $portable -WindowStyle Hidden -PassThru
$timer=[Diagnostics.Stopwatch]::StartNew()
while(!$process.WaitForExit(10000)){
 if($timer.Elapsed.TotalSeconds -gt 240){$process.Kill();throw 'Exporter timed out; isolated terminal stopped'}
 Write-Output ('Export running: '+[int]$timer.Elapsed.TotalSeconds+' seconds')
}
Get-ChildItem "$portable/MQL5/Logs/*.log" | Get-Content | Set-Content "$study/output/$tag-runtime.log"
if(!(Select-String "$study/output/$tag-runtime.log" -Pattern 'EDGE EXPORT COMPLETE')){throw 'Exporter failed; inspect runtime log'}
Copy-Item "$portable/MQL5/Files/edge/features.txt" "$study/output/$tag-features.txt"
Copy-Item "$portable/MQL5/Files/edge/replay-summary.txt" "$study/output/$tag-summary.txt"
Copy-Item "$portable/MQL5/Scripts/EntryEdgeExporter.ex5" "$study/native/EntryEdgeExporter.ex5" -Force
Get-Content "$study/output/$tag-summary.txt"
Write-Output 'READ-ONLY EXPORT COMPLETE'
