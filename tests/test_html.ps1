. (Join-Path $PSScriptRoot 'assert.ps1')

$file = Join-Path $Root 'tools\dashboard\dashboard.html'
True '화면 파일 있음' (Test-Path $file)
$h = if (Test-Path $file) { [IO.File]::ReadAllText($file, [Text.Encoding]::UTF8) } else { '' }

$missing = @(0..18 | Where-Object { -not $h.Contains("data-menu=`"$_`"") })
Equal '메뉴 0~18 이 모두 있음' ($missing -join ',') ''
True '자리표시: 토큰·nonce·화면' ($h.Contains('__KIT_TOKEN__') -and $h.Contains('__KIT_NONCE__') -and $h.Contains('__KIT_SCREEN__'))
True '밖에서 가져오는 것 없음' (-not ($h -match 'src\s*=\s*"https?:|<link|@import|url\(\s*["'']?https?:'))
True 'innerHTML 안 씀' (-not ($h -match 'innerHTML|outerHTML|insertAdjacentHTML|document\.write|eval\('))
$scripts = [regex]::Matches($h, '<script[^>]*>')
True '모든 script 에 nonce' ($scripts.Count -gt 0 -and @($scripts | Where-Object { $_.Value -notmatch 'nonce="__KIT_NONCE__"' }).Count -eq 0)
True '인라인 on* 처리기 없음(CSP)' (-not ($h -match '<[^>]+\son[a-z]+\s*='))

# 화면이 부르는 주소는 서버에 있는 것만
$server = [IO.File]::ReadAllText((Join-Path $Root 'tools\dashboard\dash_server.ps1'), [Text.Encoding]::UTF8)
$unknown = @([regex]::Matches($h, "/api/[a-z]+") | ForEach-Object { $_.Value } | Sort-Object -Unique | Where-Object { -not $server.Contains("'$_'") })
Equal '서버에 없는 주소 없음' ($unknown -join ',') ''

# 글자 입력을 요구하지 않는다
True '입력 칸은 체크 상자뿐' (@([regex]::Matches($h, '<(input|textarea)[^>]*>') | Where-Object { $_.Value -notmatch 'type="checkbox"' }).Count -eq 0)

$node = Get-Command node -ErrorAction SilentlyContinue
if ($node) {
  $js = [regex]::Match($h, '(?s)<script[^>]*>(.*)</script>').Groups[1].Value
  $tmp = New-TempDir
  [IO.File]::WriteAllText("$tmp\page.js", $js, (New-Object Text.UTF8Encoding($false)))
  $p = Start-Process $node.Source -ArgumentList "--check `"$tmp\page.js`"" -WindowStyle Hidden -PassThru -Wait
  True '스크립트 문법' ($js.Length -gt 100 -and $p.ExitCode -eq 0)
  Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

Finish-Test
