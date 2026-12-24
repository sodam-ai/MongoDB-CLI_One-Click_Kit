. (Join-Path $PSScriptRoot 'assert.ps1')
. (Join-Path $PSScriptRoot 'server.ps1')

$tmp = New-TempDir
$keepTemp = $env:TEMP; $keepTmp = $env:TMP
try {
  $env:LOCALAPPDATA = "$tmp\local"; $env:APPDATA = "$tmp\roaming"; $env:USERPROFILE = "$tmp\user"

  # 화면 파일이 없으면 바로 검은 창으로 (공백·괄호·&·! 가 든 경로)
  $odd = "$tmp\한글 kit (1) & !"
  Copy-Kit $odd
  Remove-Item -LiteralPath "$odd\tools\dashboard\dashboard.html"
  $sw = [Diagnostics.Stopwatch]::StartNew()
  $r = Invoke-Bat "$odd\_dashboard.bat" 'home' -TimeoutSec 30
  True '창을 못 열면 exit 1' ($r.Exit -eq 1 -and -not $r.TimedOut -and $sw.Elapsed.TotalSeconds -lt 10)
  True '창을 못 열면 이유를 알림' ($r.Text.Contains('예전 방식'))

  $r = Invoke-Bat "$odd\UNINSTALL.bat" '--classic' @('n')
  True '--classic 제거: 취소하면 그대로' ($r.Text.Contains('취소') -and $r.Exit -eq 0)

  # 여는 스크립트: 첫 신호가 오면 0, 안 오면 1
  $kit = "$tmp\kit"
  Copy-Kit $kit
  $open = "$kit\tools\dashboard\dash_open.ps1"
  $noop = New-NoopBrowser $tmp
  $t = "$tmp\t"; [void](New-Item -ItemType Directory $t)
  $env:TEMP = $t; $env:TMP = $t
  function Start-Open([string]$Browser, [int]$Sec) {
    $a = "-NoProfile -ExecutionPolicy Bypass -File `"$open`" -Screen home -TimeoutSec $Sec -Browser `"$Browser`" -SearchPath `"$tmp\none`""
    $p = Start-Process powershell.exe -ArgumentList $a -WindowStyle Hidden -PassThru
    $null = $p.Handle
    $p
  }
  function Wait-ServerFile {
    for ($i = 0; $i -lt 150; $i++) {
      $f = Get-ChildItem "$t\mdbkit-dash-*\server" -ErrorAction SilentlyContinue | Select-Object -First 1
      if ($f) { return $f }
      Start-Sleep -Milliseconds 100
    }
  }

  $p = Start-Open $noop 20
  $f = Wait-ServerFile
  True '서버가 뜸' ([bool]$f)
  if ($f) {
    $parts = ([IO.File]::ReadAllText($f.FullName)).Split(' ')
    $s = @{ Port = [int]$parts[0]; Token = $parts[1] }
    [void](Invoke-Api $s GET '/api/ping')
    True '첫 신호 → exit 0' ($p.WaitForExit(15000) -and $p.ExitCode -eq 0)
    True '여는 스크립트가 끝나도 서버는 살아 있음' ((Invoke-Api $s GET '/api/ping').Status -eq 200)
    [void](Invoke-Api $s POST '/api/quit')
    Start-Sleep -Seconds 3
    True '끝내면 작업 폴더 정리' (-not (Test-Path $f.DirectoryName))
  }

  $p = Start-Open $noop 4
  True '신호가 없으면 exit 1' ($p.WaitForExit(20000) -and $p.ExitCode -eq 1)
  Start-Sleep -Seconds 3
  True '신호가 없으면 서버도 끝남' (@(Get-ChildItem "$t\mdbkit-dash-*" -ErrorAction SilentlyContinue).Count -eq 0)

  $p = Start-Open "$tmp\nope.exe" 20
  True '브라우저 없으면 곧바로 exit 1' ($p.WaitForExit(10000) -and $p.ExitCode -eq 1)
} finally {
  $env:TEMP = $keepTemp; $env:TMP = $keepTmp
  Start-Sleep -Milliseconds 500
  Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

# 파일 형식
$cp949 = [Text.Encoding]::GetEncoding(949)
$utf8 = New-Object Text.UTF8Encoding($false, $true)
$bad = @()
foreach ($b in Get-ChildItem -LiteralPath $Root -Filter *.bat -File) {
  $bytes = [IO.File]::ReadAllBytes($b.FullName)
  $isUtf8 = $false
  if ($bytes | Where-Object { $_ -ge 128 }) { try { [void]$utf8.GetString($bytes); $isUtf8 = $true } catch {} }
  $text = $cp949.GetString($bytes)
  if ($isUtf8) { $bad += "$($b.Name): UTF-8" }
  if ($text -match '(?<!\r)\n') { $bad += "$($b.Name): LF" }
  if (@($text -split "`r`n" | Where-Object { $cp949.GetByteCount($_) -gt 512 }).Count) { $bad += "$($b.Name): 긴 줄" }
}
Equal 'bat: CP949 · CRLF · 줄 길이' ($bad -join ', ') ''
$noBom = @(Get-ChildItem -LiteralPath $Root -Filter *.ps1 -Recurse -File | Where-Object {
  $_.FullName -notmatch '\\\.(superpowers|omc)\\' -and -not ([BitConverter]::ToString([IO.File]::ReadAllBytes($_.FullName), 0, 3) -eq 'EF-BB-BF') } | ForEach-Object { $_.Name })
Equal 'ps1: 모두 BOM' ($noBom -join ', ') ''

$want = @{ '시작하기.bat' = 'home'; 'RUN.bat' = 'home'; 'INSTALL.bat' = 'install'; 'UNINSTALL.bat' = 'uninstall' }
foreach ($n in $want.Keys) {
  $text = $cp949.GetString([IO.File]::ReadAllBytes((Join-Path $Root $n)))
  True "$n → 창($($want[$n]))" ($text -match ('_dashboard\.bat" ' + $want[$n] + '\b') -and $text.Contains('--classic'))
}
$start = $cp949.GetString([IO.File]::ReadAllBytes((Join-Path $Root '시작하기.bat')))
True '시작하기: 다른 bat 은 --classic 으로' (@([regex]::Matches($start, '(?m)^call "%~dp0(INSTALL|RUN|UNINSTALL)\.bat"[^\r\n]*') | Where-Object { $_.Value -notmatch '--classic' }).Count -eq 0)
True '시작하기: 설치 여부를 묻지 않음' (-not ($start -match 'choice /c YN'))

Finish-Test
