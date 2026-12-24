# 대시보드 서버를 숨김 창으로 띄우고 화면이 실제로 열렸는지 기다립니다.
# 종료 코드: 0 열림 / 1 실패(부른 bat 이 검은 창으로 이어갑니다)
param([string]$Screen = 'home', [int]$TimeoutSec = 30, [string]$Browser, [string]$SearchPath)
$ErrorActionPreference = 'Stop'
try {
  if (-not (Test-Path -LiteralPath (Join-Path $PSScriptRoot 'dashboard.html'))) { exit 1 }
  $dir = Join-Path ([IO.Path]::GetTempPath()) ('mdbkit-dash-' + [Guid]::NewGuid().ToString('N'))
  [void](New-Item -ItemType Directory -Path $dir)
  $env:DASH_DIR = $dir
  $env:KIT_DIR = Split-Path (Split-Path $PSScriptRoot)
  $env:KIT_SCREEN = $Screen
  $a = '-NoProfile -ExecutionPolicy Bypass -File "' + (Join-Path $PSScriptRoot 'dash_server.ps1') + '"'
  if ($Browser) { $a += " -Browser `"$Browser`"" }
  if ($SearchPath) { $a += " -SearchPath `"$SearchPath`"" }
  $p = Start-Process powershell.exe -ArgumentList $a -WindowStyle Hidden -PassThru

  $until = (Get-Date).AddSeconds($TimeoutSec)
  while ((Get-Date) -lt $until) {
    if (Test-Path -LiteralPath (Join-Path $dir 'ready')) { exit 0 }
    if ((Test-Path -LiteralPath (Join-Path $dir 'fail')) -or $p.HasExited) { exit 1 }
    Start-Sleep -Milliseconds 200
  }
  # 시간 안에 안 열렸으면, 나중에 창이 뜨지 않도록 서버를 끝냅니다.
  [IO.File]::WriteAllText((Join-Path $dir 'abort'), '1')
  exit 1
} catch {
  exit 1
}
