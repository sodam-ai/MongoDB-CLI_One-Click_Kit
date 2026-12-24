# 모든 test_*.ps1 을 따로따로 실행합니다. 마지막 줄이 "FAIL 0" 이면 통과.
param([string]$Filter = 'test_*.ps1')
# 시험이 사용자 폴더를 임시로 바꾸면 PowerShell 이 모듈 캐시를 현재 폴더에 만듭니다. 위치를 고정합니다.
$env:PSModuleAnalysisCachePath = Join-Path ([IO.Path]::GetTempPath()) 'mdbkit_modulecache'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)
$failed = 0
foreach ($t in (Get-ChildItem $PSScriptRoot -Filter $Filter | Sort-Object Name)) {
  Write-Host "== $($t.Name)"
  $out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $t.FullName 2>&1)
  $code = $LASTEXITCODE
  $out | ForEach-Object { Write-Host "$_" }
  # 중간에 멈춘 시험(요약 줄 없음)도 실패로 센다.
  if ($code -ne 0 -or -not ($out -match ' pass, \d+ fail')) { $failed++ }
}
Write-Host "FAIL $failed"
exit $failed
