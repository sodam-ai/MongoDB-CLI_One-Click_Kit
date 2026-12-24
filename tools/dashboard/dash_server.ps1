# MongoDB Atlas CLI 키트 - 대시보드 서버. 이 PC(127.0.0.1) 안에서만 돕니다.
# _dashboard.bat 이 환경변수 DASH_DIR(작업 폴더), KIT_DIR(키트 폴더), KIT_SCREEN 을 주고 실행합니다.
param([string]$Browser, [string]$SearchPath, [int]$QueryTimeoutSec = 60)

$ErrorActionPreference = 'Stop'
$dir = $env:DASH_DIR
$kit = $env:KIT_DIR
if (-not $kit) { $kit = Split-Path (Split-Path $PSScriptRoot) }
$screen = $env:KIT_SCREEN
if (@('home', 'install', 'uninstall') -notcontains $screen) { $screen = 'home' }
. (Join-Path $kit '_common.ps1')

$script:child = $null
$script:childLog = $null
$script:runSeq = 0
$script:mutex = $null
$script:auto = $false
$script:act = $null
$script:settings = $null
$script:lastPing = Get-Date
$script:lastTick = Get-Date
$script:byeAt = $null
$script:window = $null
$script:quit = $false
$script:listener = $null

function Write-Mark([string]$Name, [string]$Text) {
  try { [IO.File]::WriteAllText((Join-Path $dir $Name), $Text) } catch {}
}

function Find-Browser {
  # Edge 를 먼저(윈도우에 기본으로 있음), 없으면 Chrome.
  foreach ($rel in 'Microsoft\Edge\Application\msedge.exe', 'Google\Chrome\Application\chrome.exe') {
    foreach ($base in @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA)) {
      if (-not $base) { continue }
      $p = Join-Path $base $rel
      if (Test-Path -LiteralPath $p) { return $p }
    }
  }
  return $null
}

# ---------------------------------------------------------------- 상태

function Get-Others {
  $dirs = if ($SearchPath) { Split-PathValue $SearchPath } else { Get-AtlasSearchDirs }
  Find-OtherAtlas $dirs (Get-KitPaths).BinDir
}

# 키트가 설치한 atlas, 없으면 다른 atlas.
function Get-AtlasExe {
  $k = (Get-KitPaths).Exe
  if (Test-Path -LiteralPath $k) { return $k }
  $o = Get-Others
  if ($o.Count) { return $o[0] }
  return $null
}

function Test-Running { return ($script:child -ne $null -and -not $script:child.HasExited) }

# 작업이 끝났으면 잠금을 풉니다.
function Update-Run {
  if ($script:mutex -and -not (Test-Running)) {
    try { $script:mutex.ReleaseMutex() } catch {}
    $script:mutex.Dispose()
    $script:mutex = $null
  }
}

function Get-State {
  $exe = Get-AtlasExe
  $others = Get-Others
  $o = @{
    installed = [bool]$exe; kit = [bool](Test-Path -LiteralPath (Get-KitPaths).Exe); version = $null
    otherAtlas = [object[]]$others; loggedIn = $false; account = $null; project = $null
    running = (Test-Running); runAct = $script:act; runSettings = $script:settings; autoInstall = $script:auto
    noAnswer = $false
  }
  # 설치 중에 atlas 를 실행하면 파일을 바꿀 수 없게 되므로 건드리지 않습니다.
  if (-not $exe -or $o.running) { return $o }
  # 응답이 없으면 "로그인 안 됨" 이라고 단정하지 않고 noAnswer 로 알린다
  $wait = [Math]::Min(20, $QueryTimeoutSec)
  $v = Invoke-Atlas $exe @('--version') $wait
  if ($v.TimedOut) { $o.noAnswer = $true; return $o }
  $o.version = Get-AtlasVersion $v.Out
  $w = Invoke-Atlas $exe @('auth', 'whoami') $wait
  if ($w.TimedOut) { $o.noAnswer = $true; return $o }
  if ($w.Exit -eq 0 -and $w.Out.Count) {
    $o.loggedIn = $true
    $line = [string]$w.Out[-1]
    $o.account = if ($line -match '^Logged in as (.+?)( account)?$') { $Matches[1] } else { $line }
  }
  $d = Invoke-Atlas $exe @('config', 'describe', 'default', '-o', 'json') $wait
  if ($d.Exit -eq 0) { $o.project = Get-DefaultProject ($d.Out -join "`n") }
  return $o
}

# 설정 화면에 비밀값이 나가지 않게 가립니다.
function Hide-Secrets([string]$Text) {
  [regex]::Replace($Text, '(?im)^(\s*"?(private_api_key|public_api_key|access_token|refresh_token|client_secret)"?[\s:=]+)[^\r\n]+', '$1(가림)')
}

function Invoke-Query([string]$What) {
  if ($What -eq 'latest') {
    $v = Get-LatestAtlasVersion
    return @{ ok = [bool]$v; exit = 0; text = ''; data = $v; timedOut = $false }
  }
  $map = @{
    whoami = @('auth', 'whoami'); version = @('--version'); help = @('--help')
    config = @('config', 'describe', 'default')
    projects = @('projects', 'list', '--limit', '500', '-o', 'json')
    clusters = @('clusters', 'list', '--limit', '500', '-o', 'json')
    orgs = @('organizations', 'list', '--limit', '500', '-o', 'json')
  }
  $exe = Get-AtlasExe
  if (-not $exe) { return @{ ok = $false; exit = -1; text = 'atlas 가 설치되어 있지 않습니다.'; data = $null; timedOut = $false } }
  $r = Invoke-Atlas $exe $map[$What] $QueryTimeoutSec
  $text = ($r.Out -join "`n")
  $data = $null
  $total = $null
  if ($r.Exit -eq 0 -and @('projects', 'clusters', 'orgs') -contains $What) {
    try {
      $j = $text | ConvertFrom-Json
      # 비어 있으면 results 가 빠진 채로 오기도 한다. 둘 다 없으면 모르는 모양이라 원문을 보여 준다.
      $names = @($j.PSObject.Properties.Name)
      if ($names -contains 'results' -or $names -contains 'totalCount') {
        $data = [object[]]@($j.results | Where-Object { $_ })
        $total = $j.totalCount
      }
    } catch {}
  }
  if ($r.Exit -ne 0) { $text = (@($text, $r.Err) | Where-Object { $_ }) -join "`n" }
  @{ ok = ($r.Exit -eq 0); exit = $r.Exit; text = (Hide-Secrets $text); data = $data; total = $total; timedOut = $r.TimedOut }
}

# ---------------------------------------------------------------- 설치 · 제거

function Start-Run([string]$Act, [string]$Settings) {
  Update-Run
  if (Test-Running) { return $false }
  $m = New-Object Threading.Mutex($false, 'Local\MdbAtlasKitRun')
  try { $got = $m.WaitOne(0) } catch [Threading.AbandonedMutexException] { $got = $true }
  # 다른 창이 작업 중: 이 창의 예전 기록 · 결과를 다시 내놓지 않는다
  if (-not $got) { $m.Dispose(); $script:child = $null; $script:childLog = $null; return $false }
  $script:mutex = $m
  $script:runSeq++
  $script:childLog = Join-Path $dir ('run-' + $script:runSeq + '.log')
  $ps1 = if ($Act -eq 'uninstall') { '_uninstall.ps1' } else { '_install.ps1' }
  $extra = if ($Act -eq 'uninstall') { " -Settings $Settings" } else { '' }
  $psi = New-Object Diagnostics.ProcessStartInfo
  $psi.FileName = $env:ComSpec
  $psi.Arguments = '/d /v:off /c ""powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "' + (Join-Path $kit $ps1) + '"' + $extra + ' >"' + $script:childLog + '" 2>&1"'
  $psi.UseShellExecute = $false
  $psi.CreateNoWindow = $true
  $psi.RedirectStandardInput = $true
  $psi.WorkingDirectory = $kit
  $script:child = [Diagnostics.Process]::Start($psi)
  $script:child.StandardInput.Close()
  if ($Act -eq 'install') { $script:auto = $false }
  return $true
}

function Read-Log([long]$From) {
  $text = ''
  $off = $From
  $running = Test-Running
  if ($script:childLog -and (Test-Path -LiteralPath $script:childLog)) {
    $fs = New-Object IO.FileStream($script:childLog, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
    try {
      if ($From -lt $fs.Length) {
        [void]$fs.Seek($From, [IO.SeekOrigin]::Begin)
        $buf = New-Object byte[] ([int]($fs.Length - $From))
        $read = $fs.Read($buf, 0, $buf.Length)
        $end = $read
        # 도는 중에는 줄 끝까지만 (한글이 반으로 잘리지 않게)
        if ($running -and $read -gt 0) { $end = [Array]::LastIndexOf($buf, [byte]10, $read - 1) + 1 }
        if ($end -gt 0) { $text = [Text.Encoding]::GetEncoding(949).GetString($buf, 0, $end); $off = $From + $end }
      }
    } finally { $fs.Close() }
  }
  $rc = $null
  if (-not $running -and $script:child) { $rc = $script:child.ExitCode }
  Update-Run
  @{ off = $off; text = $text; running = $running; rc = $rc }
}

# ---------------------------------------------------------------- HTTP

function Send-Reply($ctx, [string]$Body, [string]$Type, [int]$Code, [string]$Csp) {
  $b = [Text.Encoding]::UTF8.GetBytes($Body)
  $r = $ctx.Response
  $r.StatusCode = $Code
  $r.ContentType = $Type + '; charset=utf-8'
  $r.Headers.Add('Cache-Control', 'no-store')
  $r.Headers.Add('X-Content-Type-Options', 'nosniff')
  if ($Csp) { $r.Headers.Add('Content-Security-Policy', $Csp) }
  $r.ContentLength64 = $b.Length
  $r.OutputStream.Write($b, 0, $b.Length)
  $r.OutputStream.Close()
}

function Send-Json($ctx, $Object, [int]$Code = 200) {
  Send-Reply $ctx (ConvertTo-Json -InputObject $Object -Compress -Depth 6) 'application/json' $Code ''
}

function Read-Body($req) {
  $sr = New-Object IO.StreamReader($req.InputStream, [Text.Encoding]::UTF8)
  $t = $sr.ReadToEnd()
  if ($t) { return (ConvertFrom-Json -InputObject $t) }
  return $null
}

# 창이 시킬 수 있는 일은 아래 목록뿐입니다. 명령 글은 받지 않습니다.
function Handle-Api($ctx, [string]$Path, $req) {
  if ($Path -eq '/api/ping') {
    $script:byeAt = $null
    Write-Mark 'ready' 'ok'
    Send-Json $ctx @{ ok = $true }; return
  }
  if ($Path -eq '/api/bye') { $script:byeAt = Get-Date; Send-Json $ctx @{ ok = $true }; return }
  if ($Path -eq '/api/state') { Update-Run; Send-Json $ctx (Get-State); return }
  if ($Path -eq '/api/log') {
    $from = 0
    [void][long]::TryParse([string]$req.QueryString['from'], [ref]$from)
    Send-Json $ctx (Read-Log ([Math]::Max(0, $from))); return
  }
  if ($req.HttpMethod -ne 'POST') { Send-Json $ctx @{ err = 'method' } 405; return }
  $body = Read-Body $req
  Update-Run

  if ($Path -eq '/api/quit') { $script:quit = $true; Send-Json $ctx @{ ok = $true }; return }

  if ($Path -eq '/api/open') {
    switch -CaseSensitive ([string]$body.kind) {
      'docs' { Start-Process 'https://www.mongodb.com/docs/atlas/cli/current/' }
      'guide' { Start-Process notepad.exe -ArgumentList ('"' + (Join-Path $kit 'GUIDE.md') + '"') }
      'kit' { Start-Process explorer.exe -ArgumentList ('"' + $kit + '"') }
      'config' {
        $cfg = (Get-KitPaths).ConfigDirs[0]
        if (-not (Test-Path -LiteralPath $cfg)) { Send-Json $ctx @{ err = 'none' } 404; return }
        Start-Process explorer.exe -ArgumentList ('"' + $cfg + '"')
      }
      default { Send-Json $ctx @{ err = 'kind' } 400; return }
    }
    Send-Json $ctx @{ ok = $true }; return
  }

  # 아래는 atlas 를 쓰므로 설치 · 제거 중에는 받지 않습니다.
  if ($Path -eq '/api/run') {
    $act = [string]$body.act
    $settings = [string]$body.settings
    if ($act -cnotmatch '^(install|update|uninstall)\z') { Send-Json $ctx @{ err = 'act' } 400; return }
    if ($act -eq 'uninstall') {
      if ($settings -cnotmatch '^(Remove|Keep)\z') { Send-Json $ctx @{ err = 'settings' } 400; return }
      if (-not (($body.confirm -is [bool]) -and $body.confirm)) { Send-Json $ctx @{ err = 'confirm' } 400; return }
    }
    $ps1act = if ($act -eq 'update') { 'install' } else { $act }
    if (Start-Run $ps1act $settings) { $script:act = $act; $script:settings = $settings; Send-Json $ctx @{ ok = $true } } else { Send-Json $ctx @{ err = 'busy'; mine = (Test-Running) } 409 }
    return
  }
  if ($Path -eq '/api/query') {
    $what = [string]$body.what
    if ($what -cnotmatch '^(whoami|version|latest|projects|clusters|orgs|config|help)\z') { Send-Json $ctx @{ err = 'what' } 400; return }
    if (Test-Running) { Send-Json $ctx @{ err = 'busy' } 409; return }
    Send-Json $ctx (Invoke-Query $what); return
  }
  if ($Path -eq '/api/menu') {
    $go = [string]$body.go
    if ($go -cnotmatch '^(1|12|15)\z') { Send-Json $ctx @{ err = 'go' } 400; return }
    if (Test-Running) { Send-Json $ctx @{ err = 'busy' } 409; return }
    Start-Process $env:ComSpec -ArgumentList (Get-BatArguments (Join-Path $kit 'RUN.bat') "--menu $go")
    Send-Json $ctx @{ ok = $true }; return
  }
  if ($Path -eq '/api/project' -or $Path -eq '/api/logout') {
    if ($Path -eq '/api/project' -and ([string]$body.id) -cnotmatch '^[0-9a-f]{24}\z') { Send-Json $ctx @{ err = 'id' } 400; return }
    if (Test-Running) { Send-Json $ctx @{ err = 'busy' } 409; return }
    $exe = Get-AtlasExe
    if (-not $exe) { Send-Json $ctx @{ ok = $false; text = 'atlas 가 설치되어 있지 않습니다.' }; return }
    $a = if ($Path -eq '/api/logout') { @('auth', 'logout', '--force') } else { @('config', 'set', 'project_id', [string]$body.id) }
    $r = Invoke-Atlas $exe $a $QueryTimeoutSec
    Send-Json $ctx @{ ok = ($r.Exit -eq 0); text = ((@($r.Out) + $r.Err | Where-Object { $_ }) -join "`n") }; return
  }
  if ($Path -eq '/api/diag') {
    if (Test-Running) { Send-Json $ctx @{ err = 'busy' } 409; return }
    $file = Join-Path $kit 'atlas-diagnostics.txt'
    $started = Get-Date
    $p = Start-Process $env:ComSpec -ArgumentList (Get-BatArguments (Join-Path $kit 'RUN.bat') '--diag') -WindowStyle Hidden -PassThru
    if (-not $p.WaitForExit(90000)) { Start-Process "$env:SystemRoot\System32\taskkill.exe" -ArgumentList "/T /F /PID $($p.Id)" -WindowStyle Hidden -Wait }
    $ok = (Test-Path -LiteralPath $file) -and ((Get-Item -LiteralPath $file).LastWriteTime -ge $started.AddSeconds(-2))
    Send-Json $ctx @{ ok = [bool]$ok; path = $file }; return
  }
  Send-Json $ctx @{ err = 'route' } 404
}

# 창을 닫으면 끝냅니다. 설치 · 제거가 도는 중에는 끝날 때까지 기다립니다.
function Test-Exit {
  Update-Run
  # PC 가 절전에서 깨어난 직후에는 창이 아직 신호를 못 보낸 것뿐이므로 다시 기다린다
  $tick = Get-Date
  if (($tick - $script:lastTick).TotalSeconds -gt 30) { $script:lastPing = $tick }
  $script:lastTick = $tick
  if (Test-Running) { return $false }
  if (Test-Path -LiteralPath (Join-Path $dir 'abort')) { return $true }
  if ($script:quit) { return $true }
  $now = Get-Date
  if ($script:byeAt -and (($now - $script:byeAt).TotalSeconds -gt 6)) { return $true }
  if ($script:window -and $script:window.HasExited -and (($now - $script:lastPing).TotalSeconds -gt 15)) { return $true }
  if (($now - $script:lastPing).TotalSeconds -gt 300) { return $true }
  return $false
}

try {
  $pageFile = Join-Path $PSScriptRoot 'dashboard.html'
  if (-not (Test-Path -LiteralPath $pageFile)) { throw 'page-missing' }
  $page = [IO.File]::ReadAllText($pageFile, [Text.Encoding]::UTF8)
  if ($Browser) { if (-not (Test-Path -LiteralPath $Browser)) { throw 'no-browser' } }
  else { $Browser = Find-Browser; if (-not $Browser) { throw 'no-browser' } }

  $others = Get-Others
  $script:auto = ($screen -eq 'install') -or ($screen -eq 'home' -and -not (Test-Path -LiteralPath (Get-KitPaths).Exe) -and $others.Count -eq 0)

  $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
  $tb = New-Object byte[] 16
  $rng.GetBytes($tb)
  $token = -join ($tb | ForEach-Object { $_.ToString('x2') })
  $port = 0
  for ($i = 0; $i -lt 40 -and -not $script:listener; $i++) {
    $try = Get-Random -Minimum 20000 -Maximum 60000
    $l = New-Object System.Net.HttpListener
    $l.Prefixes.Add("http://127.0.0.1:$try/")
    try { $l.Start(); $script:listener = $l; $port = $try } catch { $l.Close() }
  }
  if (-not $script:listener) { throw 'no-port' }
  Write-Mark 'server' "$port $token"

  if (Test-Path -LiteralPath (Join-Path $dir 'abort')) { throw 'aborted' }
  $argStr = "--app=http://127.0.0.1:$port/?k=$token --user-data-dir=`"$(Join-Path $dir 'profile')`" --no-first-run --no-default-browser-check --disable-features=msImplicitSignin --window-size=1100,860"
  $script:window = Start-Process -FilePath $Browser -ArgumentList $argStr -PassThru

  while ($true) {
    $ar = $script:listener.BeginGetContext($null, $null)
    $got = $false
    while (-not $got) {
      $got = $ar.AsyncWaitHandle.WaitOne(500)
      if (-not $got -and (Test-Exit)) { break }
    }
    if (-not $got) { break }
    $ctx = $script:listener.EndGetContext($ar)
    try {
      $req = $ctx.Request
      $path = $req.Url.AbsolutePath
      $okHost = ($req.Headers['Host'] -ceq "127.0.0.1:$port")
      $k = $req.QueryString['k']
      if (-not $k) { $k = $req.Headers['X-Kit-Token'] }
      if (-not $okHost -or $k -cne $token) {
        Send-Json $ctx @{ err = 'auth' } 403
      } else {
        $script:lastPing = Get-Date
        if ($path -eq '/') {
          $nonce = [Guid]::NewGuid().ToString('N')
          $html = $page.Replace('__KIT_TOKEN__', $token).Replace('__KIT_NONCE__', $nonce).Replace('__KIT_SCREEN__', $screen)
          $csp = "default-src 'none'; script-src 'nonce-$nonce'; style-src 'unsafe-inline'; img-src data:; connect-src 'self'; base-uri 'none'; form-action 'none'"
          Send-Reply $ctx $html 'text/html' 200 $csp
        } elseif ($path.StartsWith('/api/')) {
          Handle-Api $ctx $path $req
        } else {
          Send-Reply $ctx '' 'text/plain' 404 ''
        }
        $script:lastPing = Get-Date   # 오래 걸린 요청 뒤에 곧바로 끝나지 않게
      }
    } catch {
      try { Send-Json $ctx @{ err = 'server' } 500 } catch {}
    }
    if ($script:quit -and -not (Test-Running)) { break }
  }
} catch {
  Write-Mark 'fail' ([string]$_.Exception.Message)
} finally {
  try { if ($script:listener) { $script:listener.Stop(); $script:listener.Close() } } catch {}
  try {
    if ($script:window -and -not $script:window.HasExited) {
      Start-Process "$env:SystemRoot\System32\taskkill.exe" -ArgumentList "/T /F /PID $($script:window.Id)" -WindowStyle Hidden -Wait
    }
  } catch {}
  # 작업 폴더 정리. 시험과 launcher 가 표식을 읽을 시간을 조금 둡니다.
  Start-Sleep -Milliseconds 1500
  try { Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue } catch {}
}
