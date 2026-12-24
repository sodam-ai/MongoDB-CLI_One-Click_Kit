# 창 서버 시험 도구: 키트 복사본의 서버를 띄우고 API 를 부릅니다. 실제 브라우저는 열지 않습니다.
function New-NoopBrowser([string]$Dir) {
  $exe = Join-Path $Dir 'noop.exe'
  Add-Type -TypeDefinition 'class P { static void Main() {} }' -OutputAssembly $exe -OutputType WindowsApplication
  $exe
}

function Start-TestServer([string]$Kit, [string]$Screen, [string]$Browser, [string]$SearchPath, [int]$QueryTimeoutSec = 60) {
  $dir = New-TempDir 'mdbdash'
  $env:DASH_DIR = $dir
  $env:KIT_DIR = $Kit
  $env:KIT_SCREEN = $Screen
  $a = "-NoProfile -ExecutionPolicy Bypass -File `"$Kit\tools\dashboard\dash_server.ps1`" -Browser `"$Browser`" -SearchPath `"$SearchPath`" -QueryTimeoutSec $QueryTimeoutSec"
  $p = Start-Process powershell.exe -ArgumentList $a -WindowStyle Hidden -PassThru
  $s = @{ Dir = $dir; Process = $p; Port = 0; Token = ''; Failed = $false }
  for ($i = 0; $i -lt 150; $i++) {
    if (Test-Path "$dir\fail") { $s.Failed = $true; break }
    if (Test-Path "$dir\server") {
      $parts = ([IO.File]::ReadAllText("$dir\server")).Split(' ')
      $s.Port = [int]$parts[0]; $s.Token = $parts[1]; break
    }
    if ($p.HasExited) { $s.Failed = $true; break }
    Start-Sleep -Milliseconds 100
  }
  $s
}

function Invoke-Api($s, [string]$Method, [string]$Path, $Body = $null, [string]$Token = $null, [string]$HostName = $null) {
  if (-not $PSBoundParameters.ContainsKey('Token')) { $Token = $s.Token }
  $req = [System.Net.HttpWebRequest]::Create("http://127.0.0.1:$($s.Port)$Path")
  $req.Method = $Method
  $req.Proxy = $null
  $req.Timeout = 90000
  if ($HostName) { $req.Host = $HostName }
  $req.Headers.Add('X-Kit-Token', $Token)
  if ($Method -eq 'POST') {
    $bytes = [Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -InputObject $(if ($null -eq $Body) { @{} } else { $Body }) -Compress))
    $req.ContentType = 'application/json'
    $req.ContentLength = $bytes.Length
    $st = $req.GetRequestStream(); $st.Write($bytes, 0, $bytes.Length); $st.Close()
  }
  try { $resp = $req.GetResponse() }
  catch [System.Net.WebException] { $resp = $_.Exception.Response; if (-not $resp) { return @{ Status = 0; Text = ''; Json = $null } } }
  $sr = New-Object IO.StreamReader($resp.GetResponseStream(), [Text.Encoding]::UTF8)
  $text = $sr.ReadToEnd(); $sr.Close()
  $json = $null
  try { $json = $text | ConvertFrom-Json } catch {}
  @{ Status = [int]$resp.StatusCode; Text = $text; Json = $json }
}

function Stop-TestServer($s) {
  if (-not $s.Process.HasExited) { Set-Content "$($s.Dir)\abort" '1' -ErrorAction SilentlyContinue }
  if (-not $s.Process.WaitForExit(15000)) { Stop-Process -Id $s.Process.Id -Force }
  Remove-Item $s.Dir -Recurse -Force -ErrorAction SilentlyContinue
}
