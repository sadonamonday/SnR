param(
    [Parameter(Mandatory)][ValidatePattern('^[A-Za-z0-9]+Runner$')][string]$Runner,
    [string]$Installation = 'C:\Program Files\MetaTrader 5',
    [switch]$Expert
)
$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot
$folder = if ($Expert) { 'Experts' } else { 'Scripts' }
$fixtureType = if ($Expert) { 'Expert' } else { 'Script' }
$evidenceName = if ($Expert) { "$Runner-EA" } else { $Runner }
$source = Join-Path $project "MQL5\$folder\SnRTests\$Runner.mq5"
if (!(Test-Path -LiteralPath $source)) { throw "Unknown runner $Runner" }
$portable = Join-Path ([IO.Path]::GetTempPath()) ("SnR-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $portable | Out-Null
$evidence = Join-Path $project 'docs\evidence'
$log = Join-Path $portable 'build.log'
Copy-Item -LiteralPath "$Installation\MetaEditor64.exe","$Installation\terminal64.exe","$Installation\Profiles" -Destination $portable -Recurse
New-Item -ItemType Directory -Path "$portable\Bases" | Out-Null
Copy-Item -LiteralPath "$Installation\Bases\Default" -Destination "$portable\Bases" -Recurse
Copy-Item -LiteralPath "$project\MQL5" -Destination $portable -Recurse
$sourceHashes = [ordered]@{}
Get-ChildItem -LiteralPath "$portable\MQL5" -Recurse -File | Where-Object { $_.Extension -in '.mq5','.mqh' } |
    Sort-Object FullName | ForEach-Object {
        $relative = $_.FullName.Substring($portable.Length + 1)
        $sourceHashes[$relative] = (Get-FileHash -LiteralPath $_.FullName).Hash
    }
$file = Join-Path $portable "MQL5\$folder\SnRTests\$Runner.mq5"
function Invoke-IsolatedProcess($exe,$arguments) {
    $process = Start-Process -FilePath "$portable\$exe" -WorkingDirectory $portable -ArgumentList $arguments -WindowStyle Hidden -PassThru
    if (!$process.WaitForExit(60000)) {
        $process.Kill()
        $process.WaitForExit()
        throw "Timed out running $exe. Evidence in $portable"
    }
}
Invoke-IsolatedProcess 'MetaEditor64.exe' @('/portable',('/compile:"{0}"' -f $file),('/inc:"{0}\MQL5"' -f $portable),('/log:"{0}"' -f $log))
$build = Get-Content -LiteralPath $log
$tag = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$build | Set-Content -LiteralPath "$evidence\$evidenceName-$tag-build.log" -Encoding utf8
if (!($build -match 'Result: 0 errors, 0 warnings,')) { throw ($build -join [Environment]::NewLine) }
$compiled = [IO.Path]::ChangeExtension($file,'.ex5')
$compiledHash = (Get-FileHash -LiteralPath $compiled).Hash
$ini = Join-Path $portable 'fixture.ini'
$presetLine = ''
if ($Expert) {
    New-Item -Path "$portable\MQL5\Presets" -ItemType Directory -Force | Out-Null
    'CloseIsolatedTerminal=true' | Set-Content -LiteralPath "$portable\MQL5\Presets\fixture.set" -Encoding Unicode
    $presetLine = 'ExpertParameters=fixture.set'
}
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
$fixtureType=SnRTests\$Runner
$presetLine
Period=H1
ShutdownTerminal=1
"@ | Set-Content -LiteralPath $ini -Encoding Unicode
Invoke-IsolatedProcess 'terminal64.exe' @('/portable',('/config:"{0}"' -f $ini))
$rows = @(Get-ChildItem -Path "$portable\MQL5\Logs" -Filter '*.log' | Get-Content | Where-Object { $_ -match "\s$Runner \(" })
$rows | Set-Content -LiteralPath "$evidence\$evidenceName-$tag-runtime.log" -Encoding utf8
$journal = @(Get-ChildItem -Path "$portable\Logs" -Filter '*.log' | Get-Content | Where-Object { $_ -match "script $Runner .*removed \(result code 0\)" })
if ($Expert) { $journal = @($rows -match 'EA fixture completed with 0 failures') }
if (!($rows -cmatch '\tPASS ') -or ($rows -cmatch '\tFAIL ') -or
    !($rows -match 'fixture failures: 0\s*$') -or !$journal.Count) {
    throw "Fixture failure. Inspect $portable and $evidence."
}
$rows | Select-Object -Last 3
if ((Get-FileHash -LiteralPath $compiled).Hash -ne $compiledHash) {
    throw "The fixture executable changed during the run. Inspect $portable."
}
$metadata = [ordered]@{
    runner = $Runner
    compiler_sha256 = (Get-FileHash -LiteralPath "$portable\MetaEditor64.exe").Hash
    executable_sha256 = $compiledHash
    terminal_sha256 = (Get-FileHash -LiteralPath "$portable\terminal64.exe").Hash
    input_tree_sha256 = $sourceHashes
}
$metadata | ConvertTo-Json | Set-Content -LiteralPath "$evidence\$evidenceName-$tag-manifest.json" -Encoding utf8
Write-Output "Verified $Runner. Build and runtime logs saved under $evidence."
