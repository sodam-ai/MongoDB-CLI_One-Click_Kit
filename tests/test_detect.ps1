. (Join-Path $PSScriptRoot 'assert.ps1')
. (Join-Path $PSScriptRoot 'fake_atlas.ps1')
. (Join-Path $Root '_common.ps1')

Equal '버전'        (Get-AtlasVersion @('atlascli version: 1.55.0', 'git version: a', '   compiler: gc')) '1.55.0'
True  '버전 없음'   ($null -eq (Get-AtlasVersion @('compiler: gc')))
Equal '프로필'      ((Get-AtlasProfiles @('PROFILE NAME', 'default', 'work')) -join ',') 'default,work'
True  '프로필 없음' ((Get-AtlasProfiles @('PROFILE NAME')).Count -eq 0)
Equal '머리줄 앞 안내는 무시' ((Get-AtlasProfiles @('some notice', 'PROFILE NAME', 'default')) -join ',') 'default'
Equal '프로젝트'    (Get-DefaultProject '{"project_id":"0123456789abcdef01234567"}') '0123456789abcdef01234567'
True  '형식 틀림'   ($null -eq (Get-DefaultProject '{"project_id":"abc"}'))
True  'JSON 아님'   ($null -eq (Get-DefaultProject 'Error: nope'))

$tmp = New-TempDir
try {
  $kit = Join-Path $tmp 'kit bin'
  $other = Join-Path $tmp 'other (x86)'
  foreach ($d in $kit, $other) {
    [void](New-Item -ItemType Directory $d)
    [void](New-Item -ItemType File (Join-Path $d 'atlas.exe'))
  }
  $found = Find-OtherAtlas @("$kit\", $other, "$other\", (Join-Path $tmp 'none'), '', '"bad|<>"') "$kit\"
  Equal '다른 atlas 만' ($found -join '|') (Join-Path $other 'atlas.exe')

  $env:LOCALAPPDATA = Join-Path $tmp 'local'
  $env:APPDATA = Join-Path $tmp 'roaming'
  $env:USERPROFILE = Join-Path $tmp 'user'
  $p = Get-KitPaths
  Equal 'Exe 위치' $p.Exe "$tmp\local\Programs\MongoDBAtlasCLI\bin\atlas.exe"
  Equal '설정 폴더' ($p.ConfigDirs -join '|') "$tmp\roaming\atlascli|$tmp\user\.config\atlascli"

  $exe = New-FakeAtlas (Join-Path $tmp 'fake')
  $env:FAKE_ATLAS_MODE = 'ok'
  $env:FAKE_ATLAS_LOG = Join-Path $tmp 'atlas.log'
  $r = Invoke-Atlas $exe @('--version')
  Equal '실행: 버전' (Get-AtlasVersion $r.Out) '1.56.0'
  [void](Invoke-Atlas $exe @('auth', 'logout', '--force', '-P', 'my work'))
  True '실행: 공백 있는 인자는 하나로' (@(Get-Content $env:FAKE_ATLAS_LOG) -contains 'auth|logout|--force|-P|my work')

  $env:FAKE_ATLAS_MODE = 'loggedout'
  $r = Invoke-Atlas $exe @('auth', 'whoami')
  Equal '실행: 실패 코드' $r.Exit 1
  True  '실행: 오류 글' ($r.Err -match 'not logged in')

  $env:FAKE_ATLAS_MODE = 'hang'
  $sw = [Diagnostics.Stopwatch]::StartNew()
  $r = Invoke-Atlas $exe @('projects', 'list') -TimeoutSec 3
  True '응답 없으면 시간 초과' ($r.TimedOut -and $sw.Elapsed.TotalSeconds -lt 20)
  Start-Sleep -Milliseconds 500
  True '남은 프로세스 없음' (@(Get-Process atlas -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $exe }).Count -eq 0)
} finally {
  Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

Finish-Test
