# MongoDB Atlas CLI – One-Click Kit (Beginner Friendly)

> Install, use, and remove the **MongoDB Atlas CLI** on Windows with a few clicks.
> Designed so that even first-time computer users can follow along.
> Installs **without administrator rights (no Yes/No popup).**

- English README (this file) · Korean: [`README.md`](./README.md)
- Step-by-step beginner guide: [`GUIDE.en.md`](./GUIDE.en.md) · Korean: [`GUIDE.md`](./GUIDE.md)

---

## Table of Contents

1. [What is this?](#1-what-is-this)
2. [Quick Start (30 seconds)](#2-quick-start-30-seconds)
3. [Prerequisites & Required Software](#3-prerequisites--required-software)
4. [How to Install](#4-how-to-install)
5. [How to Run & Use](#5-how-to-run--use)
6. [How It Works (the install)](#6-how-it-works-the-install)
7. [How to Uninstall](#7-how-to-uninstall)
8. [Download & Update](#8-download--update)
9. [Typical Workflow](#9-typical-workflow)
10. [File & Document Locations](#10-file--document-locations)
11. [Common Commands](#11-common-commands)
12. [Troubleshooting](#12-troubleshooting)
13. [Safety & Privacy](#13-safety--privacy)
14. [License · Copyright · Commercial Use](#14-license--copyright--commercial-use)

---

## 1. What is this?

- **MongoDB Atlas** = a cloud service that stores your database on the internet.
- **Atlas CLI** = a small program to control that service with keyboard commands instead of mouse clicks.
- **This kit** = a helper that installs that program for you and wraps it in an easy window.

> Analogy: Atlas is an "online warehouse", Atlas CLI is its "remote control", and this kit is "a box that buys the remote for you and adds instructions."

---

## 2. Quick Start (30 seconds)

1. (Once) Create a free account → https://www.mongodb.com/cloud/atlas/register
2. Double-click **`시작하기.bat`** (Start Here) → a **dashboard window** opens. If nothing is installed, it **installs right away without asking**.
3. When it finishes, press **"처음으로"** (Home) → press the **로그인** (Log in) button under **"지금 할 일"** (What to do now).

That's all. If unsure, just remember **`시작하기.bat`**. The window text is in Korean.

---

## 3. Prerequisites & Required Software

### You need (3 things)
1. A **64-bit Windows** PC (almost all modern PCs).
2. An **internet** connection.
3. A **free MongoDB Atlas account** — login fails without one, so create it first:
   👉 https://www.mongodb.com/cloud/atlas/register

### Required software (nothing extra to install)
- This kit uses only what is **built into Windows**: `PowerShell`, `curl`, `Edge` (the window uses Chrome if Edge is missing).
- **No separate program to install.** (No administrator rights needed either.)
- It downloads the **official MongoDB installer (zip)** and extracts it into your user folder.

---

## 4. How to Install

### Option A — Easiest (recommended)
1. Double-click **`시작하기.bat`** (Start Here) in this folder.
2. The dashboard window opens. If the PC has no atlas at all, **installation starts immediately** (about 1–2 minutes). **Wait until it finishes.**
3. You're done when you see **"설치 완료"** (Installed).

> If an atlas installed some other way already exists, nothing is installed automatically. That atlas is used, and the **"키트로 설치"** (Install the kit copy) button installs this kit's copy separately.

### Option B — Direct
- Double-clicking **`INSTALL.bat`** opens the window and installs right away.

### Using the black window instead
- Add `--classic` after the file name, e.g. `INSTALL.bat --classic`.
- On a PC where the window cannot open (no Edge and no Chrome, for example), it **automatically** continues in the black window.

> ✅ **No administrator "Yes/No" popup appears**, because atlas is installed into your user folder (see section 6).
> ⚠️ The blue "Windows protected your PC (SmartScreen)" box is different → see [Troubleshooting](#12-troubleshooting).

---

## 5. How to Run & Use

### Run
- Double-click **`시작하기.bat`** or **`RUN.bat`** to open the **dashboard window**.
- Closing the window ends the program. If you close it during install/uninstall, the job still runs to the end.

### Dashboard window
The top shows **installed version · login · default project**, and the **"지금 할 일"** button walks you through the order
(install → log in → pick a default project → view clusters).

| Group | Buttons |
|---|---|
| 계정 (Account) | 로그인 Log in ⧉ · 로그아웃 Log out · 내 정보 Who am I · 최초 설정 First-time setup ⧉ |
| 내 자원 (Resources) | 프로젝트 Projects · 클러스터 Clusters · 조직 Organizations · 현재 설정 Config · 기본 프로젝트 Default project |
| 관리 (Manage) | 버전 Version · 업데이트 확인 Check update · 업데이트 Update · 제거 Uninstall · 진단 저장 Diagnostics |
| 더보기 (More) | 직접 명령 Free command ⧉ · 명령 도움말 CLI help · 설명서 Docs · 키트 폴더 Kit folder · 설정 폴더 Config folder · 닫기 Close |

- **⧉** means you have to type something, so a new **black window** opens. It closes by itself on success, and the dashboard re-reads the state when you return.
- For the **default project**, just press **"기본으로"** in the list instead of pasting an ID.
- **글자 크게** makes the text larger.

### Black-window menu (`RUN.bat --classic`) — what each number does
The bottom of the menu shows a **"which number to press now"** hint (1 if not logged in, 8 if logged in).

| No. | Name | What it does | Command |
|---|---|---|---|
| 1 | Log In | Sign in via browser | `atlas auth login` |
| 2 | Log Out | Sign out | `atlas auth logout` |
| 3 | Who Am I | Show current account | `atlas auth whoami` |
| 4 | Show Version | Installed version | `atlas --version` |
| 5 | Check For Update | Compare with newest | (GitHub lookup) |
| 6 | Update To Latest | Install newest | (kit install script) |
| 7 | My Projects | List projects | `atlas projects list` |
| 8 | My Clusters | List data clusters | `atlas clusters list` |
| 9 | Organizations | List organizations | `atlas organizations list` |
| 10 | Current Config | Show default config | `atlas config describe default` |
| 11 | Set Default Project | Set project ID | `atlas config set project_id` |
| 12 | First-Time Configure | Set API key / defaults | `atlas config init` |
| 13 | Built-in Help | Full help | `atlas --help` |
| 14 | Online Docs | Open official docs | (browser) |
| 15 | Free Command | Run any command | `atlas <your input>` |
| 16 | Open Kit Folder | Open this folder | — |
| 17 | Open Config Folder | atlas settings folder | — |
| 18 | Export Diagnostics | Save info for support | — |
| 0 | Quit | Close the window | — |

> 💡 Type a number and press **Enter**.

---

## 6. How It Works (the install)

Why this kit can install **without administrator rights**:

1. It downloads the Atlas CLI **zip** (~16 MB) from MongoDB's **official server** (`fastdl.mongodb.org`).
2. It verifies the file is genuine (checks the `PK` zip signature).
3. It extracts `atlas.exe` (a single executable) into your **user folder**.
4. It adds that folder to **your PATH** (command search path).

→ It never touches `Program Files` (the admin area), so **no UAC Yes/No popup appears.**

---

## 7. How to Uninstall

1. Press **"제거"** (Uninstall) in the dashboard, or double-click **`UNINSTALL.bat`**.
2. Check what will be removed and press **"제거하기"** once. Nothing needs to be typed.
   - Untick **"설정 · 로그인도 삭제"** to remove only the program and keep settings and login.
   - If an atlas installed another way exists, this box starts **unticked** (that atlas uses the same settings).
3. Order when settings are removed: ① back up settings to the **Desktop** → ② log out → ③ delete the program folder → ④ remove from PATH → ⑤ delete settings.
   - If the backup fails, **nothing is deleted.**
   - If logout fails, it stops and lets you choose **"다시 시도"** (try again) or **"설정 · 로그인은 남기고 프로그램만 제거"** (remove the program only).

> The black-window version (`UNINSTALL.bat --classic`) asks with a single **Y / N** key.
> Uninstall needs **no administrator rights.** An atlas installed another way is not removed.

---

## 8. Download & Update

- **Download**: the kit downloads the latest version automatically during install (no manual download).
- **Check latest**: **"업데이트 확인"** in the window (`5` in the black window).
- **Update**: **"업데이트"** in the window (`6` in the black window), or run `INSTALL.bat` again. Close any black window that is using atlas first, or the file cannot be replaced.

---

## 9. Typical Workflow

```
[First time]
  Sign up (web) → 시작하기.bat (auto install) → 로그인 → pick default project

[Everyday]
  시작하기.bat → 클러스터 · 내 정보 · 직접 명령 ⧉

[Update]
  업데이트 확인 → 업데이트

[Remove]
  제거 → 제거하기
```

---

## 10. File & Document Locations

### Files in the kit
| File | Role |
|---|---|
| `시작하기.bat` | **Entry point** — opens the dashboard window |
| `INSTALL.bat` | Install (opens the window and installs) |
| `RUN.bat` | Use (dashboard window / `--classic` number menu) |
| `UNINSTALL.bat` | Uninstall (confirmation screen in the window) |
| `_dashboard.bat` | Shared window launcher (not run directly) |
| `tools/dashboard/` | Dashboard window (page plus a small server that runs only on this PC) |
| `_common.ps1` | Functions shared by install, uninstall and the window |
| `_install.ps1` / `_uninstall.ps1` | Actual install/remove work (PowerShell) |
| `tests/` | Kit self-tests (users do not need to run them) |
| `README.md` / `README.en.md` | Docs (Korean / English) |
| `GUIDE.md` / `GUIDE.en.md` | Beginner guide (Korean / English) |
| `LICENSE` / `NOTICE` | License · attribution |

> Copying only a `.bat` file does not work. Move the **whole folder**.

### Locations created after install
- **Program**: `%LOCALAPPDATA%\Programs\MongoDBAtlasCLI\bin\atlas.exe`
  (e.g. `C:\Users\<you>\AppData\Local\Programs\MongoDBAtlasCLI\bin`)
- **Settings**: `%APPDATA%\atlascli` (the old location `%USERPROFILE%\.config\atlascli` is also backed up and cleaned if present)
- **Backup on uninstall**: `Desktop\atlascli-backup-<timestamp>`

---

## 11. Common Commands

Type these in **"직접 명령 ⧉"** (Free command) in the window, or `15` in the black-window menu. Leave out the word `atlas`; press Enter on an empty line to close.

| Input | Meaning |
|---|---|
| `auth login` | Log in |
| `auth whoami` | Show account |
| `projects list` | List projects |
| `clusters list` | List clusters (data warehouses) |
| `clusters describe <name>` | Details of one cluster |
| `organizations list` | List organizations |
| `config describe default` | Current config |
| `--help` | Help |
| `<command> --help` | Help for that command |

> In a normal Command Prompt, prefix with `atlas`, e.g. `atlas clusters list`.

---

## 12. Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Blue "Windows protected your PC / SmartScreen" box | One-time check for internet files | **More info → Run anyway**. Or right-click file → Properties → **Unblock** → OK, then run again |
| A black window opens instead of the dashboard | No Edge or Chrome, or a company policy blocks it | Keep using the black window; it has the same features |
| The window says the connection was lost | The program ended (sleep mode etc.) | Close the window and double-click the `.bat` again |
| Installed but `atlas` not found | Windows updates PATH late | **Open a new Command Prompt or restart**, then run `RUN.bat` again |
| Login won't work | No account | First [sign up free](https://www.mongodb.com/cloud/atlas/register) |
| Download failed | Internet / firewall | Check internet and retry. Corporate/school networks may block — try home internet |
| Korean text looks garbled | Editor opened it as UTF-8 | The .bat files target Korean Windows (CP949) — **double-clicking runs them correctly** |
| Need support info | — | **"진단 저장"** in the window, attach the file when asking for help (it contains your login email, PC name and PATH) |

---

## 13. Safety & Privacy

- The installer is fetched **only from MongoDB's official server** (`fastdl.mongodb.org`) and verified as genuine.
- This kit does **not modify or redistribute** MongoDB binaries (it only automates download & install).
- The dashboard window is served **only inside this PC (127.0.0.1)** and answers only with a secret that is new on every launch. It cannot be reached from outside, and it can only do a fixed list of actions.
- atlas keeps settings in **`%APPDATA%\atlascli`** and login data in the **Windows secure store**.
- On uninstall, settings are **backed up to your Desktop** — that backup may contain secrets such as API keys, so handle it carefully.
- Never expose API keys on screen, in documents, or in logs.

---

## 14. License · Copyright · Commercial Use

> ⚖️ The following is general information, not legal advice. Review the original terms before commercial use.

### This kit
- License: **Apache License 2.0** (full text in [`LICENSE`](./LICENSE))
- Copyright: **Copyright 2026 SoDam AI Studio**
- Commercial use: **Allowed** (Apache-2.0). When redistributing, you must include `LICENSE` and `NOTICE`.

### Bundled MongoDB Atlas CLI
- Author/Copyright: **MongoDB, Inc.**
- License: **Apache License 2.0** (verified)
- This kit does not bundle the binary; it **downloads it from official servers** (not redistribution).

### Trademarks (important)
- **"MongoDB", "MongoDB Atlas"** are **trademarks** of MongoDB, Inc.
- This kit is an **unofficial, community tool** — it is **NOT an official MongoDB, Inc. product and is NOT endorsed by or affiliated with** MongoDB, Inc.
- Do not use the marks in a way that implies official status or endorsement.

### Before commercial use, be sure to check
1. **Atlas service terms**: the Atlas CLI (the program) is Apache-2.0, but **using the MongoDB Atlas cloud service itself** is governed by MongoDB's **cloud terms of service and pricing** (separate). Running data commercially may incur paid plans/terms.
2. **No warranty**: this kit and the Atlas CLI are provided "AS IS" with no warranty. **You are responsible for your use.**
3. **Data responsibility**: the kit author is not liable for data loss, exposure, or lost passwords.

See [`NOTICE`](./NOTICE) for full attribution, trademark, and disclaimer details.
