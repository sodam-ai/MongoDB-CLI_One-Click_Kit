. (Join-Path $PSScriptRoot 'assert.ps1')
. (Join-Path $PSScriptRoot 'fake_atlas.ps1')
. (Join-Path $PSScriptRoot 'server.ps1')
. (Join-Path $Root '_common.ps1')

$tmp = New-TempDir
$servers = @()
try {
  $env:LOCALAPPDATA = "$tmp\local"
  $env:APPDATA = "$tmp\roaming"
  $env:USERPROFILE = "$tmp\user"
  $env:FAKE_ATLAS_MODE = 'ok'
  $env:FAKE_ATLAS_LOG = "$tmp\atlas.log"
  $exe = New-FakeAtlas (Get-KitPaths).BinDir
  $kit = "$tmp\kit"
  Copy-Kit $kit
  [IO.File]::WriteAllText("$kit\tools\dashboard\dashboard.html", '<html>__KIT_TOKEN__|__KIT_NONCE__|__KIT_SCREEN__<script nonce="__KIT_NONCE__"></script></html>')
  $noop = New-NoopBrowser $tmp
  $none = "$tmp\none"

  # 브라우저가 없으면 fail
  $s = Start-TestServer $kit 'home' "$tmp\nope.exe" $none; $servers += $s
  True '브라우저 없음 → fail' (Test-Path "$($s.Dir)\fail")

  $s = Start-TestServer $kit 'home' $noop $none; $servers += $s
  True 'server 표식' ($s.Port -gt 0)
  $page = Invoke-Api $s GET "/?k=$($s.Token)"
  True '화면: 치환' ($page.Status -eq 200 -and $page.Text.Contains($s.Token) -and $page.Text.Contains('|home') -and -not $page.Text.Contains('__KIT_'))
  True 'ping 전에는 ready 없음' (-not (Test-Path "$($s.Dir)\ready"))
  Equal 'ping' (Invoke-Api $s GET '/api/ping').Status 200
  True 'ping 뒤 ready' (Test-Path "$($s.Dir)\ready")
  Equal '토큰 틀림' (Invoke-Api $s GET '/api/ping' -Token 'x').Status 403
  Equal 'Host 틀림' (Invoke-Api $s GET '/api/ping' -HostName "localhost:$($s.Port)").Status 403

  $st = (Invoke-Api $s GET '/api/state').Json
  True '상태: 설치·버전' ($st.installed -and $st.kit -and $st.version -eq '1.56.0')
  True '상태: 로그인' ($st.loggedIn -and $st.account -eq 'tester@example.com')
  Equal '상태: 프로젝트' $st.project '0123456789abcdef01234567'
  True '상태: 자동 설치 아님' (-not $st.autoInstall)

  $q = (Invoke-Api $s POST '/api/query' @{ what = 'projects' }).Json
  True '조회: 프로젝트 목록' ($q.ok -and @($q.data).Count -eq 1 -and @($q.data)[0].name -eq 'demo')
  $q = Invoke-Api $s POST '/api/query' @{ what = 'config' }
  True '조회: 비밀값 가림' ($q.Json.ok -and -not $q.Text.Contains('SECRET123') -and $q.Text.Contains('private_api_key'))
  Equal '조회: 모르는 항목' (Invoke-Api $s POST '/api/query' @{ what = 'rm' }).Status 400

  Equal '메뉴 2 거절' (Invoke-Api $s POST '/api/menu' @{ go = '2' }).Status 400
  Equal '메뉴 줄바꿈 거절' (Invoke-Api $s POST '/api/menu' @{ go = "1`n" }).Status 400
  Equal '프로젝트 ID 거절' (Invoke-Api $s POST '/api/project' @{ id = 'x' }).Status 400
  Equal '확인 없는 제거 거절' (Invoke-Api $s POST '/api/run' @{ act = 'uninstall'; settings = 'Remove' }).Status 400
  Equal '글자로 온 확인 거절' (Invoke-Api $s POST '/api/run' @{ act = 'uninstall'; settings = 'Remove'; confirm = 'true' }).Status 400
  Equal '모르는 작업 거절' (Invoke-Api $s POST '/api/run' @{ act = 'x' }).Status 400
  Equal '모르는 열기 거절' (Invoke-Api $s POST '/api/open' @{ kind = 'C:\Windows' }).Status 400
  True '제거는 시작되지 않음' (-not ((Get-Content $env:FAKE_ATLAS_LOG) -match 'logout') -and (Test-Path $exe))

  $d = (Invoke-Api $s POST '/api/diag').Json
  True '진단 저장' ($d.ok -and (Test-Path "$kit\atlas-diagnostics.txt"))

  Set-Content "$($s.Dir)\abort" '1'
  True 'abort → 종료' ($s.Process.WaitForExit(10000))

  $env:FAKE_ATLAS_MODE = 'loggedout'
  $s = Start-TestServer $kit 'home' $noop $none; $servers += $s
  [void](Invoke-Api $s GET '/api/ping')
  $st = (Invoke-Api $s GET '/api/state').Json
  True '로그인 전' ($st.installed -and -not $st.loggedIn)
  Stop-TestServer $s

  $env:FAKE_ATLAS_MODE = 'hang'
  $s = Start-TestServer $kit 'home' $noop $none 4; $servers += $s
  [void](Invoke-Api $s GET '/api/ping')
  $sw = [Diagnostics.Stopwatch]::StartNew()
  $q = (Invoke-Api $s POST '/api/query' @{ what = 'projects' }).Json
  True '응답 없으면 실패로 알림' (-not $q.ok -and $q.timedOut -and $sw.Elapsed.TotalSeconds -lt 30)
  Equal '그 뒤에도 살아 있음' (Invoke-Api $s GET '/api/ping').Status 200
  Stop-TestServer $s

  # atlas 가 하나도 없을 때
  $env:FAKE_ATLAS_MODE = 'ok'
  $env:LOCALAPPDATA = "$tmp\empty"
  $s = Start-TestServer $kit 'home' $noop $none; $servers += $s
  [void](Invoke-Api $s GET '/api/ping')
  $st = (Invoke-Api $s GET '/api/state').Json
  True '없음: 오류 없이 installed=false' ($st -and -not $st.installed -and -not $st.kit)
  True '없음: 자동 설치' ($st.autoInstall)
  Stop-TestServer $s

  # 다른 atlas 만 있으면 자동 설치하지 않는다
  [void](New-FakeAtlas "$tmp\other")
  $s = Start-TestServer $kit 'home' $noop "$tmp\other"; $servers += $s
  [void](Invoke-Api $s GET '/api/ping')
  $st = (Invoke-Api $s GET '/api/state').Json
  True '다른 atlas: 알림' (@($st.otherAtlas).Count -eq 1 -and $st.installed -and -not $st.kit)
  True '다른 atlas: 자동 설치 안 함' (-not $st.autoInstall)
  Stop-TestServer $s

  # 작업 실행과 진행 글: 설치 스크립트를 가짜로 바꿔 돌린다
  [IO.File]::WriteAllText("$kit\_install.ps1", 'chcp 949 > $null; [Console]::OutputEncoding = [Text.Encoding]::GetEncoding(949); Write-Host "설치 시험"; Start-Sleep 3; exit 0', (New-Object Text.UTF8Encoding($true)))
  $s = Start-TestServer $kit 'install' $noop $none; $servers += $s
  [void](Invoke-Api $s GET '/api/ping')
  True '설치 화면: 자동 설치' ((Invoke-Api $s GET '/api/state').Json.autoInstall)
  Equal '설치 시작' (Invoke-Api $s POST '/api/run' @{ act = 'install' }).Status 200
  $rs = (Invoke-Api $s GET '/api/state').Json
  True '상태: 도는 작업 이름' ($rs.running -and $rs.runAct -eq 'install')
  $again = Invoke-Api $s POST '/api/run' @{ act = 'install' }
  True '실행 중에는 또 못 함(이 창의 작업)' ($again.Status -eq 409 -and $again.Json.mine -eq $true)
  Equal '실행 중 조회 거절' (Invoke-Api $s POST '/api/query' @{ what = 'projects' }).Status 409
  [void](Invoke-Api $s GET '/api/bye')
  Start-Sleep -Seconds 1
  True '창이 닫혀도 작업 중이면 살아 있음' (-not $s.Process.HasExited)
  $log = ''; $off = 0; $rc = $null
  for ($i = 0; $i -lt 40; $i++) {
    $l = (Invoke-Api $s GET "/api/log?from=$off").Json
    if (-not $l) { break }
    $log += $l.text; $off = $l.off
    if (-not $l.running) { $rc = $l.rc; break }
    Start-Sleep -Milliseconds 300
  }
  True '진행 글(한글)' ($log.Contains('설치 시험'))
  Equal '종료 코드' $rc 0
  True '한 번 시작하면 자동 설치 아님' (-not (Invoke-Api $s GET '/api/state').Json.autoInstall)
  True '작업 뒤 창 닫힘 처리로 종료' ($s.Process.WaitForExit(20000))

  # 다른 창이 작업 중이면 거절하고, 이 창의 예전 기록 · 결과를 다시 내놓지 않는다
  $s = Start-TestServer $kit 'home' $noop $none; $servers += $s
  [void](Invoke-Api $s GET '/api/ping')
  [void](Invoke-Api $s POST '/api/run' @{ act = 'install' })
  for ($i = 0; $i -lt 40 -and (Invoke-Api $s GET '/api/log?from=0').Json.running; $i++) { Start-Sleep -Milliseconds 300 }
  $m = New-Object Threading.Mutex($false, 'Local\MdbAtlasKitRun')
  True '시험이 잠금을 잡음' ($m.WaitOne(10000))
  try {
    $r = Invoke-Api $s POST '/api/run' @{ act = 'update' }
    True '다른 창 작업 중: 거절' ($r.Status -eq 409 -and $r.Json.mine -eq $false)
    $l = (Invoke-Api $s GET '/api/log?from=0').Json
    True '거절 뒤에 예전 결과 없음' (-not $l.running -and $null -eq $l.rc -and -not $l.text)
  } finally { $m.ReleaseMutex(); $m.Dispose() }
  Stop-TestServer $s

  # 빈 목록(results 없음), 많은 목록, 응답 없음
  [void](New-FakeAtlas (Get-KitPaths).BinDir)
  $env:FAKE_ATLAS_MODE = 'empty'
  $s = Start-TestServer $kit 'home' $noop $none; $servers += $s
  $q = (Invoke-Api $s POST '/api/query' @{ what = 'clusters' })
  True '빈 목록: 항목 0개' ($q.Json.ok -and @($q.Json.data).Count -eq 0 -and -not $q.Text.Contains('null]'))
  Stop-TestServer $s
  $env:FAKE_ATLAS_MODE = 'ok'
  Clear-Content $env:FAKE_ATLAS_LOG
  $s = Start-TestServer $kit 'home' $noop $none; $servers += $s
  foreach ($w in 'projects', 'clusters', 'orgs') { [void](Invoke-Api $s POST '/api/query' @{ what = $w }) }
  Equal '목록은 500개까지 요청' @((Get-Content $env:FAKE_ATLAS_LOG) -match 'list\|--limit\|500\|-o\|json').Count 3
  $st = (Invoke-Api $s GET '/api/state').Json
  True '정상 상태: 응답 없음 아님' ($st.PSObject.Properties.Name -contains 'noAnswer' -and -not $st.noAnswer)
  Stop-TestServer $s
  $env:FAKE_ATLAS_MODE = 'hang'
  $s = Start-TestServer $kit 'home' $noop $none 3; $servers += $s
  $sw = [Diagnostics.Stopwatch]::StartNew()
  $st = (Invoke-Api $s GET '/api/state').Json
  True '응답 없음을 알림' ($st.noAnswer -eq $true)
  True '응답 없음: 20초 안에' ($sw.Elapsed.TotalSeconds -lt 20)
  Stop-TestServer $s
  $env:FAKE_ATLAS_MODE = 'ok'

  # 설정 남김 제거는 이어 쓸 수 있다고 알린다
  $s = Start-TestServer $kit 'home' $noop $none; $servers += $s
  [void](Invoke-Api $s POST '/api/run' @{ act = 'uninstall'; settings = 'Keep'; confirm = $true })
  for ($i = 0; $i -lt 40 -and (Invoke-Api $s GET '/api/log?from=0').Json.running; $i++) { Start-Sleep -Milliseconds 300 }
  True '설정 남김: 다시 설치하면 이어서' ((Invoke-Api $s GET '/api/log?from=0').Json.text -match '이어서')
  Stop-TestServer $s
  [void](New-FakeAtlas (Get-KitPaths).BinDir)

  # 임시 프로필의 Edge 가 윈도우 계정으로 자동 로그인(즐겨찾기·암호 동기화)하지 않게 연다
  $rec = Join-Path $tmp 'rec.exe'
  Add-Type -OutputAssembly $rec -OutputType WindowsApplication -TypeDefinition 'class P { static void Main(string[] a) { System.IO.File.WriteAllLines(System.Reflection.Assembly.GetExecutingAssembly().Location + ".args", a); } }'
  $s = Start-TestServer $kit 'home' $rec $none; $servers += $s
  for ($i = 0; $i -lt 50 -and -not (Test-Path "$rec.args"); $i++) { Start-Sleep -Milliseconds 100 }
  True '창: 계정 자동 로그인 끔' (@(Get-Content "$rec.args" -ErrorAction SilentlyContinue) -contains '--disable-features=msImplicitSignin')
  Stop-TestServer $s

  # /api/menu 가 쓰는 명령줄 모양: 공백·괄호·&·! 가 든 경로
  $odd = "$tmp\한글 kit (1) & !"
  Copy-Kit $odd
  $p = Start-Process $env:ComSpec -ArgumentList (Get-BatArguments "$odd\RUN.bat" '--menu 0') -WindowStyle Hidden -PassThru
  $null = $p.Handle
  True '이상한 경로에서 검은 창 명령' ($p.WaitForExit(30000) -and $p.ExitCode -eq 0)
} finally {
  foreach ($s in $servers) { Stop-TestServer $s }
  Start-Sleep -Milliseconds 500
  Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

Finish-Test
