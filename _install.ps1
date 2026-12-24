# MongoDB Atlas CLI - No-Admin Installer (관리자 권한 없이 설치)
# 사용자 폴더에 atlas.exe를 두고 PATH에 등록합니다. UAC(예/아니오) 팝업이 뜨지 않습니다.
$ErrorActionPreference = 'Stop'
try { chcp 949 > $null; [Console]::OutputEncoding = [System.Text.Encoding]::GetEncoding(949) } catch {}
$ProgressPreference = 'SilentlyContinue'

. (Join-Path $PSScriptRoot '_common.ps1')
$Paths  = Get-KitPaths
$BinDir = $Paths.BinDir
$Exe    = $Paths.Exe
$Fallback    = '1.56.0'

function Line($s){ Write-Host $s }

Line '============================================================'
Line '   MongoDB Atlas CLI - 설치 (관리자 권한 불필요 / no admin)'
Line '============================================================'
Line "   설치 위치 (Install to): $BinDir"
Line ''

# --- 0) 인터넷 빠른 확인 -------------------------------------------------
Line '[준비] 인터넷 확인 중... (Checking internet)'
try {
  $null = [System.Net.Dns]::GetHostEntry('fastdl.mongodb.org')
} catch {
  Line '[X] 인터넷에 연결되지 않은 것 같습니다. 연결 후 다시 시도하세요.'
  Line '    (No internet. Please connect and try again.)'
  exit 3
}

# --- 1) 최신 버전 찾기 ---------------------------------------------------
Line '[1/5] 최신 버전 확인 중... (Finding latest version)'
$ver = Get-LatestAtlasVersion
if (-not $ver) { $ver = $Fallback; Line "    (확인 실패 - 안전한 기본 버전 $Fallback 사용)" }
Line "    버전 (version): $ver"

# --- 2) 다운로드 ---------------------------------------------------------
Line '[2/5] 내려받는 중... 약 17 MB (Downloading)'
$tmp = Join-Path $env:TEMP ('atlascli_dl_' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp -Force | Out-Null
$zip = Join-Path $tmp 'atlas.zip'
$url = "https://fastdl.mongodb.org/mongocli/mongodb-atlas-cli_${ver}_windows_x86_64.zip"
function Get-Zip($u,$out){ Invoke-WebRequest -Uri $u -OutFile $out -UseBasicParsing -TimeoutSec 600 }
try {
  Get-Zip $url $zip
} catch {
  if ($ver -ne $Fallback) {
    Line "    다시 시도 (retry with $Fallback)..."
    $ver = $Fallback
    $url = "https://fastdl.mongodb.org/mongocli/mongodb-atlas-cli_${ver}_windows_x86_64.zip"
    try { Get-Zip $url $zip } catch { Line '[X] 다운로드 실패. 인터넷을 확인하세요. (Download failed.)'; Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue; exit 3 }
  } else {
    Line '[X] 다운로드 실패. 인터넷을 확인하세요. (Download failed.)'; Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue; exit 3
  }
}

# --- 다운로드 검증 (진짜 zip 인지) --------------------------------------
if (-not (Test-Path $zip) -or (Get-Item $zip).Length -lt 1MB) {
  Line '[X] 받은 파일이 너무 작습니다. (Downloaded file too small.)'; Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue; exit 3
}
$head = [System.IO.File]::ReadAllBytes($zip)[0..1]
if (-not ($head[0] -eq 0x50 -and $head[1] -eq 0x4B)) {
  Line '[X] 올바른 zip 파일이 아닙니다. (Not a valid zip.)'; Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue; exit 3
}

# --- 3) 압축 풀기 --------------------------------------------------------
Line '[3/5] 압축 푸는 중... (Extracting)'
$ex = Join-Path $tmp 'x'
try { Expand-Archive -Path $zip -DestinationPath $ex -Force }
catch {
  Line '[X] 압축을 풀지 못했습니다. 디스크 공간을 확인하세요. (Could not extract.)'; Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue; exit 3
}
$src = Join-Path $ex 'bin\atlas.exe'
if (-not (Test-Path $src)) {
  Line '[X] 압축 안에 atlas.exe가 없습니다. (atlas.exe not found.)'; Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue; exit 3
}

# --- MongoDB 서명 확인 (아니면 복사도 실행도 하지 않음) -----------------
if (-not (Test-AtlasSignature $src)) {
  Line '[X] 내려받은 atlas.exe 의 MongoDB 서명을 확인하지 못해 설치하지 않았습니다. 잠시 뒤 다시 해 보세요.'
  Line '    (Could not verify the MongoDB signature. Nothing was installed.)'; Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue; exit 3
}

# --- 4) 내 폴더에 설치 (관리자 불필요) ----------------------------------
Line '[4/5] 내 사용자 폴더에 설치 중 (관리자 권한 없이)... (Installing, no admin)'
$rc = Install-KitExe $src $Exe
Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
if ($rc -ne 0) { exit $rc }

# --- 5) PATH 등록 (중복 없이) -------------------------------------------
Line '[5/5] 명령어로 쓰도록 PATH에 등록 중... (Adding to PATH)'
$old = Read-UserPath
$new = Add-PathEntry $old.Value $BinDir
if ($new.Changed) {
  Write-UserPath $new.Value $old.Kind
  Send-EnvironmentChanged
  Line '    PATH에 등록했습니다. (PATH updated.)'
  if ($new.Repaired) { Line '    붙어 있던 PATH 항목을 둘로 나눠 되돌렸습니다. (Repaired a glued PATH entry.)' }
} else {
  Line '    이미 등록되어 있습니다. (Already on PATH.)'
}
$env:Path = $env:Path + ';' + $BinDir

# --- 완료 ----------------------------------------------------------------
Line ''
Line '============================================================'
Line '   INSTALL FINISHED   설치 완료'
Line '============================================================'
Line "   설치된 버전 (version): $(Get-AtlasVersion (Invoke-Atlas $Exe @('--version') 30).Out)"
Line ''
Line "   설치 위치 (Installed at): $Exe"
Line '   다음 단계: 로그인하세요. (Next: log in)'
Line '   * 관리자 팝업 없이 설치되었습니다. (Installed with NO admin popup.)'
exit 0
