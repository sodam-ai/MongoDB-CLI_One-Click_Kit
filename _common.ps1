# MongoDB Atlas CLI 키트 - 공용 함수 (설치 / 제거 / 대시보드가 함께 씁니다)
# 이 파일은 읽어 들이기만 해서는 아무것도 바꾸지 않습니다.

# ---------------------------------------------------------------- PATH

# PATH 문자열을 항목 목록으로. 항목이 1개여도 배열로 돌려줍니다.
# (배열이 아니면 "+" 가 글자 이어붙이기가 되어 PATH 가 깨집니다.)
function Split-PathValue([string]$Value) {
  $parts = @(@($Value -split ';') | Where-Object { $_.Trim() -ne '' })
  return ,$parts
}

# 비교용 모양: %변수% 를 풀고, 끝의 \ 와 대소문자 차이를 무시합니다.
function Get-PathKey([string]$Path) {
  [Environment]::ExpandEnvironmentVariables($Path.Trim()).TrimEnd('\').ToLowerInvariant()
}

# 예전 설치 스크립트가 "앞 경로 + 우리 경로" 를 붙여 버린 항목을 둘로 나눕니다.
function Repair-GluedPath([string[]]$Parts, [string]$BinDir) {
  $bin = $BinDir.TrimEnd('\')
  $out = New-Object System.Collections.Generic.List[string]
  $repaired = $false
  foreach ($p in $Parts) {
    $rest = $p.Trim().TrimEnd('\')
    $glued = $false
    while ($rest.Length -gt $bin.Length -and $rest.EndsWith($bin, [StringComparison]::OrdinalIgnoreCase)) {
      $rest = $rest.Substring(0, $rest.Length - $bin.Length).TrimEnd('\')
      $glued = $true
    }
    if (-not $glued) { $out.Add($p); continue }
    $repaired = $true
    if ($rest -and (Get-PathKey $rest) -ne (Get-PathKey $bin)) { $out.Add($rest) }
    $out.Add($bin)
  }
  if ($repaired) {
    # 나누면서 생긴 우리 경로 중복은 하나만 남깁니다.
    $seen = $false
    $key = Get-PathKey $bin
    $dedup = New-Object System.Collections.Generic.List[string]
    foreach ($p in $out) {
      if ((Get-PathKey $p) -eq $key) { if ($seen) { continue }; $seen = $true }
      $dedup.Add($p)
    }
    $out = $dedup
  }
  @{ Parts = [string[]]$out.ToArray(); Repaired = $repaired }
}

function Add-PathEntry([string]$Value, [string]$BinDir) {
  $r = Repair-GluedPath (Split-PathValue $Value) $BinDir
  $key = Get-PathKey $BinDir
  $has = @($r.Parts | Where-Object { (Get-PathKey $_) -eq $key }).Count -gt 0
  if ($has -and -not $r.Repaired) { return @{ Value = $Value; Changed = $false; Repaired = $false } }
  $parts = @($r.Parts)
  if (-not $has) { $parts += $BinDir }
  @{ Value = ($parts -join ';'); Changed = $true; Repaired = $r.Repaired }
}

function Remove-PathEntry([string]$Value, [string]$BinDir) {
  $r = Repair-GluedPath (Split-PathValue $Value) $BinDir
  $key = Get-PathKey $BinDir
  $keep = @($r.Parts | Where-Object { (Get-PathKey $_) -ne $key })
  if ($keep.Count -eq $r.Parts.Count -and -not $r.Repaired) {
    return @{ Value = $Value; Changed = $false; Repaired = $false }
  }
  @{ Value = ($keep -join ';'); Changed = $true; Repaired = $r.Repaired }
}

# 사용자 PATH 를 %변수% 를 풀지 않은 그대로 읽습니다.
function Read-UserPath([string]$SubKey = 'Environment') {
  $empty = @{ Value = ''; Kind = [Microsoft.Win32.RegistryValueKind]::ExpandString }
  $k = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($SubKey)
  if (-not $k) { return $empty }
  try {
    $v = $k.GetValue('Path', $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
    if ($null -eq $v) { return $empty }
    @{ Value = [string]$v; Kind = $k.GetValueKind('Path') }
  } finally { $k.Close() }
}

function Write-UserPath([string]$Value, [Microsoft.Win32.RegistryValueKind]$Kind, [string]$SubKey = 'Environment') {
  $k = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($SubKey)
  try { $k.SetValue('Path', $Value, $Kind) } finally { $k.Close() }
}

# 새로 여는 창이 바뀐 PATH 를 알 수 있게 Windows 에 알립니다. 실패해도 재로그인하면 반영됩니다.
function Send-EnvironmentChanged {
  try {
    if (-not ('MdbKit.Native' -as [type])) {
      Add-Type -Namespace MdbKit -Name Native -MemberDefinition '[DllImport("user32.dll", SetLastError = true, CharSet = CharSet.Auto)] public static extern IntPtr SendMessageTimeout(IntPtr hWnd, uint Msg, UIntPtr wParam, string lParam, uint fuFlags, uint uTimeout, out UIntPtr lpdwResult);'
    }
    $res = [UIntPtr]::Zero
    [void][MdbKit.Native]::SendMessageTimeout([IntPtr]0xffff, 0x1A, [UIntPtr]::Zero, 'Environment', 2, 5000, [ref]$res)
  } catch {}
}

# ---------------------------------------------------------------- 판별

function Get-KitPaths {
  $root = Join-Path $env:LOCALAPPDATA 'Programs\MongoDBAtlasCLI'
  $bin = Join-Path $root 'bin'
  @{
    InstallRoot = $root
    BinDir      = $bin
    Exe         = Join-Path $bin 'atlas.exe'
    # atlas 의 실제 설정 위치는 %APPDATA%\atlascli. 뒤의 것은 예전 키트가 안내하던 위치.
    ConfigDirs  = @((Join-Path $env:APPDATA 'atlascli'), (Join-Path $env:USERPROFILE '.config\atlascli'))
  }
}

# "atlas --version" 출력에서 버전 숫자만. (마지막 줄은 "compiler: gc" 입니다.)
function Get-AtlasVersion([string[]]$Lines) {
  foreach ($l in $Lines) { if ($l -match '^\s*atlascli version:\s*(\d+\.\d+\.\d+)') { return $Matches[1] } }
  $null
}

# 다른 atlas 를 찾아볼 폴더: PATH 와 옛 설치 위치(32비트 Program Files 포함).
function Get-AtlasSearchDirs {
  $dirs = @()
  foreach ($scope in 'Machine', 'User') {
    $v = [Environment]::GetEnvironmentVariable('Path', $scope)
    if ($v) { $dirs += Split-PathValue $v }
  }
  foreach ($pf in @($env:ProgramFiles, ${env:ProgramFiles(x86)})) {
    if ($pf) {
      $dirs += (Join-Path $pf 'MongoDB Atlas CLI')
      $dirs += (Join-Path $pf 'MongoDB\MongoDB Atlas CLI')
    }
  }
  return ,$dirs
}

function Find-OtherAtlas([string[]]$SearchDirs, [string]$KitBinDir) {
  $kit = Get-PathKey $KitBinDir
  $seen = @{}
  $found = @()
  foreach ($d in $SearchDirs) {
    if (-not $d) { continue }
    try {
      $dir = [Environment]::ExpandEnvironmentVariables($d.Trim().Trim('"'))
      $key = Get-PathKey $dir
      if (-not $key -or $key -eq $kit -or $seen[$key]) { continue }
      $seen[$key] = $true
      $exe = Join-Path $dir 'atlas.exe'
      if (Test-Path -LiteralPath $exe -PathType Leaf) { $found += $exe }
    } catch {}   # PATH 의 이상한 항목 하나 때문에 전체가 멈추지 않게
  }
  return ,$found
}

# "atlas config list" 출력에서 프로필 이름. 머리줄 앞의 안내 글은 버립니다.
function Get-AtlasProfiles([string[]]$Lines) {
  $all = @($Lines | ForEach-Object { ([string]$_).Trim() } | Where-Object { $_ })
  $head = [Array]::IndexOf([string[]]$all, 'PROFILE NAME')
  $names = @()
  if ($head -ge 0 -and $head -lt $all.Count - 1) { $names = @($all[($head + 1)..($all.Count - 1)]) }
  return ,$names
}

# "atlas config describe default -o json" 에서 기본 프로젝트 ID.
function Get-DefaultProject([string]$Json) {
  try { $o = $Json | ConvertFrom-Json } catch { return $null }
  if ($o -and ([string]$o.project_id) -match '^[0-9a-f]{24}\z') { return [string]$o.project_id }
  $null
}

function Get-LatestAtlasVersion {
  try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $req = [System.Net.HttpWebRequest]::Create('https://github.com/mongodb/mongodb-atlas-cli/releases/latest')
    $req.UserAgent = 'atlas-cli-installer'
    $req.AllowAutoRedirect = $false
    $req.Timeout = 20000
    $resp = $req.GetResponse()
    $loc = $resp.Headers['Location']
    $resp.Close()
    if ($loc -match 'v(\d+\.\d+\.\d+)') { return $Matches[1] }
  } catch {}
  $null
}

# ---------------------------------------------------------------- 실행

# Windows 명령줄 규칙에 맞게 인자 하나를 감쌉니다.
function ConvertTo-Argument([string]$a) {
  if ($a -notmatch '[\s"]' -and $a -ne '') { return $a }
  '"' + (($a -replace '(\\*)"', '$1$1\"') -replace '(\\+)$', '$1$1') + '"'
}

# atlas 를 입력 없이 실행합니다. 시간 안에 안 끝나면 끝내고 TimedOut 으로 알립니다.
function Invoke-Atlas([string]$Exe, [string[]]$Arguments, [int]$TimeoutSec = 60) {
  $psi = New-Object Diagnostics.ProcessStartInfo
  $psi.FileName = $Exe
  $psi.Arguments = (@($Arguments | ForEach-Object { ConvertTo-Argument $_ }) -join ' ')
  $psi.UseShellExecute = $false
  $psi.CreateNoWindow = $true
  $psi.RedirectStandardInput = $true
  $psi.RedirectStandardOutput = $true
  $psi.RedirectStandardError = $true
  $psi.StandardOutputEncoding = New-Object Text.UTF8Encoding($false)
  $psi.StandardErrorEncoding = New-Object Text.UTF8Encoding($false)
  try { $p = [Diagnostics.Process]::Start($psi) }
  catch { return @{ Exit = -1; Out = @(); Err = $_.Exception.Message; TimedOut = $false } }
  $p.StandardInput.Close()
  $out = $p.StandardOutput.ReadToEndAsync()
  $err = $p.StandardError.ReadToEndAsync()
  $timedOut = -not $p.WaitForExit($TimeoutSec * 1000)
  if ($timedOut) {
    Start-Process "$env:SystemRoot\System32\taskkill.exe" -ArgumentList "/T /F /PID $($p.Id)" -WindowStyle Hidden -Wait
    [void]$p.WaitForExit(5000)
  }
  $text = if ($out.Wait(5000)) { $out.Result } else { '' }
  $errText = if ($err.Wait(5000)) { $err.Result } else { '' }
  $code = if ($timedOut) { -1 } else { $p.ExitCode }
  $p.Dispose()
  @{ Exit = $code; Out = [string[]]@($text -split "`r?`n" | Where-Object { $_ -ne '' }); Err = $errText.Trim(); TimedOut = $timedOut }
}

# ---------------------------------------------------------------- 설치

# 내려받은 atlas.exe 가 MongoDB 가 서명한 그대로인지, 실행하기 전에 확인합니다. 확인하지 못하면 거짓.
function Test-AtlasSignature([string]$Path, [string]$Publisher = 'MongoDB, Inc.') {
  try {
    # PowerShell 7 창에서 실행하면 모듈 경로가 섞여 자동으로 못 읽는 일이 있어 직접 읽는다
    Import-Module (Join-Path $PSHOME 'Modules\Microsoft.PowerShell.Security') -ErrorAction Stop
    $s = Get-AuthenticodeSignature -LiteralPath $Path -ErrorAction Stop
    $name = $s.SignerCertificate.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName, $false)
    return ($s.Status -eq 'Valid' -and $name -ceq $Publisher)
  } catch { return $false }
}

# 새 atlas.exe 를 제자리에 놓고 실제로 실행되는지 확인합니다. 0 = 성공, 4 = 실패.
# 실패하면 쓰던 파일을 되돌립니다. (처음 설치였다면 깨진 파일을 남기지 않습니다.)
function Install-KitExe([string]$Source, [string]$Target) {
  $old = "$Target.old"
  try {
    [void](New-Item -ItemType Directory -Path (Split-Path $Target) -Force -ErrorAction Stop)
    # 지난번에 되돌리지 못해 .old 가 남아 있으면, 지금 파일이 실행될 때만 덮어쓴다 (깨진 파일이 정상 백업을 덮지 않게)
    if ((Test-Path -LiteralPath $Target) -and (-not (Test-Path -LiteralPath $old) -or
        (Get-AtlasVersion (Invoke-Atlas $Target @('--version') 20).Out))) {
      Copy-Item -LiteralPath $Target -Destination $old -Force -ErrorAction Stop
    }
    Copy-Item -LiteralPath $Source -Destination $Target -Force -ErrorAction Stop
  } catch {
    # 반쯤 덮어쓴 경우에만 되돌리기가 필요하다. 파일이 잠겨 있으면 원래 것이 그대로라 실패해도 된다.
    # 되돌리기에 성공했을 때만 백업을 지운다.
    if (Test-Path -LiteralPath $old) {
      try { Copy-Item -LiteralPath $old -Destination $Target -Force; Remove-Item -LiteralPath $old -Force } catch {}
    }
    Write-Host '[X] atlas 파일을 바꾸지 못했습니다. atlas 창을 모두 닫고 다시 실행하세요.'
    Write-Host '    (Close every atlas window and try again.)'
    return 4
  }
  $r = Invoke-Atlas $Target @('--version') 30
  if (-not (Get-AtlasVersion $r.Out)) {
    try {
      if (Test-Path -LiteralPath $old) { Move-Item -LiteralPath $old -Destination $Target -Force }
      else { Remove-Item -LiteralPath $Target -Force }
    } catch {}
    Write-Host '[X] 설치한 atlas 가 실행되지 않습니다. 백신이 막았는지 확인하세요.'
    Write-Host '    (The installed atlas.exe did not run. Check your antivirus.)'
    return 4
  }
  try { if (Test-Path -LiteralPath $old) { Remove-Item -LiteralPath $old -Force } } catch {}
  return 0
}

# ---------------------------------------------------------------- 제거

function Resolve-RemoveSettings([string]$Mode, [string[]]$OtherAtlas) {
  if ($Mode -eq 'Remove') { return $true }
  if ($Mode -eq 'Keep') { return $false }
  # 다른 atlas 가 있으면 설정·로그인을 함께 쓰므로 남깁니다.
  return (@($OtherAtlas | Where-Object { $_ }).Count -eq 0)
}

function Test-ExeRunning([string]$Exe) {
  @(Get-Process -Name atlas -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $Exe }).Count -gt 0
}

# 키트 제거. Code: 0 완료 / 10 백업 실패 / 11 로그아웃 실패 / 12 지우지 못한 것이 있음
# 10·11 은 아무것도 지우기 전에 멈춥니다.
function Invoke-KitUninstall($Paths, [string]$BackupRoot, [bool]$RemoveSettings, [string]$EnvSubKey = 'Environment') {
  $r = @{ Code = 0; Backup = $null; FailedProfiles = @(); CredentialMayRemain = $false; Leftover = @(); PathRepaired = $false }
  if (Test-ExeRunning $Paths.Exe) { $r.Code = 12; $r.Leftover = @($Paths.Exe); return $r }

  if ($RemoveSettings) {
    # 1) 백업
    $configs = @($Paths.ConfigDirs | Where-Object { Test-Path -LiteralPath $_ })
    if ($configs.Count) {
      $dest = Join-Path $BackupRoot ('atlascli-backup-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
      try {
        [void](New-Item -ItemType Directory -Path $dest -Force -ErrorAction Stop)
        foreach ($c in $configs) {
          $name = if ($c -eq $Paths.ConfigDirs[0]) { 'appdata' } else { 'dotconfig' }
          Copy-Item -LiteralPath $c -Destination (Join-Path $dest $name) -Recurse -Force -ErrorAction Stop
        }
      } catch { $r.Code = 10; return $r }
      $r.Backup = $dest
    }
    # 2) 로그아웃 (프로그램이 있어야 보안 저장소의 로그인 정보를 지울 수 있음)
    if (Test-Path -LiteralPath $Paths.Exe) {
      $list = Invoke-Atlas $Paths.Exe @('config', 'list') 30
      # 머리줄이 없으면 목록 형식을 모르는 것이므로, 로그아웃을 건너뛰고 지우지 않는다
      $known = @($list.Out | ForEach-Object { ([string]$_).Trim() }) -contains 'PROFILE NAME'
      if ($list.Exit -ne 0 -or -not $known) { $r.Code = 11; $r.FailedProfiles = @('(프로필 목록을 읽지 못함)'); return $r }
      foreach ($name in (Get-AtlasProfiles $list.Out)) {
        $o = Invoke-Atlas $Paths.Exe @('auth', 'logout', '--force', '-P', $name) 60
        if ($o.Exit -ne 0) { $r.FailedProfiles += $name }
      }
      if ($r.FailedProfiles.Count) { $r.Code = 11; return $r }
    } else {
      $r.CredentialMayRemain = $true
    }
  }

  # 3) 프로그램 폴더
  if (Test-Path -LiteralPath $Paths.InstallRoot) {
    Remove-Item -LiteralPath $Paths.InstallRoot -Recurse -Force -ErrorAction SilentlyContinue
    if (Test-Path -LiteralPath $Paths.InstallRoot) { $r.Code = 12; $r.Leftover = @($Paths.InstallRoot); return $r }
  }

  # 4) PATH
  $old = Read-UserPath -SubKey $EnvSubKey
  $new = Remove-PathEntry $old.Value $Paths.BinDir
  if ($new.Changed) {
    Write-UserPath $new.Value $old.Kind -SubKey $EnvSubKey
    $r.PathRepaired = $new.Repaired
    if ($EnvSubKey -eq 'Environment') { Send-EnvironmentChanged }
  }

  # 5) 설정
  if ($RemoveSettings) {
    foreach ($c in $Paths.ConfigDirs) {
      if (Test-Path -LiteralPath $c) {
        Remove-Item -LiteralPath $c -Recurse -Force -ErrorAction SilentlyContinue
        if (Test-Path -LiteralPath $c) { $r.Code = 12; $r.Leftover += $c }
      }
    }
  }
  return $r
}

# bat 파일을 cmd 로 실행할 때의 인자. 경로의 공백·괄호·&·! 가 그대로 전달되게 감쌉니다.
function Get-BatArguments([string]$Bat, [string]$Arguments) {
  "/d /v:off /c `"`"$Bat`" $Arguments`""
}
