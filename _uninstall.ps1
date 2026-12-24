# MongoDB Atlas CLI - No-Admin Uninstaller (관리자 권한 없이 제거)
# -Settings Auto(기본): 다른 atlas 가 없으면 설정·로그인까지 지움, 있으면 남김 / Remove / Keep
# 종료 코드: 0 완료 / 10 백업 실패 / 11 로그아웃 실패 / 12 지우지 못한 것이 있음
param([ValidateSet('Auto', 'Remove', 'Keep')][string]$Settings = 'Auto')
$ErrorActionPreference = 'Stop'
try { chcp 949 > $null; [Console]::OutputEncoding = [System.Text.Encoding]::GetEncoding(949) } catch {}
. (Join-Path $PSScriptRoot '_common.ps1')

function Line($s){ Write-Host $s }

$Paths  = Get-KitPaths
$others = Find-OtherAtlas (Get-AtlasSearchDirs) $Paths.BinDir
$remove = Resolve-RemoveSettings $Settings $others

Line '============================================================'
Line '   MongoDB Atlas CLI - 제거 (관리자 권한 불필요 / no admin)'
Line '============================================================'
if ($others.Count) {
  Line '   참고: 이 키트가 설치하지 않은 atlas 가 있습니다. 그것은 지우지 않습니다.'
  foreach ($o in $others) { Line "         $o" }
  Line '         (관리자로 설치한 것은 Windows 설정 > 앱 에서 지울 수 있습니다.)'
}
if ($remove) {
  Line '   설정을 바탕화면에 백업하고 로그아웃한 뒤 지웁니다.'
} else {
  Line '   설정과 로그인은 남기고 프로그램만 지웁니다.'
}
Line ''

$r = Invoke-KitUninstall $Paths ([Environment]::GetFolderPath('Desktop')) $remove

if ($r.Backup) {
  Line "   설정 백업: $($r.Backup)"
  Line '   * 백업 안에 비밀값이 있을 수 있으니 남에게 주지 마세요.'
  Line '   * Windows 보안 저장소의 로그인 정보는 백업되지 않아, 다시 쓰려면 다시 로그인해야 합니다.'
}
if ($r.PathRepaired) { Line '   붙어 있던 PATH 항목을 둘로 나눠 되돌렸습니다.' }

switch ($r.Code) {
  0 {
    if ($r.CredentialMayRemain) { Line '   참고: atlas 프로그램이 이미 없어 로그아웃은 하지 못했습니다. 보안 저장소에 로그인 정보가 남았을 수 있습니다.' }
    Line ''
    Line '============================================================'
    if ($remove) { Line '   UNINSTALL FINISHED   제거 완료' }
    else {
      Line '   UNINSTALL FINISHED   제거 완료 (설정 · 로그인은 남김)'
      Line '   다시 설치하면 남긴 설정 · 로그인으로 이어서 쓸 수 있습니다.'
    }
    Line '============================================================'
  }
  10 { Line '[X] 설정 백업에 실패해서 아무것도 지우지 않았습니다. 바탕화면 여유 공간을 확인하세요.' }
  11 {
    Line "[X] 로그아웃에 실패해서 아무것도 지우지 않았습니다. 실패한 프로필: $($r.FailedProfiles -join ', ')"
    Line '    (다른 프로필은 이미 로그아웃되었을 수 있습니다. 인터넷을 확인하고 다시 해 보세요.)'
  }
  12 {
    Line '[X] 지우지 못한 것이 있습니다. atlas 창을 모두 닫고 다시 해 보세요.'
    foreach ($l in $r.Leftover) { Line "      남음: $l" }
  }
}
exit $r.Code
