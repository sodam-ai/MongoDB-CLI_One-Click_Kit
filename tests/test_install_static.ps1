. (Join-Path $PSScriptRoot 'assert.ps1')
. (Join-Path $PSScriptRoot 'fake_atlas.ps1')
. (Join-Path $Root '_common.ps1')

# 설치 스크립트는 인터넷에서 내려받으므로 실행하지 않고, 본문과 복사 단계 함수만 확인한다.
$f = Join-Path $Root '_install.ps1'
$src = [IO.File]::ReadAllText($f)
True 'SetEnvironmentVariable 을 쓰지 않음' (-not ($src -match 'SetEnvironmentVariable'))
foreach ($n in 'Add-PathEntry', 'Write-UserPath', 'Install-KitExe') { True "$n 사용" ($src.Contains($n)) }
$errs = $null
[void][Management.Automation.Language.Parser]::ParseFile($f, [ref]$null, [ref]$errs)
True '구문 오류 없음' ($errs.Count -eq 0)

$tmp = New-TempDir
try {
  $fake = New-FakeAtlas (Join-Path $tmp 'src')
  $target = Join-Path $tmp 'inst\bin\atlas.exe'
  $env:FAKE_ATLAS_MODE = 'ok'
  Equal '설치 성공' (Install-KitExe $fake $target) 0

  $env:FAKE_ATLAS_MODE = 'hang'
  $p = Start-Process $target -ArgumentList 'projects' -PassThru -WindowStyle Hidden
  try {
    Start-Sleep -Milliseconds 800
    $env:FAKE_ATLAS_MODE = 'ok'
    Equal '실행 중이면 덮어쓰기 실패' (Install-KitExe $fake $target) 4
  } finally {
    Stop-Process -Id $p.Id -Force
    $p.WaitForExit()
  }

  Equal 'atlas 가 아니면 실패' (Install-KitExe "$env:SystemRoot\System32\whoami.exe" $target) 4
  True '실패하면 쓰던 atlas 가 그대로' (((Invoke-Atlas $target @('--version') 10).Out -join ' ') -match 'atlascli version: 1\.56\.0')
  True '실패해도 남는 파일 없음' (@(Get-ChildItem (Split-Path $target)).Count -eq 1)
  # 되돌리기에 실패해 깨진 파일과 .old 가 함께 남아도, 다시 시도가 .old 를 잃게 하면 안 된다
  $kept = Join-Path $tmp 'kept\bin\atlas.exe'
  [void](New-Item -ItemType Directory (Split-Path $kept) -Force)
  Copy-Item $fake "$kept.old"
  Copy-Item "$env:SystemRoot\System32\whoami.exe" $kept
  Equal '이어진 실패' (Install-KitExe "$env:SystemRoot\System32\whoami.exe" $kept) 4
  True '이어진 실패: 쓰던 atlas 를 잃지 않음' (((Invoke-Atlas $kept @('--version') 10).Out -join ' ') -match 'atlascli version: 1\.56\.0')

  $fresh = Join-Path $tmp 'fresh\bin\atlas.exe'
  Equal '첫 설치 실패' (Install-KitExe "$env:SystemRoot\System32\whoami.exe" $fresh) 4
  True '첫 설치 실패: 깨진 파일을 남기지 않음' (-not (Test-Path $fresh))
} finally {
  Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

Finish-Test
