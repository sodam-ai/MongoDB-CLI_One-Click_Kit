. (Join-Path $PSScriptRoot 'assert.ps1')
. (Join-Path $Root '_common.ps1')

$b = 'C:\U\Programs\MongoDBAtlasCLI\bin'

$one = Split-PathValue 'C:\a;'
True  '항목 1개도 배열' ($one -is [array] -and $one.Count -eq 1)

Equal '1개 항목에 추가'  (Add-PathEntry 'C:\A\WindowsApps;' $b).Value "C:\A\WindowsApps;$b"
Equal '빈 값에 추가'     (Add-PathEntry '' $b).Value $b
Equal '% 보존'           (Add-PathEntry '%USERPROFILE%\x;C:\B' $b).Value "%USERPROFILE%\x;C:\B;$b"
True  '중복이면 안 바꿈' (-not (Add-PathEntry "C:\B;$b\;" $b).Changed)
Equal '안 바꾸면 원문'   (Add-PathEntry "C:\B;;$b\;" $b).Value "C:\B;;$b\;"
Equal '붙은 PATH 복구'   (Add-PathEntry "C:\A\WindowsApps$b" $b).Value "C:\A\WindowsApps;$b"
True  '복구를 알림'      (Add-PathEntry "C:\A\WindowsApps$b" $b).Repaired
Equal '두 번 붙은 것'    (Add-PathEntry "C:\A$b$b" $b).Value "C:\A;$b"
Equal '제거'             (Remove-PathEntry "C:\A;$b;C:\B" $b).Value 'C:\A;C:\B'
Equal '붙은 것도 제거'   (Remove-PathEntry "C:\A\WindowsApps$b" $b).Value 'C:\A\WindowsApps'
True  '없으면 안 바꿈'   (-not (Remove-PathEntry 'C:\A;' $b).Changed)

# 레지스트리: 시험 전용 키만 쓰고 끝나면 그 키만 지운다.
$k = 'Software\MdbKitTest'
Remove-Item "HKCU:\$k" -Recurse -Force -ErrorAction SilentlyContinue
[void](New-Item "HKCU:\$k" -Force)
try {
  $r = Read-UserPath -SubKey $k
  Equal '값 없음 → 빈 값'        $r.Value ''
  Equal '값 없음 → ExpandString' $r.Kind 'ExpandString'

  Write-UserPath 'C:\a' ([Microsoft.Win32.RegistryValueKind]::String) -SubKey $k
  $r = Read-UserPath -SubKey $k
  Equal 'String 읽기' $r.Kind 'String'
  Write-UserPath $r.Value $r.Kind -SubKey $k
  Equal 'String 보존' (Read-UserPath -SubKey $k).Kind 'String'

  Write-UserPath '%TEMP%\z;C:\a' ([Microsoft.Win32.RegistryValueKind]::ExpandString) -SubKey $k
  Equal '% 글자 그대로' (Read-UserPath -SubKey $k).Value '%TEMP%\z;C:\a'
} finally {
  Remove-Item "HKCU:\$k" -Recurse -Force -ErrorAction SilentlyContinue
}

Finish-Test
