# MongoDB Atlas CLI One-Click Kit (for beginners)

> A kit that installs, runs and removes the MongoDB Atlas CLI on Windows with a **double-click**.
> Written so that people new to computers and commands can follow along. It installs **without administrator rights (no Yes/No popup)**.
>
> ⚠️ This is an **unofficial tool**. It is not made, approved or sponsored by MongoDB, Inc.

- 한국어: [`README.md`](./README.md) · English (this document)
- Step-by-step beginner guide: [`GUIDE.en.md`](./GUIDE.en.md) · 한국어: [`GUIDE.md`](./GUIDE.md)

> **Language note**: the dashboard window is in Korean. This document shows each Korean button label with its meaning. The classic text menu shows Korean and English together.

---

## Contents

1. [What is this?](#1-what-is-this)
2. [Main features](#2-main-features)
3. [What you need](#3-what-you-need)
4. [Download](#4-download)
5. [Quick start](#5-quick-start)
6. [Install](#6-install)
7. [Run and use](#7-run-and-use)
8. [Settings and environment variables](#8-settings-and-environment-variables)
9. [How it works](#9-how-it-works)
10. [Uninstall](#10-uninstall)
11. [Updates and change history](#11-updates-and-change-history)
12. [Command reference](#12-command-reference)
13. [Test, build, release](#13-test-build-release)
14. [Files and folders](#14-files-and-folders)
15. [Security, privacy, operating notes](#15-security-privacy-operating-notes)
16. [Troubleshooting](#16-troubleshooting)
17. [FAQ](#17-faq)
18. [License, copyright, trademarks, commercial use](#18-license-copyright-trademarks-commercial-use)

---

## 1. What is this?

| Name | Plain meaning |
|---|---|
| **MongoDB Atlas** | A database service that keeps your data on the internet (cloud), an "online warehouse" |
| **Atlas CLI** | MongoDB's program that controls that service with typed commands, a "warehouse remote" |
| **This kit** | A helper that installs that program for you and lets you use it with buttons |

---

## 2. Main features

- **Double-click install**: downloads the Atlas CLI from the official server, checks MongoDB's signature, then installs it into your user folder. No administrator rights.
- **Dashboard window**: shows the installed version, login and default project, and tells you which button to press next.
- **See your resources**: projects, clusters and organizations as tables; pick the default project with a button.
- **Safe update**: if the new file does not run, the previous version is put back.
- **Safe removal**: backs up settings to the Desktop and logs out before deleting. It stops if a step fails.
- **Text menu**: on a PC that cannot open the window, the classic numbered menu is used instead.

---

## 3. What you need

| Kind | Item | What happens without it |
|---|---|---|
| **Required** | Windows 10 · 11 64-bit (x86-64) or Windows Server 2016 · 2019 ([official Atlas CLI compatibility list](https://www.mongodb.com/docs/atlas/cli/current/compatibility/)) | The downloaded program does not fit |
| **Required** | Windows PowerShell 5.1 (included in Windows 10 · 11) | Install, removal and the window do not work |
| **Required** | Internet connection | Download, login and lookups fail |
| **Required** | [MongoDB Atlas account](https://www.mongodb.com/cloud/atlas/register) | Install works, but login and lookups do not |
| Optional | Microsoft Edge or Chrome | The text menu opens instead of the window |

- There is nothing else to install.
- Disk space after install is about 60 MB (version 1.60.3). The download is about 20 MB.
- ARM PCs are not on the official compatibility list.

---

## 4. Download

**Way A: ZIP (recommended)**

1. Open the [GitHub repository](https://github.com/sodam-ai/MongoDB-CLI_One-Click_Kit).
2. Press the green **Code** button → **Download ZIP**.
3. Right-click the downloaded ZIP → **Extract All**.
4. Open the extracted folder. ✅ You should see `시작하기.bat` ("Start here").

> ❗ **Do not run files from inside the ZIP.** Extract everything first.

**Way B: Git**

```bash
git clone https://github.com/sodam-ai/MongoDB-CLI_One-Click_Kit.git
```

---

## 5. Quick start

1. Once, create a [MongoDB Atlas account](https://www.mongodb.com/cloud/atlas/register).
2. Double-click **`시작하기.bat`**. The dashboard window opens and, if atlas is missing, **installs right away**.
3. When you see **"설치 완료"** (install finished), press **"처음으로"** (home).
4. Press the **로그인** (log in) button under **"지금 할 일"** (what to do now). A black window and your browser open.
5. After logging in, return to the window, pick the **default project**, then press **클러스터 보기** (view clusters).

If you are unsure, remember just one file: **`시작하기.bat`**.

---

## 6. Install

### Way A: easiest

Double-click `시작하기.bat`. If the PC has no atlas at all, installation starts immediately. Wait until it finishes.

> If atlas installed by another method already exists, the kit does not auto-install and uses that one. The **"키트로 설치"** (install with kit) button installs the kit copy separately.

### Way B: direct

Double-click `INSTALL.bat`. The window opens and installs.

### Black window instead of the dashboard

Add `--classic` after the file name, for example `INSTALL.bat --classic`.

### Check that it worked

The **installed version** (for example `설치 1.60.3`) appears at the top of the dashboard. You can also type `atlas --version` in a new command window.

---

## 7. Run and use

Double-click `시작하기.bat` or `RUN.bat` to open the dashboard. Closing the window ends the program. If you close it during install or removal, the job still runs to the end.

### Dashboard buttons

| Group | Buttons |
|---|---|
| 계정 (Account) | 로그인 ⧉ (log in) · 로그아웃 (log out) · 내 정보 (who am I) · 최초 설정 ⧉ (first-time setup) |
| 내 자원 (Resources) | 프로젝트 (projects) · 클러스터 (clusters) · 조직 (organizations) · 현재 설정 (current settings) · 기본 프로젝트 (default project) |
| 관리 (Manage) | 버전 (version) · 업데이트 확인 (check update) · 업데이트 (update) · 제거 (remove) · 진단 저장 (save diagnostics) |
| 더보기 (More) | 직접 명령 ⧉ (type a command) · 명령 도움말 (command help) · 설명서 (docs) · 키트 폴더 (kit folder) · 설정 폴더 (settings folder) · 닫기 (close) |

- **⧉** marks tasks that need typing, so a new black window opens.
- If **login** asks for a type and this is your first time, press **Enter** while `UserAccount` is selected.
- If you see **"로그인 확인 실패 (응답 없음)"** (login check failed, no response), check your internet and press **"다시 확인"** (check again).
- Lists show up to **500** items at once. If there are more, the screen says so.
- **글자 크게** (bigger text) enlarges the letters.

### Text menu (`RUN.bat --classic`)

Type a number and press **Enter**.

| No. | What it does | Actual command |
|---|---|---|
| 1 | Log in | `atlas auth login` |
| 2 | Log out | `atlas auth logout --force` |
| 3 | Who am I | `atlas auth whoami` |
| 4 | Show version | `atlas --version` |
| 5 | Check for update | reads the latest version number from GitHub |
| 6 | Update to latest | runs the kit installer again |
| 7 | My projects | `atlas projects list --limit 500` |
| 8 | My clusters | `atlas clusters list --limit 500` |
| 9 | Organizations | `atlas organizations list --limit 500` |
| 10 | Current settings | `atlas config describe default` |
| 11 | Set default project | `atlas config set project_id` |
| 12 | First-time setup (old way) | `atlas config init` |
| 13 | Help | `atlas --help` |
| 14 | Online docs | opens the official docs in your browser |
| 15 | Type a command | `atlas <your text>` |
| 16 | Open the kit folder | — |
| 17 | Open the settings folder | — |
| 18 | Save a diagnostics file | creates `atlas-diagnostics.txt` |
| 0 | Quit | — |

> **About number 12**: Atlas CLI 1.60.3 marks `config init` as an old command and asks you to use `atlas auth login`. If you are new, use **number 1**.

---

## 8. Settings and environment variables

**You do not have to set any environment variable to use this kit.** There is no settings file to edit.

| What you want | How |
|---|---|
| Choose the default project | **"기본 프로젝트"** in the window → **"기본으로"** (make default) in the list |
| See current settings | **"현재 설정"** (secrets are shown as `(가림)`, hidden) |
| Turn off Atlas CLI usage reporting | **"직접 명령 ⧉"** → `config set telemetry_enabled false` |

- The Atlas CLI has **usage reporting (telemetry) on by default** ([official description](https://www.mongodb.com/docs/atlas/cli/current/telemetry/)). Use the command above to turn it off.
- If a PC already has login information in `MONGODB_ATLAS_...` environment variables, the Atlas CLI uses those first ([official description](https://www.mongodb.com/docs/atlas/cli/current/atlas-cli-env-variables/)). The kit does not create or change such variables.
- The only system setting the kit changes is adding one entry to **your account's PATH** (the list of folders searched for commands).

---

## 9. How it works

GitHub draws the diagrams below. Programs without diagram support show the code, so each diagram also has a written description.

### 9-1. First-time order

The first time, go from top to bottom.

```mermaid
flowchart TD
  signup["Create Atlas account (web)"] --> start["Double-click 시작하기.bat"]
  start --> install["Install (first time only)"]
  install --> login["Log in"]
  login --> project["Pick default project"]
  project --> clusters["View clusters"]
```

In words: create account → `시작하기.bat` → install → log in → default project → view clusters. After that you only run `시작하기.bat`.

### 9-2. What happens during install

```mermaid
flowchart TD
  net{"Internet available?"}
  net -- "No" --> stop3["Stop (code 3)"]
  net -- "Yes" --> ver["Find latest version (1.56.0 if that fails)"]
  ver --> dl["Download zip from the official server"]
  dl --> check{"Valid zip that contains atlas.exe?"}
  check -- "No, or download failed" --> stop3
  check -- "Yes" --> sig{"Valid MongoDB, Inc. signature?"}
  sig -- "No" --> stop3
  sig -- "Yes" --> put["Copy to your user folder (old file is backed up)"]
  put --> run{"Does atlas --version run?"}
  run -- "No, or copy failed" --> back["Restore the old file (code 4)"]
  run -- "Yes" --> addpath["Add to your PATH"]
  addpath --> done["Install finished"]
```

| Step | What it does | If it fails |
|---|---|---|
| 1 | Checks internet and latest version | If only the version check fails, 1.56.0 is downloaded |
| 2 | Downloads the zip from `fastdl.mongodb.org` | Stops (code 3) |
| 3 | Checks size (1 MB or more), zip format and `atlas.exe` | Stops (code 3) |
| 4 | Checks that `atlas.exe` has a valid digital signature by `MongoDB, Inc.` | Stops without copying or running it (code 3) |
| 5 | Backs up the current file, copies the new one, runs it | Restores the old file (code 4) |
| 6 | Adds the folder to your PATH | — |

`Program Files` (the administrator area) is never touched, so no administrator popup appears.

> 🔒 A file that fails the signature check is **never run**. The checksum (file fingerprint) is not compared separately. To see the signature of the installed file yourself, run this in PowerShell.
>
> ```powershell
> Get-AuthenticodeSignature "$env:LOCALAPPDATA\Programs\MongoDBAtlasCLI\bin\atlas.exe" | Format-List Status, SignerCertificate
> ```

### 9-3. Structure

```mermaid
flowchart LR
  user(["You"]) --> bat["4 bat files"]
  subgraph pc["Your PC"]
    bat --> open["dash_open.ps1"]
    open --> server["dash_server.ps1 (127.0.0.1 only)"]
    window["Edge · Chrome app window (dashboard.html)"] <--> server
    server --> scripts["_install.ps1 · _uninstall.ps1"]
    server --> atlas["atlas.exe"]
    atlas --> store["Settings folder · Windows secure storage"]
  end
  scripts --> web["fastdl.mongodb.org · github.com"]
  server --> web
  atlas --> cloud["MongoDB Atlas service"]
```

| Part | Role |
|---|---|
| bat files | What you double-click. If the window cannot open, they continue in the black window |
| `dash_server.ps1` | A small server that runs only inside this PC and does only listed tasks |
| `dashboard.html` | The screen you see in the window |
| `_install.ps1` · `_uninstall.ps1` | The actual install and removal |
| `atlas.exe` | MongoDB's program, which handles login and lookups |

The text menu (`--classic`) runs `atlas.exe` directly, without the server.

### 9-4. When you press a button (data flow)

The order of events when you press the "클러스터" (clusters) button.

```mermaid
sequenceDiagram
  participant U as You
  participant W as Dashboard window
  participant S as Local server
  participant A as atlas.exe
  participant M as MongoDB Atlas
  U->>W: Press clusters
  W->>S: Query request (with one-time secret)
  S->>S: Check address, secret and allowed list
  S->>A: clusters list --limit 500 -o json
  A->>M: Look up
  M-->>A: Result
  A-->>S: JSON
  S-->>W: Data for the table
  W-->>U: Show as a table
```

In words: window → local server (checks) → `atlas.exe` → Atlas service → back the same way, shown as a table. Nothing passes through a server of the kit's maker.

---

## 10. Uninstall

1. Press **"제거"** (remove) in the dashboard, or double-click **`UNINSTALL.bat`**.
2. Review what will be deleted and press **"제거하기"** (remove now). No typing needed.
3. Untick **"설정 · 로그인도 삭제"** (also delete settings and login) to delete only the program.
   - If atlas installed another way exists, or the state cannot be read, the box starts **unticked**.

```mermaid
flowchart TD
  pick{"Also delete settings and login?"}
  pick -- "Keep" --> remove["Delete program folder"]
  pick -- "Delete" --> backup{"Desktop backup succeeded?"}
  backup -- "No" --> stop10["Delete nothing (code 10)"]
  backup -- "Yes" --> logout{"Logout succeeded?"}
  logout -- "No" --> stop11["Delete nothing (code 11)"]
  logout -- "Yes" --> remove
  remove --> unpath["Remove from PATH"]
  unpath --> clean["Delete settings folders (if chosen)"]
  clean --> done["Removal finished"]
```

In words: (if you choose delete) backup → logout → delete program → clean PATH → delete settings. If backup or logout fails, it stops before deleting anything.

- If logout fails, choose **"다시 시도"** (retry) or **"설정 · 로그인은 남기고 프로그램만 제거"** (keep settings, remove program only).
- If an open atlas window blocks deletion, you are told (code 12). Close it and try again.
- If the atlas program is already gone, logout is skipped and login information may remain in Windows secure storage.
- Atlas installed by other methods is not deleted.
- The black window way (`UNINSTALL.bat --classic`) asks with one **Y / N** key.

---

## 11. Updates and change history

- **Check**: **"업데이트 확인"** in the window (menu `5`)
- **Update**: **"업데이트"** in the window (menu `6`), or run `INSTALL.bat` again
- Close all black windows that use atlas before updating.
- To update **the kit itself**, download the ZIP again or run `git pull`.

<details>
<summary>Kit change history (from Git history)</summary>

**2026-12-25**
- Running a `bat` file now opens a dashboard window. Use `--classic` for the black window.
- If install or update fails, the previous file is restored.
- A downloaded `atlas.exe` without MongoDB's signature is not installed.
- Removed four PDFs with outdated content. Read the `.md` documents.
- Fixed problems with PATH, removal and updating.
- If the login check gets no response, it is reported separately instead of saying "not logged in".
- Lists show up to 500 items and say when there are more.
- Running without extracting the ZIP now shows a message and stops.
- Opening the dashboard no longer lets Edge sign in with the Windows account automatically and sync favorites and more into a temporary folder.

**2026-06-19**
- Switched to a zip install that needs no administrator rights.
- Added Korean/English menu and `시작하기.bat`.
- Organized the Korean and English documents, LICENSE and NOTICE.

**2026-05-31**
- First version.

</details>

---

## 12. Command reference

### Running the kit

| Run | Meaning |
|---|---|
| `시작하기.bat` | Dashboard window |
| `INSTALL.bat` | Open the window and install |
| `RUN.bat` | Dashboard window |
| `UNINSTALL.bat` | Removal screen in the window |
| any of the above + `--classic` | Black window |
| `RUN.bat --menu 8` | Run one menu number only (here: 8) |
| `RUN.bat --diag` | Only create the diagnostics file |

### Direct commands ("직접 명령 ⧉" in the window, or menu `15`)

Type without `atlas`. Press Enter on an empty line to close.

| Type | Meaning |
|---|---|
| `auth login` | Log in |
| `auth whoami` | Check my account |
| `projects list` | List projects |
| `clusters list` | List clusters |
| `clusters describe <name>` | Cluster details |
| `organizations list` | List organizations |
| `config describe default` | Current settings |
| `<command> --help` | Help for that command |

In a normal command window, put `atlas` in front, for example `atlas clusters list`.

---

## 13. Test, build, release

Regular users can skip this section.

### Test

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests\run.ps1
```

- It passes when the last line is `FAIL 0`.
- Run part of it: `... tests\run.ps1 -Filter test_server.ps1`
- The tests use temporary folders, a fake `atlas.exe` and a test registry key. They do not touch your real install or login.

### Build

There is no build step. The files run as they are.

### Release (for the kit maintainer)

1. Run the tests and confirm `FAIL 0`.
2. Commit on a new branch and push.
3. Open a Pull Request, review it, and merge into `main`.
4. Users get the latest files with **Download ZIP** on GitHub.

> Keep `.bat` files in **CP949 + CRLF**. Saving them in a UTF-8 editor breaks the Korean text and can make them run wrongly. `.ps1` files are UTF-8 with BOM.

---

## 14. Files and folders

### Inside the kit

```text
MongoDB-CLI_One-Click_Kit/
├─ 시작하기.bat          Start here
├─ INSTALL.bat           Install
├─ RUN.bat               Use
├─ UNINSTALL.bat         Remove
├─ _dashboard.bat        Opens the window (not run directly)
├─ _install.ps1          Install work
├─ _uninstall.ps1        Removal work
├─ _common.ps1           Shared functions
├─ tools/dashboard/      Window opener, local server, screen
├─ tests/                Checks
├─ docs/superpowers/     Dashboard design and work plan records
├─ README(.en).md        Documentation
├─ GUIDE(.en).md         Beginner guide
└─ LICENSE · NOTICE      License and notices
```

Copying only the `bat` files does not work. Move the **whole folder**.

### Created by install and use

| Location | Content |
|---|---|
| `%LOCALAPPDATA%\Programs\MongoDBAtlasCLI\bin\atlas.exe` | Installed program |
| `%APPDATA%\atlascli` | Atlas CLI settings (the old location `%USERPROFILE%\.config\atlascli` is handled too) |
| Windows secure storage | Login information |
| Desktop `atlascli-backup-date-time` | Settings backup made at removal |
| `atlas-diagnostics.txt` in the kit folder | Result of "진단 저장" (save diagnostics) |
| `%TEMP%\mdbkit-dash-…` | Temporary folder while the window is open (deleted on exit) |

---

## 15. Security, privacy, operating notes

- **Network**: the kit connects to `fastdl.mongodb.org` (download) and `github.com` (latest version number). Login and lookups are done by `atlas.exe` talking to MongoDB directly. Nothing is sent to the kit's maker.
- **Local server**: the dashboard server listens only on `127.0.0.1` (inside this PC) and answers only with a secret created fresh each run. The window can ask only for listed tasks.
- **Password**: you log in on MongoDB's page in your browser. The kit never receives your password.
- **The diagnostics file** contains your login e-mail, PC name, user name and PATH. Do not post it publicly.
- **The backup folder** may contain secrets such as API keys. Do not give it to others; delete it when not needed.
  - If your Desktop is **synced by OneDrive or a similar service, the backup is uploaded to the cloud too.**
  - The backup is made before logout, so it remains even when removal stops because logout failed (code 11). Each retry makes a new one, so check and delete them.
- **On a shared PC**, log out after use.
- **Direct commands** apply to your real account at once. Creating or deleting clusters can cost money or destroy data.

---

## 16. Troubleshooting

| Symptom | What to do |
|---|---|
| Blue "Windows protected your PC" (SmartScreen) window | It checks files downloaded from the internet once. If the source is the GitHub repository above, press **More info → Run anyway** |
| "압축(ZIP) 파일을 먼저 모두 푼 뒤…" (extract the ZIP first) | Extract everything, then run from the extracted folder |
| The black window opens instead of the dashboard | No Edge or Chrome, or a security policy blocked it. The black window works the same |
| "연결이 끊겼습니다" (connection lost) in the window | Close it and double-click the `bat` again |
| "로그인 확인 실패 (응답 없음)" | Check the internet, then press **다시 확인** |
| `atlas` not found after installing | Open a new command window or restart the PC |
| Download failed (code 3) | Check internet and firewall. On company or school networks, try another network |
| "MongoDB 서명을 확인하지 못해…" (could not verify the MongoDB signature, code 3) | Run again a little later. If it keeps happening, run Windows Update and check whether antivirus or company security software changes or blocks the file. The atlas you already had is untouched |
| Install failed (code 4) | Close all atlas windows and run again. Check whether antivirus blocked it |
| Login does not work | Make sure you have an [account](https://www.mongodb.com/cloud/atlas/register). `MONGODB_ATLAS_...` environment variables, if present, are used first |
| Korean text in a `bat` looks broken in Notepad | Close without saving. Double-clicking runs correctly |
| Still stuck | Use **"진단 저장"**, remove personal details from the file, then ask for help |

---

## 17. FAQ

**Does it cost money?**
The kit is free. The Atlas service has a free tier (M0, 512 MB storage) and paid tiers. Prices and terms can change, so check the [official pricing page](https://www.mongodb.com/pricing) (checked 2026-12-25).

**Do I need administrator rights?**
No. Install, update and removal work without them.

**Does it work on Mac or Linux?**
No, Windows only. See the [official install page](https://www.mongodb.com/docs/atlas/cli/current/install-atlas-cli/) for other systems.

**What about a PC that already has atlas?**
The kit uses it as it is, and does not delete it on removal.

**May I move or delete the kit folder?**
Yes. The installed atlas is in another folder and is not affected. Download the kit again when you want to remove it.

---

## 18. License, copyright, trademarks, commercial use

> ⚖️ The following is **general information, not legal advice, and carries no guarantee of legal effect.** Before important decisions, read the original terms and ask a lawyer. You are responsible for your use.

### This kit
- License: **Apache License, Version 2.0** (full text: [`LICENSE`](./LICENSE), [official copy](https://www.apache.org/licenses/LICENSE-2.0))
- Copyright: **Copyright 2026 SoDam AI Studio**
- Commercial use, modification and redistribution are allowed. When redistributing, include `LICENSE` and `NOTICE`, and mark the files you changed.
- Provided **"AS IS"** without any warranty. The maker is not liable for data loss, leaks or charges.

### The MongoDB Atlas CLI installed with it
- Copyright: **MongoDB, Inc.** · License: **Apache License 2.0** ([official repository](https://github.com/mongodb/mongodb-atlas-cli))
- This kit does not contain or redistribute the program. Your PC downloads it directly from the official server.

### Trademarks
- **"MongoDB"**, **"MongoDB Atlas"** and related names are trademarks of MongoDB, Inc.
- The names appear in this kit's title only to say which program it installs. They **do not mean approval, certification, sponsorship or partnership by MongoDB, Inc.**
- If you redistribute or use this kit commercially, check the [MongoDB trademark guidelines](https://www.mongodb.com/legal/trademark-usage-guidelines) yourself. The guidelines restrict using the marks in product or service names.

### Atlas cloud service
- Separately from the program's license, using the service is subject to MongoDB's [cloud terms](https://www.mongodb.com/legal/terms-and-conditions/cloud), [privacy policy](https://www.mongodb.com/legal/privacy/privacy-policy) and [pricing](https://www.mongodb.com/pricing).

See [`NOTICE`](./NOTICE) for sources and notices.
