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
} finally {
  Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

Finish-Test
