. (Join-Path $PSScriptRoot 'assert.ps1')
. (Join-Path $PSScriptRoot 'fake_atlas.ps1')
. (Join-Path $Root '_common.ps1')

$tmp = New-TempDir
try {
  $env:LOCALAPPDATA = "$tmp\local"
  $env:APPDATA = "$tmp\roaming"
  $env:FAKE_ATLAS_MODE = 'ok'
  $env:FAKE_ATLAS_LOG = "$tmp\atlas.log"
  $exe = New-FakeAtlas (Get-KitPaths).BinDir
  Copy-Kit "$tmp\kit"
  $run = "$tmp\kit\RUN.bat"

  $r = Invoke-Bat $run '--classic' @('0')
  True  '메뉴: 버전 숫자 표시' ($r.Text -match '1\.56\.0' -and $r.Text -notmatch 'compiler: gc')
  Equal '메뉴: 0 으로 종료' $r.Exit 0

  $r = Invoke-Bat $run '--menu 4' -TimeoutSec 20
  Equal '--menu 4: 입력 없이 끝남' $r.Exit 0
  True  '--menu 4: 버전' ($r.Text -match '1\.56\.0')

  Equal '--menu 0' (Invoke-Bat $run '--menu 0').Exit 0
  Equal '--menu 99 는 실패' (Invoke-Bat $run '--menu 99').Exit 1

  $r = Invoke-Bat $run '--menu 1' -TimeoutSec 20
  Equal '로그인 창: 성공하면 저절로 닫힘' $r.Exit 0
  True  '로그인 창: atlas auth login' ((Get-Content $env:FAKE_ATLAS_LOG) -contains 'auth|login')

  $r = Invoke-Bat $run '--menu 15' @('projects list -o json', '')
  True  '직접 명령: 실행' ($r.Text.Contains('"demo"'))
  Equal '직접 명령: 빈 Enter 로 닫힘' $r.Exit 0

  $r = Invoke-Bat $run '--diag' -TimeoutSec 30
  Equal '--diag: 종료 코드' $r.Exit 0
  True  '--diag: 파일' (Test-Path "$tmp\kit\atlas-diagnostics.txt")

  Remove-Item (Get-KitPaths).InstallRoot -Recurse -Force
  Remove-Item "$tmp\kit\atlas-diagnostics.txt"
  $r = Invoke-Bat $run '--diag' -TimeoutSec 30
  True  '--diag: 키트 atlas 가 없어도 저장' ($r.Exit -eq 0 -and (Test-Path "$tmp\kit\atlas-diagnostics.txt"))
} finally {
  Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

$bytes = [IO.File]::ReadAllBytes((Join-Path $Root 'RUN.bat'))
$b = [Text.Encoding]::GetEncoding(949).GetString($bytes)
True 'winget · MSI 안내 없음' (-not ($b -match '(?i)winget|\bMSI\b'))
True '예전 설정 위치를 열지 않음' (-not $b.Contains('.config\atlascli'))
True 'CRLF 유지' (-not ($b -match "(?<!`r)`n"))

# 검은 창 메뉴의 목록도 500개까지 요청한다
$tmp2 = New-TempDir
try {
  $env:LOCALAPPDATA = "$tmp2\local"; $env:APPDATA = "$tmp2\roaming"; $env:FAKE_ATLAS_LOG = "$tmp2\atlas.log"; $env:FAKE_ATLAS_MODE = 'ok'
  [void](New-FakeAtlas (Get-KitPaths).BinDir)
  Copy-Kit "$tmp2\kit"
  foreach ($n in 7, 8, 9) { [void](Invoke-Bat "$tmp2\kit\RUN.bat" "--menu $n" @('', '') -TimeoutSec 20) }
  Equal '검은 창 목록: 500개까지' @((Get-Content $env:FAKE_ATLAS_LOG) -match 'list\|--limit\|500').Count 3
} finally { Remove-Item $tmp2 -Recurse -Force -ErrorAction SilentlyContinue }

# 압축을 풀지 않고 bat 하나만 실행하면 그렇다고 알려 준다
$alone = New-TempDir
try {
  foreach ($b in 'INSTALL.bat', 'UNINSTALL.bat', 'RUN.bat', '시작하기.bat') {
    Copy-Item (Join-Path $Root $b) $alone
    $r = Invoke-Bat (Join-Path $alone $b) '' @('', '') -TimeoutSec 20
    True "$b 만 있으면: 압축 풀기 안내" (-not $r.TimedOut -and $r.Text -match '압축' -and $r.Text -notmatch '인터넷')
  }
} finally { Remove-Item $alone -Recurse -Force -ErrorAction SilentlyContinue }

Finish-Test
