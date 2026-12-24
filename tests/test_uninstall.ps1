. (Join-Path $PSScriptRoot 'assert.ps1')
. (Join-Path $PSScriptRoot 'fake_atlas.ps1')
. (Join-Path $Root '_common.ps1')

# 실제 설치·설정·PATH 는 건드리지 않는다: 임시 폴더 + 가짜 atlas + 시험 전용 레지스트리 키.
$k = 'Software\MdbKitTest'
$temps = @()

function New-Case {
  $t = New-TempDir
  $script:temps += $t
  $env:LOCALAPPDATA = "$t\local"
  $env:APPDATA = "$t\roaming"
  $env:USERPROFILE = "$t\user"
  $env:FAKE_ATLAS_LOG = "$t\atlas.log"
  $env:FAKE_ATLAS_MODE = 'ok'
  $p = Get-KitPaths
  [void](New-FakeAtlas $p.BinDir)
  foreach ($c in $p.ConfigDirs) {
    [void](New-Item -ItemType Directory $c -Force)
    Set-Content "$c\config.toml" 'x'
  }
  Write-UserPath "C:\A;$($p.BinDir)" ([Microsoft.Win32.RegistryValueKind]::ExpandString) -SubKey $k
  @{ Tmp = $t; Paths = $p; Backup = "$t\desk" }
}
function Uninstall($c, [bool]$Remove) {
  Invoke-KitUninstall -Paths $c.Paths -BackupRoot $c.Backup -RemoveSettings $Remove -EnvSubKey $k
}
function Log-Text { if (Test-Path $env:FAKE_ATLAS_LOG) { (Get-Content $env:FAKE_ATLAS_LOG) -join "`n" } else { '' } }
function Untouched($c, [string]$Name) {
  True "$Name : 프로그램 그대로" (Test-Path $c.Paths.Exe)
  True "$Name : 설정 그대로" ((Test-Path "$($c.Paths.ConfigDirs[0])\config.toml") -and (Test-Path "$($c.Paths.ConfigDirs[1])\config.toml"))
  Equal "$Name : PATH 그대로" (Read-UserPath -SubKey $k).Value "C:\A;$($c.Paths.BinDir)"
}

try {
  [void](New-Item "HKCU:\$k" -Force)

  $c = New-Case
  $r = Uninstall $c $true
  Equal '삭제: 코드' $r.Code 0
  True  '삭제: 프로그램 없음' (-not (Test-Path $c.Paths.InstallRoot))
  True  '삭제: 설정 두 곳 없음' (-not (Test-Path $c.Paths.ConfigDirs[0]) -and -not (Test-Path $c.Paths.ConfigDirs[1]))
  True  '삭제: 백업에 두 설정' ((Test-Path "$($r.Backup)\appdata\config.toml") -and (Test-Path "$($r.Backup)\dotconfig\config.toml"))
  True  '삭제: 모든 프로필 로그아웃' ((Log-Text) -match '-P\|default' -and (Log-Text) -match '-P\|work')
  Equal '삭제: PATH 에서 빠짐' (Read-UserPath -SubKey $k).Value 'C:\A'

  $c = New-Case
  $r = Uninstall $c $false
  Equal '유지: 코드' $r.Code 0
  True  '유지: 설정 남음' (Test-Path "$($c.Paths.ConfigDirs[0])\config.toml")
  True  '유지: 로그아웃 안 함' (-not ((Log-Text) -match 'logout'))
  True  '유지: 프로그램 없음' (-not (Test-Path $c.Paths.InstallRoot))

  $c = New-Case
  $env:FAKE_ATLAS_MODE = 'noheader'
  $r = Uninstall $c $true
  Equal '프로필 목록 형식이 다름: 코드' $r.Code 11
  Untouched $c '프로필 목록 형식이 다름'

  $c = New-Case
  Set-Content $c.Backup 'not a folder'
  $r = Uninstall $c $true
  Equal '백업 실패: 코드' $r.Code 10
  Untouched $c '백업 실패'
  True  '백업 실패: 로그아웃 안 함' (-not ((Log-Text) -match 'logout'))

  $c = New-Case
  $env:FAKE_ATLAS_MODE = 'logoutfail'
  $r = Uninstall $c $true
  Equal '로그아웃 실패: 코드' $r.Code 11
  Equal '로그아웃 실패: 프로필' ($r.FailedProfiles -join ',') 'work'
  Untouched $c '로그아웃 실패'

  $c = New-Case
  $env:FAKE_ATLAS_MODE = 'hang'
  $proc = Start-Process $c.Paths.Exe -ArgumentList 'projects' -PassThru -WindowStyle Hidden
  try {
    Start-Sleep -Milliseconds 800
    $env:FAKE_ATLAS_MODE = 'ok'
    $r = Uninstall $c $true
    Equal '실행 중: 코드' $r.Code 12
    Untouched $c '실행 중'
  } finally { Stop-Process -Id $proc.Id -Force; $proc.WaitForExit() }

  $c = New-Case
  $lock = [IO.File]::Open("$($c.Paths.InstallRoot)\held.txt", 'OpenOrCreate', 'ReadWrite', 'None')
  try {
    $r = Uninstall $c $false
    Equal '지우지 못함: 코드' $r.Code 12
    True  '지우지 못함: 남은 것 알림' ($r.Leftover -contains $c.Paths.InstallRoot)
    Equal '지우지 못함: PATH 그대로' (Read-UserPath -SubKey $k).Value "C:\A;$($c.Paths.BinDir)"
  } finally { $lock.Close() }

  $c = New-Case
  Remove-Item $c.Paths.InstallRoot -Recurse -Force
  $r = Uninstall $c $true
  Equal '반쪽 설치: 코드' $r.Code 0
  True  '반쪽 설치: 로그인 남을 수 있음' $r.CredentialMayRemain
  True  '반쪽 설치: 설정 정리' (-not (Test-Path $c.Paths.ConfigDirs[0]))

  True  '자동: 다른 atlas 있으면 남김' (-not (Resolve-RemoveSettings 'Auto' @('C:\x\atlas.exe')))
  True  '자동: 없으면 삭제' (Resolve-RemoveSettings 'Auto' @())
  True  'Remove' (Resolve-RemoveSettings 'Remove' @('C:\x\atlas.exe'))
  True  'Keep' (-not (Resolve-RemoveSettings 'Keep' @()))

  $u = [IO.File]::ReadAllText((Join-Path $Root '_uninstall.ps1'))
  True '제거 스크립트는 공용 함수를 씀' ($u.Contains('Invoke-KitUninstall') -and -not ($u -match 'SetEnvironmentVariable|\.config\\atlascli'))
  $b = [Text.Encoding]::GetEncoding(949).GetString([IO.File]::ReadAllBytes((Join-Path $Root 'UNINSTALL.bat')))
  True 'UNINSTALL.bat 은 글자 입력을 받지 않음' (-not ($b -match 'set /p') -and $b.Contains('choice /c YN'))
} finally {
  Remove-Item "HKCU:\$k" -Recurse -Force -ErrorAction SilentlyContinue
  foreach ($t in $temps) { Remove-Item $t -Recurse -Force -ErrorAction SilentlyContinue }
}

Finish-Test
