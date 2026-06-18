# Beginner Guide — Just Follow Along

It's okay if computers and commands are new to you. **Just click in order.**
Korean version: [`GUIDE.md`](./GUIDE.md) · Full docs: [`README.en.md`](./README.en.md)

> ⭐ **Easiest path**: just double-click **`시작하기.bat`** (Start Here). The screen guides you for the rest.
> (The steps below are for when you want to do each part yourself.)

---

## 0. Before you start — one-time prep

1. Make sure you have an **internet** connection.
2. Create a **free MongoDB account** (you only need an email):
   - In your browser, go to → `https://www.mongodb.com/cloud/atlas/register`
   - Follow the sign-up steps. Done.
   - ❗ You **need an account** to log in later. Do this first.

---

## 1. Install

1. Find **`시작하기.bat`** (Start Here) in this folder.
2. **Double-click** it with your mouse.
3. If a blue **"Windows protected your PC"** box appears:
   - Click **[More info]** → then click the **[Run anyway]** button.
   - (It's just a one-time check for internet files — a **safe, normal step**.)
4. When the black window asks **"Install now?"**, press **`Y`** on the keyboard.
5. It installs automatically (about 1–2 minutes). **Wait until it finishes.**
6. You succeeded when you see **`INSTALL FINISHED`**. Press any key to close.

> ✅ The **"Yes / No" administrator popup does NOT appear** (this kit installs without admin rights).
> ⚠️ If it says "check atlas in a new window", restart your PC once and go to step 2. That's normal.

---

## 2. Use

1. Double-click **`시작하기.bat`**. (It's installed now, so a menu appears.)
2. Press **`1`** (Use). → The number menu opens.
3. Look at the **bottom** of the menu — it tells you **"which number to press now"**.
4. **If it's your first time, in this order:**
   - Type **`1`** → Enter → a browser opens → **log in** with your Atlas account
   - Back in the black window, type **`3`** → Enter → your account shows = success
   - Type **`8`** → Enter → see your data clusters
5. When done, type **`0`** → Enter to close.

> If unsure, try **`13`** (Help) or **`14`** (open official docs in the browser).
> To type a command yourself, use **`15`** (Free Command), e.g. `clusters list` (leave out `atlas`).

---

## 3. Uninstall (only if you want to remove it)

1. **`시작하기.bat`** → **`3`** (Uninstall), or double-click **`UNINSTALL.bat`**.
2. To really remove it, type **`YES`** in capital letters and Enter.
   - Anything else cancels and removes nothing (safe).
3. Your settings are auto-backed up to the **Desktop** before deletion.

> Uninstall also needs **no administrator rights.**

---

## 4. When stuck (the 5 most common)

| Situation | What to do |
|---|---|
| A blue protection box blocks it | **More info → Run anyway**. Or right-click file → Properties → check **Unblock** |
| "atlas not found" | **Restart** the PC, then run `RUN.bat` again |
| Login won't work | First check you did the **free sign-up** (step 0) |
| Download failed | Check internet and retry. On corporate/school networks, try home internet |
| Korean text looks garbled | That's from opening it in Notepad — **running it (double-click) works fine** |

If still stuck, run `RUN.bat` → **`18`** (Export Diagnostics) and share the file when asking for help.

---

## 5. The flow at a glance

```
Sign up (web)  →  시작하기.bat  →  install (Y)  →  시작하기.bat  →  1 (Use)  →  1 (Log in)
                                                                              ↓
                                                       8 (see clusters) · 15 (free command)
```

For more detail (commands, file locations, license), see [`README.en.md`](./README.en.md).
