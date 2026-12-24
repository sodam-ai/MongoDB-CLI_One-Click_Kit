# MongoDB Atlas CLI 원클릭 키트 (왕초보용)

> Windows에서 **더블클릭**으로 MongoDB Atlas CLI를 설치 · 사용 · 제거하는 키트입니다.
> 컴퓨터와 명령어가 처음인 분도 따라 할 수 있게 만들었습니다. **관리자 권한(예/아니오 팝업) 없이** 설치됩니다.
>
> ⚠️ **비공식 도구**입니다. MongoDB, Inc.가 만들거나 승인·후원한 제품이 아닙니다.

- 한국어(이 문서) · English: [`README.en.md`](./README.en.md)
- 왕초보 단계별 가이드: [`GUIDE.md`](./GUIDE.md) · English: [`GUIDE.en.md`](./GUIDE.en.md)

---

## 목차

1. [이게 뭔가요?](#1-이게-뭔가요)
2. [주요 기능](#2-주요-기능)
3. [준비물과 필요 프로그램](#3-준비물과-필요-프로그램)
4. [다운로드](#4-다운로드)
5. [빠른 시작](#5-빠른-시작)
6. [설치](#6-설치)
7. [실행과 사용](#7-실행과-사용)
8. [설정과 환경 변수](#8-설정과-환경-변수)
9. [작동 방식과 구조](#9-작동-방식과-구조)
10. [제거](#10-제거)
11. [업데이트와 변경 기록](#11-업데이트와-변경-기록)
12. [명령어 정리](#12-명령어-정리)
13. [시험 · 빌드 · 배포](#13-시험--빌드--배포)
14. [파일과 폴더 위치](#14-파일과-폴더-위치)
15. [보안 · 개인정보 · 운영 주의](#15-보안--개인정보--운영-주의)
16. [문제 해결](#16-문제-해결)
17. [자주 묻는 질문](#17-자주-묻는-질문)
18. [라이선스 · 저작권 · 상표 · 상업적 이용](#18-라이선스--저작권--상표--상업적-이용)

---

## 1. 이게 뭔가요?

| 이름 | 쉬운 뜻 |
|---|---|
| **MongoDB Atlas** | 인터넷(클라우드)에 데이터를 보관하는 데이터베이스 서비스 ("인터넷 창고") |
| **Atlas CLI** | 그 서비스를 키보드 명령어로 다루는 MongoDB의 프로그램 ("창고 리모컨") |
| **이 키트** | 그 프로그램을 대신 설치해 주고, 한국어 화면의 버튼으로 쓰게 해 주는 도우미 |

---

## 2. 주요 기능

- **더블클릭 설치**: 공식 서버에서 Atlas CLI를 받아 내 사용자 폴더에 설치합니다. 관리자 권한이 필요 없습니다.
- **대시보드 창**: 설치 버전 · 로그인 · 기본 프로젝트 상태를 보여 주고, 다음에 누를 버튼을 알려 줍니다.
- **내 자원 보기**: 프로젝트 · 클러스터 · 조직을 표로 보고, 기본 프로젝트를 버튼으로 고릅니다.
- **안전한 업데이트**: 새 파일이 실행되지 않으면 쓰던 버전으로 되돌립니다.
- **안전한 제거**: 설정을 바탕화면에 백업하고 로그아웃한 뒤 지웁니다. 중간에 실패하면 멈춥니다.
- **검은 창 메뉴**: 창을 띄울 수 없는 PC에서는 번호를 고르는 예전 방식으로 이어집니다.

---

## 3. 준비물과 필요 프로그램

| 구분 | 항목 | 없으면 생기는 일 |
|---|---|---|
| **필수** | Windows 10 · 11 64비트(x86-64) 또는 Windows Server 2016 · 2019 ([Atlas CLI 공식 호환 목록](https://www.mongodb.com/docs/atlas/cli/current/compatibility/)) | 설치 파일이 맞지 않습니다 |
| **필수** | Windows PowerShell 5.1 (Windows 10 · 11에 기본 포함) | 설치 · 제거 · 창이 동작하지 않습니다 |
| **필수** | 인터넷 연결 | 내려받기 · 로그인 · 조회가 안 됩니다 |
| **필수** | [MongoDB Atlas 계정](https://www.mongodb.com/cloud/atlas/register) | 설치는 되지만 로그인과 조회가 안 됩니다 |
| 선택 | Microsoft Edge 또는 Chrome | 대시보드 창 대신 검은 창 메뉴가 열립니다 |

- 따로 설치할 프로그램은 없습니다.
- 디스크 공간은 설치 후 약 60MB입니다 (1.60.3 기준). 내려받는 파일은 약 20MB입니다.
- ARM 방식 PC는 공식 호환 목록에 없습니다.

---

## 4. 다운로드

**방법 A — ZIP으로 받기 (권장)**

1. [GitHub 저장소](https://github.com/sodam-ai/MongoDB-CLI_One-Click_Kit) 를 엽니다.
2. 초록색 **Code** 버튼 → **Download ZIP** 을 누릅니다.
3. 받은 ZIP 파일을 오른쪽 클릭 → **압축 풀기** 합니다.
4. 풀린 폴더를 엽니다. ✅ `시작하기.bat` 파일이 보이면 성공입니다.

> ❗ **ZIP 안에서 바로 실행하지 마세요.** 반드시 압축을 먼저 모두 풀어야 합니다.

**방법 B — Git으로 받기**

```bash
git clone https://github.com/sodam-ai/MongoDB-CLI_One-Click_Kit.git
```

---

## 5. 빠른 시작

1. 처음 한 번, [MongoDB Atlas 계정](https://www.mongodb.com/cloud/atlas/register)을 만듭니다.
2. **`시작하기.bat`** 을 더블클릭합니다. → 대시보드 창이 뜨고, atlas가 없으면 **바로 설치**합니다.
3. **"설치 완료"** 가 보이면 **"처음으로"** 를 누릅니다.
4. **"지금 할 일"** 의 **로그인** 버튼을 누릅니다. → 검은 창과 브라우저가 열립니다.
5. 로그인한 뒤 창으로 돌아와 **기본 프로젝트**를 고르고 **클러스터 보기**를 누릅니다.

헷갈리면 **`시작하기.bat`** 하나만 기억하세요.

---

## 6. 설치

### 방법 A — 가장 쉬움

`시작하기.bat` 을 더블클릭합니다. 컴퓨터에 atlas가 하나도 없으면 설치가 바로 시작됩니다. 끝날 때까지 기다리세요.

> 다른 방법으로 설치한 atlas가 이미 있으면 자동 설치하지 않고 그 atlas를 씁니다. 화면의 **"키트로 설치"** 버튼으로 키트 판을 따로 설치할 수 있습니다.

### 방법 B — 직접

`INSTALL.bat` 을 더블클릭합니다. 창이 뜨고 바로 설치합니다.

### 창 대신 검은 창으로

파일 이름 뒤에 `--classic` 을 붙입니다. 예: `INSTALL.bat --classic`

### 설치가 잘 됐는지 확인

대시보드 맨 위에 **설치 버전**(예: `설치 1.60.3`)이 보이면 됩니다. 새 명령창(cmd)에서 `atlas --version` 을 쳐도 됩니다.

---

## 7. 실행과 사용

`시작하기.bat` 또는 `RUN.bat` 을 더블클릭하면 대시보드 창이 뜹니다. 창을 닫으면 프로그램도 끝납니다. 설치 · 제거 중에 닫아도 작업은 끝까지 진행됩니다.

### 대시보드 버튼

| 묶음 | 버튼 |
|---|---|
| 계정 | 로그인 ⧉ · 로그아웃 · 내 정보 · 최초 설정 ⧉ |
| 내 자원 | 프로젝트 · 클러스터 · 조직 · 현재 설정 · 기본 프로젝트 |
| 관리 | 버전 · 업데이트 확인 · 업데이트 · 제거 · 진단 저장 |
| 더보기 | 직접 명령 ⧉ · 명령 도움말 · 설명서 · 키트 폴더 · 설정 폴더 · 닫기 |

- **⧉** 표시는 글자를 직접 입력해야 하는 일이라 검은 창이 새로 열립니다.
- **로그인** 때 방식을 물으면, 처음이라면 `UserAccount` 가 선택된 상태에서 **Enter** 를 누르세요.
- **"로그인 확인 실패 (응답 없음)"** 이 보이면 인터넷을 확인하고 **"다시 확인"** 을 누르세요.
- 목록은 한 번에 **500개**까지 보여 줍니다. 더 많으면 화면에 안내가 나옵니다.
- **글자 크게** 버튼으로 글씨를 키울 수 있습니다.

### 검은 창 메뉴 (`RUN.bat --classic`)

번호를 입력하고 **Enter** 를 누릅니다.

| 번호 | 하는 일 | 실제 명령 |
|---|---|---|
| 1 | 로그인 | `atlas auth login` |
| 2 | 로그아웃 | `atlas auth logout --force` |
| 3 | 내 정보 확인 | `atlas auth whoami` |
| 4 | 버전 보기 | `atlas --version` |
| 5 | 업데이트 확인 | GitHub에서 최신 버전 번호 확인 |
| 6 | 최신으로 업데이트 | 키트 설치 절차 다시 실행 |
| 7 | 내 프로젝트 목록 | `atlas projects list --limit 500` |
| 8 | 내 클러스터 목록 | `atlas clusters list --limit 500` |
| 9 | 조직 목록 | `atlas organizations list --limit 500` |
| 10 | 현재 설정 보기 | `atlas config describe default` |
| 11 | 기본 프로젝트 설정 | `atlas config set project_id` |
| 12 | 최초 설정 (예전 방식) | `atlas config init` |
| 13 | 도움말 | `atlas --help` |
| 14 | 온라인 설명서 | 브라우저로 공식 문서 열기 |
| 15 | 직접 명령 입력 | `atlas <입력한 내용>` |
| 16 | 키트 폴더 열기 | — |
| 17 | 설정 폴더 열기 | — |
| 18 | 진단 파일 저장 | `atlas-diagnostics.txt` 만들기 |
| 0 | 종료 | — |

> **12번 안내**: Atlas CLI 1.60.3은 `config init` 을 예전 명령으로 분류하고 `atlas auth login` 을 쓰라고 안내합니다. 처음이라면 **1번 로그인**을 쓰세요.

---

## 8. 설정과 환경 변수

**이 키트를 쓰기 위해 직접 정해야 하는 환경 변수는 없습니다.** 설정 파일을 편집할 필요도 없습니다.

| 하고 싶은 것 | 방법 |
|---|---|
| 기본 프로젝트 정하기 | 창의 **"기본 프로젝트"** → 목록에서 **"기본으로"** |
| 현재 설정 보기 | 창의 **"현재 설정"** (비밀값은 `(가림)` 으로 표시) |
| Atlas CLI의 사용 정보 전송 끄기 | **"직접 명령 ⧉"** → `config set telemetry_enabled false` |

- Atlas CLI는 **사용 정보 전송(telemetry)이 기본으로 켜져 있습니다** ([공식 설명](https://www.mongodb.com/docs/atlas/cli/current/telemetry/)). 원치 않으면 위 명령으로 끄세요.
- 이미 `MONGODB_ATLAS_...` 환경 변수에 로그인 정보를 넣어 둔 PC라면, Atlas CLI는 그 값을 먼저 씁니다 ([공식 설명](https://www.mongodb.com/docs/atlas/cli/current/atlas-cli-env-variables/)). 키트는 이런 변수를 만들거나 바꾸지 않습니다.
- 키트가 바꾸는 시스템 설정은 **내 계정의 PATH**(명령어를 찾는 폴더 목록)에 항목 하나를 더하는 것뿐입니다.

---

## 9. 작동 방식과 구조

아래 그림은 GitHub에서 그림으로 보입니다. 그림을 지원하지 않는 프로그램에서는 코드로 보이므로, 그림마다 글 설명을 함께 적었습니다.

### 9-1. 처음 쓰는 순서

처음 한 번은 위에서 아래로 진행합니다.

```mermaid
flowchart TD
  signup["Atlas 계정 가입 (웹)"] --> start["시작하기.bat 더블클릭"]
  start --> install["설치 (처음 1회)"]
  install --> login["로그인"]
  login --> project["기본 프로젝트 고르기"]
  project --> clusters["클러스터 보기"]
```

글로 보면: 계정 가입 → `시작하기.bat` → 설치 → 로그인 → 기본 프로젝트 → 클러스터 보기. 다음부터는 `시작하기.bat` 만 누릅니다.

### 9-2. 설치할 때 일어나는 일

```mermaid
flowchart TD
  net{"인터넷 연결됨?"}
  net -- "아니오" --> stop3["중단 (코드 3)"]
  net -- "예" --> ver["최신 버전 확인 (실패하면 1.56.0)"]
  ver --> dl["공식 서버에서 zip 내려받기"]
  dl --> check{"올바른 zip 이고 atlas.exe 가 있음?"}
  check -- "아니오 · 내려받기 실패" --> stop3
  check -- "예" --> put["내 사용자 폴더에 복사 (쓰던 파일은 백업)"]
  put --> run{"atlas --version 이 실행됨?"}
  run -- "아니오 · 복사 실패" --> back["쓰던 파일 되돌리기 (코드 4)"]
  run -- "예" --> addpath["내 PATH 에 등록"]
  addpath --> done["설치 완료"]
```

| 단계 | 하는 일 | 실패하면 |
|---|---|---|
| 1 | 인터넷과 최신 버전 확인 | 버전 확인만 실패하면 1.56.0을 받습니다 |
| 2 | `fastdl.mongodb.org` 에서 zip 내려받기 | 중단 (코드 3) |
| 3 | 크기(1MB 이상)와 zip 형식, `atlas.exe` 유무 확인 | 중단 (코드 3) |
| 4 | 쓰던 파일을 백업하고 새 파일 복사 후 실행 확인 | 쓰던 파일로 되돌림 (코드 4) |
| 5 | 내 PATH에 등록 | — |

`Program Files`(관리자 영역)를 건드리지 않아서 관리자 팝업이 뜨지 않습니다.

> ⚠️ 키트는 받은 파일의 **디지털 서명이나 체크섬을 자동으로 검사하지 않습니다.** 직접 확인하려면 PowerShell에서 아래를 실행하세요. `Status` 가 `Valid` 이고 서명자에 `MongoDB, Inc.` 가 보이면 정상입니다.
>
> ```powershell
> Get-AuthenticodeSignature "$env:LOCALAPPDATA\Programs\MongoDBAtlasCLI\bin\atlas.exe" | Format-List Status, SignerCertificate
> ```

### 9-3. 전체 구조

```mermaid
flowchart LR
  user(["사용자"]) --> bat["bat 파일 4개"]
  subgraph pc["내 PC"]
    bat --> open["dash_open.ps1"]
    open --> server["dash_server.ps1 (127.0.0.1 전용)"]
    window["Edge · Chrome 앱 창 (dashboard.html)"] <--> server
    server --> scripts["_install.ps1 · _uninstall.ps1"]
    server --> atlas["atlas.exe"]
    atlas --> store["설정 폴더 · Windows 보안 저장소"]
  end
  scripts --> web["fastdl.mongodb.org · github.com"]
  server --> web
  atlas --> cloud["MongoDB Atlas 서비스"]
```

| 부분 | 역할 |
|---|---|
| bat 파일 | 사용자가 더블클릭하는 입구. 창을 못 열면 검은 창으로 이어짐 |
| `dash_server.ps1` | 이 PC 안에서만 도는 작은 서버. 정해진 일만 실행 |
| `dashboard.html` | 창에 보이는 화면 |
| `_install.ps1` · `_uninstall.ps1` | 실제 설치 · 제거 |
| `atlas.exe` | MongoDB의 프로그램. 로그인과 조회를 담당 |

검은 창 메뉴(`--classic`)는 서버 없이 `atlas.exe` 를 바로 실행합니다.

### 9-4. 버튼을 누르면 (데이터 흐름)

"클러스터" 버튼을 눌렀을 때의 순서입니다.

```mermaid
sequenceDiagram
  participant U as 사용자
  participant W as 대시보드 창
  participant S as 로컬 서버
  participant A as atlas.exe
  participant M as MongoDB Atlas
  U->>W: 클러스터 버튼
  W->>S: 조회 요청 (일회용 비밀 값 첨부)
  S->>S: 주소, 비밀 값, 허용 목록 확인
  S->>A: clusters list --limit 500 -o json
  A->>M: 조회
  M-->>A: 결과
  A-->>S: JSON
  S-->>W: 표에 쓸 데이터
  W-->>U: 표로 표시
```

글로 보면: 창 → 로컬 서버(확인) → `atlas.exe` → Atlas 서비스 → 같은 길로 되돌아와 표로 보입니다. 키트 제작자의 서버를 거치지 않습니다.

---

## 10. 제거

1. 대시보드 창의 **"제거"** 버튼, 또는 **`UNINSTALL.bat`** 을 더블클릭합니다.
2. 지우는 것을 확인하고 **"제거하기"** 를 누릅니다. 글자를 입력하지 않습니다.
3. **"설정 · 로그인도 삭제"** 체크를 끄면 프로그램만 지웁니다.
   - 다른 방법으로 설치한 atlas가 있거나 상태를 읽지 못하면 이 체크는 **꺼진 채**로 시작합니다.

```mermaid
flowchart TD
  pick{"설정 · 로그인도 삭제?"}
  pick -- "남김" --> remove["프로그램 폴더 삭제"]
  pick -- "삭제" --> backup{"바탕화면 백업 성공?"}
  backup -- "아니오" --> stop10["아무것도 안 지움 (코드 10)"]
  backup -- "예" --> logout{"로그아웃 성공?"}
  logout -- "아니오" --> stop11["아무것도 안 지움 (코드 11)"]
  logout -- "예" --> remove
  remove --> unpath["PATH 에서 제거"]
  unpath --> clean["설정 폴더 삭제 (삭제를 고른 경우)"]
  clean --> done["제거 완료"]
```

글로 보면: (삭제를 고르면) 백업 → 로그아웃 → 프로그램 삭제 → PATH 정리 → 설정 삭제. 백업이나 로그아웃에 실패하면 지우기 전에 멈춥니다.

- 로그아웃에 실패하면 **"다시 시도"** 또는 **"설정 · 로그인은 남기고 프로그램만 제거"** 를 고릅니다.
- atlas 창이 열려 있어 파일을 지우지 못하면 알려 줍니다 (코드 12). 창을 닫고 다시 하세요.
- atlas 프로그램이 이미 없으면 로그아웃은 건너뛰며, Windows 보안 저장소에 로그인 정보가 남을 수 있습니다.
- 다른 방법으로 설치한 atlas는 지우지 않습니다.
- 검은 창 방식(`UNINSTALL.bat --classic`)은 **Y / N** 키 한 번으로 확인합니다.

---

## 11. 업데이트와 변경 기록

- **확인**: 창의 **"업데이트 확인"** (검은 창 `5`)
- **업데이트**: 창의 **"업데이트"** (검은 창 `6`), 또는 `INSTALL.bat` 다시 실행
- 업데이트 전에 atlas를 쓰는 검은 창을 모두 닫으세요.
- **키트 자체**를 업데이트하려면 ZIP을 다시 받거나 `git pull` 합니다.

<details>
<summary>키트 변경 기록 (Git 기록 기준)</summary>

**2026-12-25**
- `bat` 을 실행하면 대시보드 창이 뜹니다. 검은 창 방식은 `--classic`.
- 설치 · 업데이트에 실패하면 쓰던 파일을 되돌립니다.
- PATH · 제거 · 업데이트 관련 결함을 고쳤습니다.
- 로그인 확인에 응답이 없으면 "로그인 안 됨"으로 단정하지 않고 따로 알립니다.
- 목록은 500개까지 보여 주고, 더 있으면 알립니다.
- ZIP을 풀지 않고 실행하면 안내 후 멈춥니다.
- 대시보드 창을 열 때 Edge가 Windows 계정으로 자동 로그인해 즐겨찾기 등이 임시 폴더로 동기화되지 않게 막았습니다.

**2026-06-19**
- 관리자 권한이 필요 없는 zip 설치 방식으로 바꿨습니다.
- 한국어 병기 메뉴와 `시작하기.bat` 을 추가했습니다.
- 한/영 설명서와 LICENSE · NOTICE를 정비했습니다.

**2026-05-31**
- 첫 버전.

</details>

---

## 12. 명령어 정리

### 키트 실행

| 실행 | 뜻 |
|---|---|
| `시작하기.bat` | 대시보드 창 |
| `INSTALL.bat` | 창을 열고 설치 |
| `RUN.bat` | 대시보드 창 |
| `UNINSTALL.bat` | 창의 제거 확인 화면 |
| 위 파일 + `--classic` | 검은 창 방식 |
| `RUN.bat --menu 8` | 메뉴 번호 하나만 실행 (예: 8번) |
| `RUN.bat --diag` | 진단 파일만 만들기 |

### 직접 명령 (창의 "직접 명령 ⧉" 또는 검은 창 `15`)

`atlas` 는 빼고 입력합니다. 빈 Enter로 닫습니다.

| 입력 | 뜻 |
|---|---|
| `auth login` | 로그인 |
| `auth whoami` | 내 계정 확인 |
| `projects list` | 프로젝트 목록 |
| `clusters list` | 클러스터 목록 |
| `clusters describe <이름>` | 클러스터 자세히 |
| `organizations list` | 조직 목록 |
| `config describe default` | 현재 설정 |
| `<명령> --help` | 그 명령의 도움말 |

일반 명령창에서는 앞에 `atlas` 를 붙입니다. 예: `atlas clusters list`

---

## 13. 시험 · 빌드 · 배포

일반 사용자는 이 장을 건너뛰어도 됩니다.

### 시험

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests\run.ps1
```

- 마지막 줄이 `FAIL 0` 이면 통과입니다.
- 일부만: `... tests\run.ps1 -Filter test_server.ps1`
- 임시 폴더, 가짜 `atlas.exe`, 시험용 레지스트리 키를 쓰며 실제 설치 · 로그인을 건드리지 않습니다.

### 빌드

빌드 단계는 없습니다. 파일을 그대로 실행합니다.

### 배포 (키트 관리자용)

1. 시험을 실행해 `FAIL 0` 을 확인합니다.
2. 새 branch에 commit 하고 push 합니다.
3. Pull Request를 만들어 확인한 뒤 `main` 에 merge 합니다.
4. 사용자는 GitHub의 **Download ZIP** 으로 최신 파일을 받습니다.

> `.bat` 파일은 **CP949 + CRLF** 형식을 유지해야 합니다. UTF-8 편집기로 저장하면 한글이 깨지고 실행이 잘못될 수 있습니다. `.ps1` 은 UTF-8(BOM)입니다.

---

## 14. 파일과 폴더 위치

### 키트 안

```text
MongoDB-CLI_One-Click_Kit/
├─ 시작하기.bat          처음 누르는 파일
├─ INSTALL.bat           설치
├─ RUN.bat               사용
├─ UNINSTALL.bat         제거
├─ _dashboard.bat        창 열기 (직접 실행하지 않음)
├─ _install.ps1          설치 작업
├─ _uninstall.ps1        제거 작업
├─ _common.ps1           공통 기능
├─ tools/dashboard/      창을 여는 스크립트 · 로컬 서버 · 화면
├─ tests/                점검용 시험
├─ docs/superpowers/     대시보드 설계 · 작업 계획 기록
├─ README(.en).md        설명서
├─ GUIDE(.en).md         왕초보 가이드
├─ README · GUIDE .pdf   예전 내용의 PDF (갱신되지 않음, .md 를 보세요)
└─ LICENSE · NOTICE      라이선스 · 고지
```

`bat` 파일만 따로 복사하면 동작하지 않습니다. **폴더째** 옮기세요.

### 설치 · 사용 후 생기는 것

| 위치 | 내용 |
|---|---|
| `%LOCALAPPDATA%\Programs\MongoDBAtlasCLI\bin\atlas.exe` | 설치된 프로그램 |
| `%APPDATA%\atlascli` | Atlas CLI 설정 (예전 위치 `%USERPROFILE%\.config\atlascli` 도 함께 정리) |
| Windows 보안 저장소 | 로그인 정보 |
| 바탕화면 `atlascli-backup-날짜-시간` | 제거할 때의 설정 백업 |
| 키트 폴더 `atlas-diagnostics.txt` | "진단 저장" 결과 |
| `%TEMP%\mdbkit-dash-…` | 창이 열려 있는 동안 쓰는 임시 폴더 (끝날 때 삭제) |

---

## 15. 보안 · 개인정보 · 운영 주의

- **네트워크**: 키트가 접속하는 곳은 `fastdl.mongodb.org`(내려받기)와 `github.com`(최신 버전 번호)입니다. 로그인과 조회는 `atlas.exe` 가 MongoDB 서비스와 직접 통신합니다. 키트 제작자에게 보내는 정보는 없습니다.
- **로컬 서버**: 대시보드 서버는 `127.0.0.1`(이 PC 안)에서만 열리고, 실행할 때마다 새로 만드는 비밀 값이 있어야 응답합니다. 창이 시킬 수 있는 일은 정해진 목록뿐입니다.
- **비밀번호**: 로그인은 브라우저의 MongoDB 화면에서 합니다. 키트는 비밀번호를 받지 않습니다.
- **진단 파일**에는 로그인 이메일 · PC 이름 · 사용자 이름 · PATH가 들어 있습니다. 공개된 곳에 올리지 마세요.
- **백업 폴더**에는 API 키 같은 비밀값이 있을 수 있습니다. 남에게 주지 말고, 필요 없으면 지우세요.
  - 바탕화면이 OneDrive 같은 서비스로 **동기화되는 PC라면 백업도 클라우드에 올라갑니다.**
  - 백업은 로그아웃 전에 만들어지므로, 제거가 로그아웃 실패(코드 11)로 멈춰도 남습니다. 다시 시도할 때마다 새로 생기니 확인해서 지우세요.
- **여럿이 쓰는 PC**에서는 사용 후 로그아웃하세요.
- **직접 명령**은 실제 계정에 바로 반영됩니다. 클러스터를 만들거나 지우는 명령은 요금이 생기거나 데이터가 사라질 수 있습니다.

---

## 16. 문제 해결

| 증상 | 해결 |
|---|---|
| 파란 "Windows의 PC 보호"(SmartScreen) 창 | 인터넷에서 받은 파일이라 한 번 확인하는 것입니다. 출처(위 GitHub 저장소)가 맞으면 **추가 정보 → 실행** |
| "압축(ZIP) 파일을 먼저 모두 푼 뒤…" | ZIP을 모두 풀고, 풀린 폴더에서 다시 실행 |
| 대시보드 창이 안 뜨고 검은 창이 열림 | Edge · Chrome이 없거나 보안 정책이 막은 것입니다. 검은 창 방식으로 그대로 쓸 수 있습니다 |
| 창에 "연결이 끊겼습니다" | 창을 닫고 `bat` 을 다시 더블클릭 |
| "로그인 확인 실패 (응답 없음)" | 인터넷 확인 후 **다시 확인** |
| 설치했는데 `atlas` 를 못 찾음 | 명령창을 새로 열거나 PC를 다시 시작 |
| 다운로드 실패 (코드 3) | 인터넷과 방화벽 확인. 회사 · 학교망이면 다른 망에서 시도 |
| 설치 실패 (코드 4) | atlas 창을 모두 닫고 다시 실행. 백신이 막았는지 확인 |
| 로그인이 안 됨 | [계정](https://www.mongodb.com/cloud/atlas/register)이 있는지 확인. 환경 변수 `MONGODB_ATLAS_...` 가 있으면 그 값이 먼저 쓰입니다 |
| 메모장에서 `bat` 한글이 깨짐 | 저장하지 말고 닫으세요. 더블클릭으로 실행하면 정상입니다 |
| 그래도 안 됨 | 창의 **"진단 저장"** 으로 파일을 만들어, 개인정보를 지운 뒤 도움을 요청하세요 |

---

## 17. 자주 묻는 질문

**돈이 드나요?**
키트는 무료입니다. Atlas 서비스에는 무료 등급(M0, 저장 공간 512MB)과 유료 등급이 있습니다. 요금과 조건은 바뀔 수 있으니 [공식 요금표](https://www.mongodb.com/pricing)를 확인하세요 (2026-12-25 확인).

**관리자 권한이 필요한가요?**
아니요. 설치 · 업데이트 · 제거 모두 필요 없습니다.

**Mac이나 Linux에서도 되나요?**
아니요. Windows 전용입니다. 다른 운영체제는 [공식 설치 안내](https://www.mongodb.com/docs/atlas/cli/current/install-atlas-cli/)를 보세요.

**이미 atlas를 설치해 둔 PC에서는요?**
그 atlas를 그대로 씁니다. 제거할 때도 지우지 않습니다.

**키트 폴더를 옮기거나 지워도 되나요?**
됩니다. 설치된 atlas는 다른 폴더에 있어 영향이 없습니다. 제거할 때는 키트를 다시 받으면 됩니다.

---

## 18. 라이선스 · 저작권 · 상표 · 상업적 이용

> ⚖️ 아래는 **참고용 안내이며 법률 자문이 아니고 법적 효력을 보장하지 않습니다.** 중요한 결정 전에는 각 약관 원문과 변호사를 확인하세요. 사용 책임은 사용자에게 있습니다.

### 이 키트
- 라이선스: **Apache License, Version 2.0** (전문: [`LICENSE`](./LICENSE), [공식 원문](https://www.apache.org/licenses/LICENSE-2.0))
- 저작권: **Copyright 2026 SoDam AI Studio**
- 상업적 이용 · 수정 · 재배포 가능. 재배포할 때는 `LICENSE` 와 `NOTICE` 를 함께 주고, 고친 파일에는 고쳤다는 표시를 해야 합니다.
- **"있는 그대로(AS IS)"** 제공하며 어떤 보증도 없습니다. 데이터 손실 · 유출 · 요금에 대해 제작자가 책임지지 않습니다.

### 함께 설치되는 MongoDB Atlas CLI
- 저작권: **MongoDB, Inc.** · 라이선스: **Apache License 2.0** ([공식 저장소](https://github.com/mongodb/mongodb-atlas-cli))
- 이 키트는 프로그램을 포함하거나 재배포하지 않고, 사용자 PC가 공식 서버에서 직접 받게 합니다.

### 상표
- **"MongoDB"**, **"MongoDB Atlas"** 등은 MongoDB, Inc.의 상표입니다.
- 이 키트 이름의 상표 표기는 어떤 프로그램을 설치하는 도구인지 알리기 위한 것이며, **MongoDB, Inc.의 승인 · 인증 · 후원 · 제휴를 뜻하지 않습니다.**
- 이 키트를 다시 배포하거나 상업적으로 쓸 때는 [MongoDB 상표 지침](https://www.mongodb.com/legal/trademark-usage-guidelines)을 직접 확인하세요. 지침은 제품 · 서비스 이름에 상표를 넣는 것을 제한합니다.

### Atlas 클라우드 서비스
- 프로그램의 라이선스와 별개로, 서비스 이용에는 MongoDB의 [클라우드 이용약관](https://www.mongodb.com/legal/terms-and-conditions/cloud), [개인정보 처리방침](https://www.mongodb.com/legal/privacy/privacy-policy), [요금제](https://www.mongodb.com/pricing)가 적용됩니다.

자세한 출처와 고지는 [`NOTICE`](./NOTICE) 를 보세요.
