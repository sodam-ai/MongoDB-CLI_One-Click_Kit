# MongoDB Atlas CLI - No-Admin Uninstaller (관리자 권한 없이 제거)
$ErrorActionPreference = 'Stop'
try { chcp 949 > $null; [Console]::OutputEncoding = [System.Text.Encoding]::GetEncoding(949) } catch {}

$InstallRoot = Join-Path $env:LOCALAPPDATA 'Programs\MongoDBAtlasCLI'
$BinDir      = Join-Path $InstallRoot 'bin'
$Cfg         = Join-Path $env:USERPROFILE '.config\atlascli'

function Line($s){ Write-Host $s }

Line '============================================================'
Line '   MongoDB Atlas CLI - 제거 (관리자 권한 불필요 / no admin)'
Line '============================================================'

# --- 1) 설정 백업 (바탕화면) --------------------------------------------
Line '[1/4] 설정 백업 중... (Backing up settings)'
$backup = $null
if (Test-Path $Cfg) {
  $stamp  = Get-Date -Format 'yyyyMMdd-HHmmss'
  $backup = Join-Path ([Environment]::GetFolderPath('Desktop')) ("atlascli-backup-$stamp")
  try { Copy-Item $Cfg $backup -Recurse -Force; Line "    백업 위치(바탕화면): $backup" } catch { $backup = $null }
} else {
  Line '    백업할 설정이 없습니다. (No settings to back up.)'
}

# --- 2) 프로그램 폴더 삭제 ----------------------------------------------
Line '[2/4] 프로그램 폴더 삭제 중... (Removing program folder)'
if (Test-Path $InstallRoot) { Remove-Item $InstallRoot -Recurse -Force -ErrorAction SilentlyContinue; Line '    삭제 완료.' }
else { Line '    폴더가 없습니다. (Folder not found.)' }

# --- 3) PATH에서 제거 ----------------------------------------------------
Line '[3/4] PATH에서 제거 중... (Removing from PATH)'
$userPath = [Environment]::GetEnvironmentVariable('Path','User')
if ($userPath) {
  $parts = $userPath.Split(';') | Where-Object { $_ -ne '' -and $_ -ne $BinDir }
  [Environment]::SetEnvironmentVariable('Path', ($parts -join ';'), 'User')
  Line '    제거 완료.'
}

# --- 4) 설정 정리 --------------------------------------------------------
Line '[4/4] 남은 설정 정리 중... (Cleaning up settings)'
if (Test-Path $Cfg) { Remove-Item $Cfg -Recurse -Force -ErrorAction SilentlyContinue }

# --- 옛 MSI 설치 흔적 안내 (관리자 필요하므로 자동 삭제 안 함) ----------
$oldProgFiles = Join-Path $env:ProgramFiles 'MongoDB\MongoDB Atlas CLI'
if (Test-Path $oldProgFiles) {
  Line ''
  Line '   참고: 예전에 관리자로 설치한 버전이 남아 있습니다.'
  Line "   (An older admin-installed copy exists at: $oldProgFiles)"
  Line '   이건 Windows 설정 > 앱 에서 "MongoDB Atlas CLI"로 지울 수 있습니다.'
}

Line ''
Line '============================================================'
Line '   UNINSTALL FINISHED   제거 완료'
Line '============================================================'
if ($backup) { Line "   설정 백업: $backup" }
exit 0
