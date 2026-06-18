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
- **This kit** = a helper that installs that program for you and wraps it in an easy menu.

> Analogy: Atlas is an "online warehouse", Atlas CLI is its "remote control", and this kit is "a box that buys the remote for you and adds instructions."

---

## 2. Quick Start (30 seconds)

1. (Once) Create a free account → https://www.mongodb.com/cloud/atlas/register
2. Double-click **`시작하기.bat`** (Start Here) → when it asks "Install?", press **Y**
3. After install, run `시작하기.bat` again → **1** (Use) → in the menu press **1** (Log in)

That's all. If unsure, just remember **`시작하기.bat`**.

---

## 3. Prerequisites & Required Software

### You need (3 things)
1. A **64-bit Windows** PC (almost all modern PCs).
2. An **internet** connection.
3. A **free MongoDB Atlas account** — login fails without one, so create it first:
   👉 https://www.mongodb.com/cloud/atlas/register

### Required software (nothing extra to install)
- This kit uses only what is **built into Windows**: `PowerShell`, `curl`, `Edge`.
- **No separate program to install.** (No administrator rights needed either.)
- It downloads the **official MongoDB installer (zip)** and extracts it into your user folder.

---

## 4. How to Install

### Option A — Easiest (recommended)
1. Double-click **`시작하기.bat`** (Start Here) in this folder.
2. When it says "Not installed yet. Install now?", press **`Y`** on the keyboard.
3. A black window installs automatically (about 1–2 minutes). **Wait until it finishes.**
4. You're done when you see `INSTALL FINISHED`.

### Option B — Direct
- Double-clicking **`INSTALL.bat`** installs the same way.

> ✅ **No administrator "Yes/No" popup appears**, because atlas is installed into your user folder (see section 6).
> ⚠️ The blue "Windows protected your PC (SmartScreen)" box is different → see [Troubleshooting](#12-troubleshooting).

---

## 5. How to Run & Use

### Run
- **`시작하기.bat`** → `1` (Use), or double-click **`RUN.bat`** directly to open the menu.

### Menu (RUN.bat) — what each number does
The bottom of the menu shows a **"which number to press now"** hint (1 if not logged in, 8 if logged in).

| No. | Name | What it does | Command |
|---|---|---|---|
| 1 | Log In | Sign in via browser | `atlas auth login` |
| 2 | Log Out | Sign out | `atlas auth logout` |
| 3 | Who Am I | Show current account | `atlas auth whoami` |
| 4 | Show Version | Installed version | `atlas --version` |
| 5 | Check For Update | Compare with newest | (GitHub lookup) |
| 6 | Update To Latest | Install newest | (re-run INSTALL) |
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

1. **`시작하기.bat`** → `3` (Uninstall), or double-click **`UNINSTALL.bat`**.
2. To proceed, type **`YES`** in capital letters and Enter. (Anything else cancels safely.)
3. It automatically: ① backs up settings to your **Desktop** → ② removes the program folder → ③ removes it from PATH → ④ cleans up settings.

> Uninstall also needs **no administrator rights.**

---

## 8. Download & Update

- **Download**: the kit downloads the latest version automatically during install (no manual download).
- **Update**: `RUN.bat` → `6` (Update To Latest), or re-run `INSTALL.bat` / `시작하기.bat` to reinstall the newest version.
- **Check latest**: `RUN.bat` → `5`.

---

## 9. Typical Workflow

```
[First time]
  Sign up (web) → 시작하기.bat → install (Y) → RUN.bat → 1 (Log in)

[Everyday]
  시작하기.bat → 1 (Use) → 3 (Who am I) → 8 (Clusters) → 15 (Free command)

[Update]
  RUN.bat → 5 (Check) → 6 (Update)

[Remove]
  UNINSTALL.bat → YES
```

---

## 10. File & Document Locations

### Files in the kit
| File | Role |
|---|---|
| `시작하기.bat` | **Entry point** — detects state, routes to install/use/remove |
| `INSTALL.bat` | Installer launcher → calls `_install.ps1` |
| `RUN.bat` | Usage menu (18 numbers) |
| `UNINSTALL.bat` | Uninstaller launcher → calls `_uninstall.ps1` |
| `_install.ps1` / `_uninstall.ps1` | Actual install/remove work (PowerShell) |
| `README.md` / `README.en.md` | Docs (Korean / English) |
| `GUIDE.md` / `GUIDE.en.md` | Beginner guide (Korean / English) |
| `LICENSE` / `NOTICE` | License · attribution |

### Locations created after install
- **Program**: `%LOCALAPPDATA%\Programs\MongoDBAtlasCLI\bin\atlas.exe`
  (e.g. `C:\Users\<you>\AppData\Local\Programs\MongoDBAtlasCLI\bin`)
- **Settings**: `%USERPROFILE%\.config\atlascli`
- **Backup on uninstall**: `Desktop\atlascli-backup-<timestamp>`

---

## 11. Common Commands

In `RUN.bat` → `15` (Free Command), type these (leave out the word `atlas`).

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
| Installed but `atlas` not found | Windows updates PATH late | **Open a new Command Prompt or restart**, then run `RUN.bat` again |
| Login won't work | No account | First [sign up free](https://www.mongodb.com/cloud/atlas/register) |
| Download failed | Internet / firewall | Check internet and retry. Corporate/school networks may block — try home internet |
| Korean text looks garbled | Editor opened it as UTF-8 | The .bat files target Korean Windows (CP949) — **double-clicking runs them correctly** |
| Need support info | — | `RUN.bat` → `18` (Export Diagnostics), attach the file when asking for help |

---

## 13. Safety & Privacy

- The installer is fetched **only from MongoDB's official server** (`fastdl.mongodb.org`) and verified as genuine.
- This kit does **not modify or redistribute** MongoDB binaries (it only automates download & install).
- Your login/API key is stored by atlas in **your PC's config folder** (`~/.config/atlascli`).
- On uninstall, settings are **backed up to your Desktop** — that backup may contain credentials, so handle it carefully.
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
