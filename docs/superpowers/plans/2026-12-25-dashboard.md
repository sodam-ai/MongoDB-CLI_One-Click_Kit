# MongoDB 키트 대시보드 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `bat` 을 실행하면 대시보드 창이 뜨고 설치·실행·사용·제거가 되게 하며, 설치·제거·업데이트의 결함을 함께 고친다.

**Architecture:** 설치·제거 로직은 `_common.ps1` 의 함수로 모아 검은 창과 창이 같은 코드를 쓴다. 창은 `127.0.0.1` 에서만 도는 PowerShell 서버(`tools/dashboard/dash_server.ps1`)가 Edge/Chrome 앱 창으로 `dashboard.html` 을 연다. `bat` 4개는 `_dashboard.bat` 하나로 창을 띄우고, 실패하면 기존 흐름을 그대로 이어 간다.

**Tech Stack:** Windows PowerShell 5.1, cmd batch, HTML/CSS/JS(외부 자원 없음). 시험은 순수 PowerShell(추가 설치 없음).

**Spec:** `docs/superpowers/specs/2026-12-25-dashboard-design.md` (함께 읽을 것)
**참고 구현:** `sodam-ai/Dev_One-Click_Setting_Kit` `tools/dashboard/dash_server.ps1`, `dashboard.html`, bat 의 `:DASH_TRY`

## Global Constraints

- Windows 10/11 + PowerShell 5.1 기본 기능만. 새 프로그램·라이브러리·CDN 없음. 관리자 권한 요구 없음.
- `.bat` 은 **CP949 + CRLF**. Write/Edit 도구로 저장하지 않는다. PowerShell 로만 읽고 쓴다: `[IO.File]::ReadAllText($p,[Text.Encoding]::GetEncoding(949))` → 치환 → `-replace "`r?`n","`r`n"` → `WriteAllText` (같은 인코딩).
- `.ps1` 은 **UTF-8 BOM**.
- 배포 파일에 시험 전용 분기·환경변수를 넣지 않는다(함수·스크립트 매개변수는 허용).
- **개발 PC 의 실제 PATH·설정·로그인·설치를 바꾸지 않는다.** 시험은 임시 `APPDATA`·`LOCALAPPDATA`·`USERPROFILE`, 시험용 레지스트리 키 `HKCU\Software\MdbKitTest`, 가짜 `atlas.exe` 만 쓴다.
- 저장소는 PUBLIC: 계정·토큰·개인 PC 경로를 파일에 넣지 않는다.
- 커밋·푸시·릴리스는 하지 않는다. 각 작업 끝에는 시험 통과와 `git status` 확인으로 갈음한다.
- `.bat` 한 줄은 CP949 512바이트 이하(긴 한글 줄은 뒤로 가는 `goto` 에서 cmd 가 멈출 수 있다).
- 시험이 창·오류 팝업을 띄우지 않는다.
- 화면 문구는 한국어.
- 절차 최소화: 확인은 제거 1번뿐(창=버튼, 검은 창=`choice /c YN`). 글자 입력 확인 없음. 성공 뒤에는 `pause` 대신 `timeout /t 10`, 실패 때만 `pause`.

## Review Focus

1. 키트 폴더 경로에 공백·한글·`()`·`&`·`!` (예: `kit (1)`): 창이 뜨고 검은 창 버튼이 열려야 한다. → Task 8
2. 사용자 `Path` 값이 아예 없거나 `REG_SZ`: 오류 없이 추가되고 값 종류가 보존(없으면 `ExpandString`). → Task 1
3. atlas 가 실행 중인 상태에서 업데이트·제거: "완료" 가 아니라 닫으라는 안내. → Task 3, 4
4. atlas 명령이 응답하지 않음(네트워크): 창이 멈추지 않고 실패를 알린다. → Task 6
5. `atlas.exe` 는 없고 설정만 남음(반쪽 설치): 제거가 끝나며 보안 저장소에 로그인 정보가 남을 수 있음을 알린다. → Task 4

## File Structure

| 파일 | 책임 |
|---|---|
| `_common.ps1` (새) | PATH 계산·저장, 버전·프로필·다른 atlas 판별, 제거 절차 |
| `_install.ps1`, `_uninstall.ps1` (수정) | `_common.ps1` 을 부르는 얇은 실행부 |
| `tools/dashboard/dash_server.ps1`, `dashboard.html` (새) | 창 서버 / 화면 |
| `_dashboard.bat` (새) | 창 띄우기와 대기. 0=열림, 1=검은 창으로 |
| `시작하기.bat`, `INSTALL.bat`, `RUN.bat`, `UNINSTALL.bat` (수정) | 창 진입, `--classic`, 결함 수정 |
| `tests/` (새) | `run.ps1`(모든 `test_*.ps1` 실행, 실패 시 exit 1), `assert.ps1`(`Equal 이름 실제 기대`, `True 이름 값`), `fake_atlas.ps1`, `server.ps1` |

모든 시험 실행: `powershell -NoProfile -ExecutionPolicy Bypass -File tests\run.ps1` → 마지막 줄 `FAIL 0`.

---

### Task 1: 시험 틀과 PATH 함수

**Files:** Create `_common.ps1`, `tests/run.ps1`, `tests/assert.ps1`, `tests/test_path.ps1`

**Interfaces — Produces:**
- `Split-PathValue([string]$Value) -> [string[]]` (빈 항목 제외, `%…%` 를 풀지 않음, 결과가 1개여도 배열)
- `Add-PathEntry([string]$Value,[string]$BinDir) -> @{Value;Changed;Repaired}`
- `Remove-PathEntry([string]$Value,[string]$BinDir) -> @{Value;Changed;Repaired}`
- `Read-UserPath([string]$SubKey='Environment') -> @{Value;Kind}` (`DoNotExpandEnvironmentNames`, 값이 없으면 `Value=''`, `Kind=ExpandString`)
- `Write-UserPath([string]$Value,[Microsoft.Win32.RegistryValueKind]$Kind,[string]$SubKey='Environment')`
- `Send-EnvironmentChanged` (`WM_SETTINGCHANGE` 방송)

규칙: 비교는 대소문자·끝 `\` 무시. 길이가 `$BinDir` 보다 길면서 `$BinDir` 로 끝나는 항목은 붙어 버린 것이므로 둘로 나눈다(`Repaired=$true`). 바뀔 것이 없으면 `Value` 는 입력 문자열 그대로, `Changed=$false`.

- [ ] **Step 1: 실패하는 시험 작성** (`tests/test_path.ps1`, `$b='C:\U\Programs\MongoDBAtlasCLI\bin'`)

```powershell
Equal '1개 항목에 추가'    (Add-PathEntry 'C:\A\WindowsApps;' $b).Value "C:\A\WindowsApps;$b"
Equal '빈 값에 추가'       (Add-PathEntry '' $b).Value $b
Equal '% 보존'             (Add-PathEntry '%USERPROFILE%\x;C:\B' $b).Value "%USERPROFILE%\x;C:\B;$b"
True  '중복이면 안 바꿈'   (-not (Add-PathEntry "C:\B;$b\;" $b).Changed)
Equal '붙은 PATH 복구'     (Add-PathEntry "C:\A\WindowsApps$b" $b).Value "C:\A\WindowsApps;$b"
True  '복구를 알림'        (Add-PathEntry "C:\A\WindowsApps$b" $b).Repaired
Equal '제거'               (Remove-PathEntry "C:\A;$b;C:\B" $b).Value 'C:\A;C:\B'
Equal '붙은 것도 제거'     (Remove-PathEntry "C:\A\WindowsApps$b" $b).Value 'C:\A\WindowsApps'
True  '없으면 안 바꿈'     (-not (Remove-PathEntry 'C:\A;' $b).Changed)
```
레지스트리(키 `Software\MdbKitTest`, 시험 뒤 그 키만 지움): 값 없음 → `Kind` 가 `ExpandString`; `String` 으로 써 둔 값은 읽고 다시 써도 `String`; `%TEMP%\z` 를 `ExpandString` 으로 쓰면 다시 읽을 때 글자 그대로.

- [ ] **Step 2:** `tests\run.ps1` 실행 → 함수가 없어 FAIL 확인
- [ ] **Step 3:** `_common.ps1` 에 위 함수 구현
- [ ] **Step 4:** 다시 실행 → `FAIL 0`

### Task 2: 판별 함수와 가짜 atlas

**Files:** Modify `_common.ps1`; Create `tests/test_detect.ps1`, `tests/fake_atlas.ps1`

**Interfaces — Produces:**
- `Get-KitPaths -> @{InstallRoot;BinDir;Exe;ConfigDirs}` — `InstallRoot=%LOCALAPPDATA%\Programs\MongoDBAtlasCLI`, `ConfigDirs=@("%APPDATA%\atlascli","%USERPROFILE%\.config\atlascli")`
- `Get-AtlasVersion([string[]]$Lines) -> string|$null` (`^atlascli version:\s*(\d+\.\d+\.\d+)`)
- `Get-AtlasSearchDirs -> string[]` (Machine·User PATH 를 푼 항목 + `ProgramFiles`·`ProgramFiles(x86)` 각각의 `MongoDB Atlas CLI`, `MongoDB\MongoDB Atlas CLI`)
- `Find-OtherAtlas([string[]]$SearchDirs,[string]$KitBinDir) -> string[]` (atlas.exe 전체 경로, 키트 제외, 중복 제외)
- `Get-AtlasProfiles([string[]]$Lines) -> string[]` (`PROFILE NAME` 머리줄 제외)
- `Get-DefaultProject([string]$Json) -> string|$null` (`atlas config describe default -o json` 의 `project_id`, 24자리 16진수만)
- `Get-LatestAtlasVersion -> string|$null` (`_install.ps1` 1단계의 HEAD 조회를 옮김)
- `New-FakeAtlas([string]$Dir)` — `Add-Type -OutputType ConsoleApplication` 으로 `atlas.exe` 생성. `FAKE_ATLAS_MODE` = `ok|loggedout|logoutfail|hang`, 받은 인자를 `FAKE_ATLAS_LOG` 에 한 줄씩 기록.

가짜 출력: `--version` = 6줄(`atlascli version: 1.56.0` … 마지막 `   compiler: gc`); `auth whoami` = `Logged in as tester@example.com account`(0) / loggedout 이면 `Error: not logged in …`(1); `config list` = `PROFILE NAME`,`default`,`work`; `auth logout --force -P <p>` = logoutfail 이고 p=`work` 면 1; `config describe default -o json` = `{"project_id":"0123456789abcdef01234567"}`; `projects list -o json` = `{"results":[{"id":"0123456789abcdef01234567","name":"demo"}]}`; `hang` 은 600초 대기.

- [ ] **Step 1: 실패하는 시험**

```powershell
Equal '버전'        (Get-AtlasVersion @('atlascli version: 1.55.0','git version: a','   compiler: gc')) '1.55.0'
True  '버전 없음'   ($null -eq (Get-AtlasVersion @('compiler: gc')))
Equal '프로필'      ((Get-AtlasProfiles @('PROFILE NAME','default','work')) -join ',') 'default,work'
True  '프로필 없음' (@(Get-AtlasProfiles @('PROFILE NAME')).Count -eq 0)
Equal '프로젝트'    (Get-DefaultProject '{"project_id":"0123456789abcdef01234567"}') '0123456789abcdef01234567'
True  '형식 틀림'   ($null -eq (Get-DefaultProject '{"project_id":"abc"}'))
```
`Find-OtherAtlas`: 임시 폴더 2개에 빈 `atlas.exe` 를 두고 하나를 `$KitBinDir` 로(끝 `\` 붙여) 주면 다른 하나만 반환.

- [ ] **Step 2:** 실행 → FAIL  - [ ] **Step 3:** 구현  - [ ] **Step 4:** `FAIL 0`

### Task 3: 설치 스크립트

**Files:** Modify `_install.ps1`; Create `tests/test_install_static.ps1`

**Interfaces — Produces:** 종료 코드 `0` 성공 / `3` 인터넷·다운로드·압축 / `4` 덮어쓰기 실패(atlas 실행 중) 또는 설치 확인 실패. `_common.ps1` 에 `Install-KitExe([string]$Source,[string]$Target) -> 0|4` (복사 뒤 `--version` 확인까지).

- 5단계 PATH 등록을 `Read-UserPath` → `Add-PathEntry` → (`Changed` 일 때만) `Write-UserPath` + `Send-EnvironmentChanged` 로 교체. `Repaired` 면 "붙어 있던 PATH 를 나눠 되돌렸습니다" 출력.
- `Install-KitExe`: `Copy-Item` 실패 → "atlas 창을 모두 닫고 다시 실행하세요" + 4. 복사 뒤 `Get-AtlasVersion (& $Target --version)` 가 `$null` 이면 4. "설치 완료" 는 0 일 때만.
- 버전 확인은 `Get-LatestAtlasVersion`, 실패 시 기존 `1.56.0`.

- [ ] **Step 1: 실패하는 시험** — 스크립트 본문에 `SetEnvironmentVariable` 없음, `Add-PathEntry`·`Write-UserPath`·`Install-KitExe` 있음, 구문 분석 오류 0(`[Management.Automation.Language.Parser]::ParseFile`). `Install-KitExe`: 가짜 atlas 복사 → 0; `Target` 을 `hang` 모드로 실행해 둔 상태 → 4; 빈 파일을 `Source` 로 → 4. (다운로드·설치 자체는 실행하지 않는다.)
- [ ] **Step 2:** FAIL  - [ ] **Step 3:** 수정  - [ ] **Step 4:** `FAIL 0`

### Task 4: 제거 절차

**Files:** Modify `_common.ps1`, `_uninstall.ps1`, `UNINSTALL.bat`; Create `tests/test_uninstall.ps1`

**Interfaces — Produces:**
- `Invoke-KitUninstall -Paths <Get-KitPaths> -BackupRoot <string> -RemoveSettings <bool> [-EnvSubKey 'Environment'] -> @{Code;Backup;FailedProfiles;CredentialMayRemain;Leftover;PathRepaired}`
- `Resolve-RemoveSettings([string]$Mode,[string[]]$OtherAtlas) -> bool`
- `Code`: `0` 완료 / `10` 백업 실패 / `11` 로그아웃 실패 / `12` 남은 것 있음·atlas 실행 중
- `_uninstall.ps1 -Settings Auto|Remove|Keep` (기본 `Auto`: 다른 atlas 가 있으면 Keep, 없으면 Remove). 종료 코드 = `Code`.

순서: ① `Paths.Exe` 프로세스가 실행 중이면 아무것도 바꾸지 않고 12 → ② `RemoveSettings` 면 있는 `ConfigDirs` 를 `<BackupRoot>\atlascli-backup-yyyyMMdd-HHmmss\{appdata,dotconfig}` 로 복사(실패 10) → ③ 프로필마다 `auth logout --force -P <p>`(하나라도 실패 11; `atlas.exe` 가 없으면 건너뛰고 `CredentialMayRemain`) → ④ `InstallRoot` 삭제(남으면 12, 여기서 멈춤) → ⑤ PATH 에서 제거 → ⑥ `RemoveSettings` 면 `ConfigDirs` 삭제(남으면 12).

- [ ] **Step 1: 실패하는 시험** (임시 폴더 + 가짜 atlas + `-EnvSubKey Software\MdbKitTest`, 경우마다 새로 준비)
  - 정상 삭제: `Code=0`, InstallRoot·두 설정 폴더 없음, 백업에 두 `config.toml` 있음, 로그에 `-P default` 와 `-P work`, 시험 PATH 에서 `BinDir` 없음
  - 유지: `Code=0`, 설정 폴더 있음, 로그에 `logout` 없음
  - 백업 실패(`BackupRoot` 를 파일 경로로): `Code=10`, InstallRoot·설정·PATH 그대로, `logout` 없음
  - `logoutfail`: `Code=11`, `FailedProfiles='work'`, InstallRoot·설정·PATH 그대로
  - 실행 중(`hang` 으로 `Paths.Exe` 를 띄움): `Code=12`, 아무것도 안 바뀜
  - `atlas.exe` 없음 + 설정만: `Code=0`, `CredentialMayRemain=$true`
  - `Resolve-RemoveSettings`: `Auto`+다른 atlas 있음 → false, `Auto`+없음 → true, `Remove` → true, `Keep` → false
- [ ] **Step 2:** FAIL
- [ ] **Step 3:** 구현. `_uninstall.ps1` 은 결과를 쉬운 말로 출력(Keep 완료는 "제거 완료(설정 · 로그인은 남김)", 옛 MSI 는 `Find-OtherAtlas` 결과 경로를 알림, `PathRepaired` 면 알림, 설정 삭제 때는 "백업에 비밀값이 있을 수 있고, 보안 저장소의 로그인 정보는 백업되지 않아 다시 로그인해야 함" 을 알림). `UNINSTALL.bat` 은 `YES` 입력 대신 `choice /c YN` 1번, 코드 11 이면 `1) 다시 시도  2) 설정 · 로그인은 남기고 프로그램만 제거  0) 그만` 을 묻고 2는 `-Settings Keep`.
- [ ] **Step 4:** `FAIL 0`

### Task 5: 검은 창 메뉴(`RUN.bat`)

**Files:** Modify `RUN.bat`; Create `tests/test_run_bat.ps1`

**Interfaces — Produces:** `RUN.bat --classic` 지금 메뉴 / `--menu <1..18>` 상태 표시 없이 그 번호를 실행하고 끝남(성공 `timeout /t 3` 뒤 종료, 실패 `pause`; 15는 빈 Enter 까지 반복) / `--diag` 진단 파일만 쓰고 종료(`pause` 없음, exit 0).

- 버전: `for /f "tokens=3" %%v in ('atlas --version 2^>nul ^| findstr /b /c:"atlascli version:"')`. 5번은 설치·최신을 함께 보여 주고 `최신입니다` / `업데이트가 있습니다(6번)`.
- 6번: winget·MSI 분기를 지우고 `_install.ps1` 실행.
- 17번: `%APPDATA%\atlascli`. 1번·12번 문구는 spec 7-10 그대로.

- [ ] **Step 1: 실패하는 시험** — 임시 `LOCALAPPDATA` 의 가짜 atlas + `PATH` 앞세움으로: `--menu 4` 가 입력 없이 끝나고 출력에 `1.56.0`; `--diag` 가 키트 복사본에 `atlas-diagnostics.txt` 를 만들고 5초 안에 끝남; 본문에 `winget`·`MSI` 없음; `.config\atlascli` 를 여는 줄 없음; 파일이 CP949 로 읽히고 맨 `LF` 0개. 입력은 `Popen` 처럼 한 줄씩 보낸다(파일 stdin 은 `chcp`·`set /p` 가 먹는다).
- [ ] **Step 2:** FAIL  - [ ] **Step 3:** 수정  - [ ] **Step 4:** `FAIL 0`

### Task 6: 창 서버

**Files:** Create `tools/dashboard/dash_server.ps1`, `tests/server.ps1`, `tests/test_server.ps1`

**Interfaces — Consumes:** Task 1·2 함수, `_install.ps1`, `_uninstall.ps1 -Settings`, `RUN.bat --menu/--diag`.
**Produces:** 환경 `DASH_DIR`(작업 폴더)·`KIT_DIR`·`KIT_SCREEN(home|install|uninstall)`, 매개변수 `-Browser <경로>`(기본: Edge→Chrome 탐색). 표식 파일 `server`(`포트 토큰`, 듣기 시작) · `ready`(**첫 인증된 `/api/ping` 뒤**) · `fail` · `abort`(읽기).

| 경로 | 입력 → 출력 |
|---|---|
| `GET /` | `__KIT_TOKEN__`·`__KIT_NONCE__`·`__KIT_SCREEN__` 치환한 화면 + nonce CSP |
| `/api/ping`, `/api/bye` | 생존 신호 |
| `GET /api/state` | `{installed,version,otherAtlas[],loggedIn,account,project,running,autoInstall}` (autoInstall: 시작 화면이 install 이거나, home 인데 atlas 가 하나도 없을 때. 설치를 한 번 시작하면 거짓) |
| `POST /api/query {what}` | `whoami|version|latest|projects|clusters|orgs|config|help` → `{ok,exit,text,data}` |
| `POST /api/project {id}` | `^[0-9a-f]{24}\z` 만 → `config set project_id` |
| `POST /api/logout` | `auth logout --force` |
| `POST /api/run {act,settings,confirm}` | `install|update|uninstall`; uninstall 은 `settings∈Remove|Keep`, `confirm` 은 참(true)이어야 함 |
| `GET /api/log?from=` | `{off,text,running,rc}` |
| `POST /api/menu {go}` | `^(1|12|15)\z` → 새 검은 창 `RUN.bat --menu <go>` |
| `POST /api/open {kind}` | `docs|guide|kit|config` (주소·경로는 서버가 정함) |
| `POST /api/diag`, `/api/quit` | 진단 저장(`RUN.bat --diag`) / 종료 |

규칙: `Host`=`127.0.0.1:<port>` 와 토큰 둘 다 맞아야 함. 조회 자식은 stdin 을 닫고 60초 넘으면 프로세스 트리 종료 후 `ok=false`. 설치·제거는 named mutex `Local\MdbAtlasKitRun` 으로 하나만. atlas 출력은 UTF-8, 스크립트 로그는 CP949 로 읽음. 종료 판정·정리는 참고 서버의 `Test-Exit` 를 따르되, 설치·제거가 돌고 있으면 끝날 때까지 서버를 끝내지 않는다. `query config` 결과에서 `private_api_key|public_api_key|access_token|refresh_token|client_secret` 줄의 값은 `(가림)` 으로 바꾼다. 브라우저를 못 띄우면 `fail` 을 쓰고 끝난다.

- [ ] **Step 1: 실패하는 시험** (`server.ps1`: `Start-TestServer`, `Invoke-Api`; `-Browser` 에는 `Add-Type -OutputType WindowsApplication` 으로 만든 아무것도 안 하는 exe)
  - 없는 경로를 `-Browser` 로 주면 `fail` 생김
  - `atlas` 없는 임시 `LOCALAPPDATA`: `state.installed=false` 이고 오류 없음
  - 가짜 `config describe default`(글 형식)에 `private_api_key  SECRET123` 를 넣으면 `query config` 응답에 `SECRET123` 없음
  - ping 전에는 `ready` 없음, ping 뒤 있음
  - 토큰 틀림 403, `Host` 틀림 403
  - `state`: ok 모드 `installed=true, version='1.56.0', loggedIn=true, project=0123…`; loggedout 모드 `loggedIn=false`
  - `menu {go:'2'}`·`{go:"1`n"}` 400, `project {id:'x'}` 400, `confirm` 없는 `run uninstall` 400 그리고 가짜 로그에 `logout` 없음
  - `hang` 모드에서 `query projects` 가 70초 안에 `ok=false`, 그 뒤 `ping` 정상
  - `abort` 파일을 두면 서버가 끝남
- [ ] **Step 2:** FAIL  - [ ] **Step 3:** 구현  - [ ] **Step 4:** `FAIL 0`

### Task 7: 화면

**Files:** Create `tools/dashboard/dashboard.html`, `tests/test_html.ps1`

**Interfaces — Consumes:** Task 6 의 API. `POST` 는 `X-Kit-Token` 머리글.

- spec 6장 배치. 버튼마다 `data-menu="<RUN 번호>"`(1~18, 0=닫기). 화면: 첫 화면, 설치, 제거 확인(지울 것 목록 + "설정 · 로그인도 삭제" 체크: `otherAtlas` 있으면 꺼짐, 버튼 1번, 글자 입력 없음), 진행(기록), 결과, 목록(프로젝트는 "기본으로" 버튼), 도움말.
- 결과 판정은 `rc` 만: `0` 성공 / `11` 은 "다시 시도"·"설정 · 로그인은 남기고 프로그램만 제거" / 그 밖 실패 + 기록. `rc` 없이 끊기면 "확인 못 함".
- 로그인 전 목록은 "로그인하기", 프로젝트 없는 클러스터는 "기본 프로젝트 고르기". 진단 저장은 한 번에, 결과에 담긴 정보(이메일·PC 이름·PATH) 안내. `state.autoInstall` 이면 화면이 뜨자마자 `run install`. 오류는 쉬운 말 + 원문.
- 화면에 넣는 도구 출력은 `textContent` 만 사용.
- 머리에 설치(버전)·로그인·기본 프로젝트 상태, `글자 크게`, `도움말`. "지금 할 일": 설치 안 됨 → 설치, 로그인 안 됨 → 로그인, 기본 프로젝트 없음 → 프로젝트 고르기, 그 밖 → 클러스터 보기.
- 창이 다시 앞으로 오면(`focus`) 상태를 다시 읽는다(검은 창 로그인 뒤).
- 제거 확인 화면에 백업·재로그인 안내(Task 4 와 같은 내용).

- [ ] **Step 1: 실패하는 시험** — 1~18·0 의 `data-menu` 모두 있음; `__KIT_TOKEN__`·`__KIT_NONCE__` 있음; `src="http`·`<link`·`@import`·`innerHTML` 없음; 모든 `<script>` 에 `nonce`
- [ ] **Step 2:** FAIL  - [ ] **Step 3:** 작성(색·글꼴은 참고 `dashboard.html`)  - [ ] **Step 4:** `FAIL 0`
- [ ] **Step 5:** 가짜 atlas 서버를 띄워 브라우저 자동화로 폭 400·760·1200 캡처: 가로 넘침 0, 콘솔 오류 0. 첫 화면·제거 확인·결과 3장을 사용자에게 보여 줌

### Task 8: `bat` 에서 창 띄우기

**Files:** Create `_dashboard.bat`; Modify `시작하기.bat`, `INSTALL.bat`, `RUN.bat`, `UNINSTALL.bat`, `.gitattributes`(`tests/**`·새 파일 확인); Create `tests/test_launch.ps1`

**Interfaces — Produces:** `call "%~dp0_dashboard.bat" <home|install|uninstall>` → `errorlevel 0` 열림 / `1` 검은 창. 30초 대기, 실패 시 `abort` 를 쓰고 "대시보드를 열지 못해 예전 방식(검은 창)으로 엽니다." 출력.

- 인자 없음 → 창 시도(`시작하기`·`RUN`=home). `--classic` → 기존 흐름. `시작하기.bat` 이 부르는 세 `bat` 에는 `--classic` 을 붙인다. 검은 창 방식에서 설치 여부 Y/N 질문을 없애고, INSTALL·UNINSTALL 성공 뒤 `pause` 를 `timeout /t 10` 으로. `_dashboard.bat` 은 `DisableDelayedExpansion` 상태에서 경로를 다룬다.

- [ ] **Step 1: 실패하는 시험**
  - 키트를 임시 `한글 kit (1) & !` 폴더에 복사해 `dashboard.html` 을 지운 뒤 `_dashboard.bat home` → 10초 안에 exit 1
  - 같은 복사본에서 `Start-TestServer` → `/api/menu` 가 쓰는 명령줄로 `RUN.bat --menu 0` 이 실행되어 exit 0
  - `UNINSTALL.bat --classic` 에 `n` 입력 → "취소" 출력, 변화 없음
  - 모든 `.bat` 이 CP949, 맨 `LF` 0개, 가장 긴 줄 512바이트 이하; 모든 `.ps1` 이 BOM
  - `시작하기.bat`·`RUN.bat` 은 `_dashboard.bat" home`, `INSTALL.bat` 은 `install`, `UNINSTALL.bat` 은 `uninstall` 을 부른다
- [ ] **Step 2:** FAIL  - [ ] **Step 3:** 구현  - [ ] **Step 4:** `FAIL 0`
- [ ] **Step 5:** 복사본에서 실제 Edge 로 1회 열기(조회만, 설치·제거 버튼은 누르지 않음) → 창이 뜨고 닫으면 서버 프로세스가 남지 않음

### Task 9: 문서와 마무리

**Files:** Modify `README.md`, `README.en.md`, `GUIDE.md`, `GUIDE.en.md`

- 창 사용법 추가, `--classic` 안내, 설정 위치 `%APPDATA%\atlascli`, 업데이트·로그인·제거 선택 설명, 파일 표에 새 파일. 네 파일의 내용이 서로 같아야 함.

- [ ] **Step 1:** 고친 뒤 `.config` 는 "예전 위치" 설명에만 남고 `winget` 언급이 없는지 검색
- [ ] **Step 2:** `tests\run.ps1` 전체 `FAIL 0`, `git status` 에 의도한 파일만
- [ ] **Step 3:** 보고: 확인한 것 / 확인 못 한 것(새 PC 첫 실행, 실제 설치·제거·로그인 계정 조회, PDF 4개는 옛 내용)
