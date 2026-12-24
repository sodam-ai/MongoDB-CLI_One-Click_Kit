# 시험 공용 도구. 각 test_*.ps1 이 처음에 읽어 들입니다.
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)
$script:Pass = 0
$script:Fail = 0
$Root = Split-Path $PSScriptRoot

function Equal([string]$Name, $Actual, $Expected) {
  if ([string]$Actual -ceq [string]$Expected) { $script:Pass++ }
  else { $script:Fail++; Write-Host "  X $Name`n      실제: $Actual`n      기대: $Expected" }
}

function True([string]$Name, $Value) {
  if ($Value) { $script:Pass++ } else { $script:Fail++; Write-Host "  X $Name" }
}

function New-TempDir([string]$Name = 'mdbkit') {
  $d = Join-Path ([IO.Path]::GetTempPath()) ($Name + '_' + [guid]::NewGuid().ToString('N'))
  [void](New-Item -ItemType Directory -Path $d -Force)
  $d
}

# bat 파일을 실행해 출력(CP949)과 종료 코드를 받습니다. 입력은 한 줄씩 천천히 보냅니다.
function Invoke-Bat([string]$Bat, [string]$Arguments = '', [string[]]$Lines = @(), [int]$TimeoutSec = 40, [int]$DelayMs = 900) {
  $psi = New-Object Diagnostics.ProcessStartInfo
  $psi.FileName = "$env:SystemRoot\System32\cmd.exe"
  $psi.Arguments = "/d /c `"`"$Bat`" $Arguments`""
  $psi.WorkingDirectory = [IO.Path]::GetTempPath()
  $psi.UseShellExecute = $false
  $psi.CreateNoWindow = $true
  $psi.RedirectStandardInput = $true
  $psi.RedirectStandardOutput = $true
  $psi.RedirectStandardError = $true
  $psi.StandardOutputEncoding = [Text.Encoding]::GetEncoding(949)
  $psi.StandardErrorEncoding = [Text.Encoding]::GetEncoding(949)
  # 콘솔 입력이 UTF-8 이면 .NET 이 첫 줄 앞에 BOM 을 보냅니다. bat 이 읽는 949 로 맞추고 되돌립니다.
  $oldInput = $null
  try { $oldInput = [Console]::InputEncoding; [Console]::InputEncoding = [Text.Encoding]::GetEncoding(949) } catch {}
  try { $p = [Diagnostics.Process]::Start($psi) }
  finally { if ($oldInput) { try { [Console]::InputEncoding = $oldInput } catch {} } }
  $out = $p.StandardOutput.ReadToEndAsync()
  $err = $p.StandardError.ReadToEndAsync()
  foreach ($l in $Lines) {
    Start-Sleep -Milliseconds $DelayMs
    if ($p.HasExited) { break }
    try { $p.StandardInput.WriteLine($l); $p.StandardInput.Flush() } catch { break }
  }
  try { $p.StandardInput.Close() } catch {}
  $timedOut = -not $p.WaitForExit($TimeoutSec * 1000)
  if ($timedOut) { Start-Process "$env:SystemRoot\System32\taskkill.exe" -ArgumentList "/T /F /PID $($p.Id)" -WindowStyle Hidden -Wait }
  $text = ''
  if ($out.Wait(5000)) { $text += $out.Result }
  if ($err.Wait(5000)) { $text += $err.Result }
  $code = if ($timedOut) { -1 } else { $p.ExitCode }
  @{ Exit = $code; Text = $text; TimedOut = $timedOut }
}

# 키트를 임시 폴더로 복사합니다(원본 폴더에는 아무것도 쓰지 않음).
function Copy-Kit([string]$Target) {
  [void](New-Item -ItemType Directory -Path $Target -Force)
  Get-ChildItem -LiteralPath $Root -File | Where-Object { $_.Extension -in '.bat', '.ps1' } | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $Target }
  if (Test-Path (Join-Path $Root 'tools')) { Copy-Item (Join-Path $Root 'tools') $Target -Recurse }
}

function Finish-Test {
  Write-Host "  $($script:Pass) pass, $($script:Fail) fail"
  if ($script:Fail) { exit 1 } else { exit 0 }
}
