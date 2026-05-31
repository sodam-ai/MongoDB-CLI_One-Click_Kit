# MongoDB Atlas CLI - 원클릭 키트

> MongoDB Atlas CLI를 Windows에서 더블클릭 한 번으로 설치·관리·제거하는 배치 스크립트 키트입니다.

**[English README →](./README_EN.md)**

---

## 이게 뭔가요?

MongoDB Atlas CLI는 MongoDB의 클라우드 데이터베이스(Atlas)를 터미널에서 다루는 공식 도구입니다.  
이 키트는 그 설치와 관리를 **클릭 한 번**으로 끝낼 수 있게 해주는 Windows 배치 스크립트 모음입니다.  
코딩 지식 없이도 사용할 수 있습니다.

---

## 포함 파일

| 파일 | 역할 |
|------|------|
| `INSTALL.bat` | MongoDB Atlas CLI 자동 설치 (winget 또는 MSI 자동 선택) |
| `RUN.bat` | 18가지 기능 메뉴판 (로그인·클러스터 조회·업데이트 등) |
| `UNINSTALL.bat` | 설정 백업 후 안전하게 완전 제거 |

---

## 시스템 요구사항

- Windows 10 또는 Windows 11 (64비트)
- 인터넷 연결
- 관리자 권한 (INSTALL.bat, UNINSTALL.bat 실행 시 자동 요청)

---

## 왕초보 사용 가이드

### 1단계 — 설치하기

1. `INSTALL.bat` 파일을 **우클릭 → 관리자 권한으로 실행** 또는 그냥 **더블클릭**합니다.
   - 관리자 권한 팝업이 뜨면 **[예]** 를 클릭하세요.
2. 화면에 설치 진행 상태가 표시됩니다. 1~3분 기다립니다.
3. "INSTALL FINISHED" 메시지가 나오면 완료입니다.

> **설치 흐름 (자동 처리됩니다)**
> 1. 64비트 Windows 확인
> 2. 디스크 여유 공간 확인 (100MB 이상 필요)
> 3. 인터넷 연결 확인
> 4. Atlas CLI 이미 설치 여부 확인 → 없으면 설치 진행
> 5. winget(Windows 패키지 관리자) 시도 → 없으면 MSI 직접 다운로드
> 6. 설치 완료 후 버전 확인

---

### 2단계 — 사용하기 (RUN.bat)

1. `RUN.bat`을 더블클릭합니다.
2. 메뉴에서 번호를 입력하고 **Enter**를 누릅니다.

```
============================================================
        MongoDB Atlas CLI - Control Panel
============================================================
  Installed version : atlascli/v1.55.0
  Logged in as      : (not logged in)
------------------------------------------------------------
  ACCOUNT
    1) Log In
    2) Log Out
    3) Who Am I

  VERSION
    4) Show Version
    5) Check For Update
    6) Update To Latest Version

  RESOURCES
    7) List My Projects
    8) List My Clusters
    9) List Organizations
   10) Show Current Config
   11) Set Default Project
   12) First-Time Configure

  HELP and TOOLS
   13) Show Built-in Help
   14) Open Online Documentation
   15) Free Atlas Command (직접 명령 입력)
   16) Open Project Folder in Explorer
   17) Open Atlas Config Folder in Explorer
   18) Export Diagnostics To a File

     0) Quit
------------------------------------------------------------
```

**처음 사용 시 권장 순서:**
1. **1번 (Log In)** → 브라우저가 열리면 MongoDB Atlas 계정으로 로그인
2. **12번 (First-Time Configure)** → API 키와 기본 프로젝트 설정
3. **7번 (List My Projects)** → 내 프로젝트 목록 확인

---

### 3단계 — 제거하기 (UNINSTALL.bat)

1. `UNINSTALL.bat`을 더블클릭합니다.
2. 안내 메시지를 읽고 **YES** (대문자)를 입력하고 Enter를 누릅니다.
3. 설정 파일 백업 → 로그아웃 → 프로그램 제거 → 잔여 파일 정리 순으로 진행됩니다.
4. 완료 후 백업 폴더가 자동으로 열립니다.

> 백업 위치: `%TEMP%\atlas-config-backup-XXXX` (임시 폴더 안)  
> 제거 후에도 이 백업 폴더에서 설정을 복구할 수 있습니다.

---

## 폴더 구조

```
MongoDB-CLI_One-Click_Kit/
├── INSTALL.bat        # 설치 스크립트
├── RUN.bat            # 관리 메뉴 스크립트
├── UNINSTALL.bat      # 제거 스크립트
├── README.md          # 한국어 문서 (이 파일)
├── README_EN.md       # 영어 문서
├── LICENSE            # Apache License 2.0
└── .gitignore
```

> `last-run.log` — 실행 시 자동 생성되는 로그 파일 (git 추적 제외)  
> `atlas-diagnostics.txt` — 진단 내보내기 시 생성 (git 추적 제외)

---

## 자주 묻는 질문

**Q. "Atlas CLI is not installed yet" 메시지가 뜹니다.**  
→ INSTALL.bat을 먼저 실행하세요.

**Q. 설치 후 새 창에서 `atlas --version`이 안 됩니다.**  
→ 명령 프롬프트 창을 닫고 새로 열거나 PC를 재시작하세요. PATH 반영에 새 창이 필요합니다.

**Q. winget이 없다고 합니다.**  
→ 자동으로 MSI 파일을 다운로드해 설치합니다. 따로 할 일이 없습니다.

**Q. 인터넷이 있는데 다운로드가 실패합니다.**  
→ 회사 방화벽이 `fastdl.mongodb.org` 또는 `github.com`을 차단할 수 있습니다. 네트워크 관리자에게 문의하세요.

**Q. 제거 후 설정을 복구하고 싶습니다.**  
→ UNINSTALL.bat 실행 시 자동 생성되는 백업 폴더(`%TEMP%\atlas-config-backup-XXXX`)에서 파일을 복사하세요.

---

## 오류 대처

| 증상 | 원인 | 해결 |
|------|------|------|
| 설치 창이 바로 닫힘 | 관리자 권한 미요청 | 우클릭 → 관리자 권한으로 실행 |
| 디스크 공간 오류 | C: 드라이브 여유 100MB 미만 | 임시 파일 정리 후 재시도 |
| MSI 설치 실패 | 보안 소프트웨어 차단 | 보안 프로그램 일시 중지 후 재시도 |
| 버전 확인 실패 | 인터넷 연결 없음 | 연결 확인 후 재시도 |

오류 로그 위치: `last-run.log` (같은 폴더), `%TEMP%\atlas-installer.log`

---

## 보안 주의사항

- API 키, 비밀번호, 토큰 등 민감 정보는 이 스크립트에 저장되지 않습니다.
- 다운로드 URL은 MongoDB 공식 서버(`fastdl.mongodb.org`)와 GitHub만 사용합니다.
- Atlas 로그인 정보는 MongoDB Atlas CLI가 사용자 프로필 폴더(`%USERPROFILE%\.config\atlascli`)에 저장합니다. 이 폴더는 git에 포함되지 않습니다.
- 스크립트 내 Base64 인코딩 구간은 PowerShell 다운로드 스크립트를 bat 파일 안에 내장하기 위한 방식으로, 악성 코드가 아닙니다.

---

## 라이선스

Apache License 2.0 — Copyright 2026 SoDam AI Studio  
자세한 내용은 [LICENSE](./LICENSE) 파일을 참조하세요.
