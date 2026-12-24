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

1. If you downloaded a ZIP, **extract all of it first** (do not run files from inside the ZIP). In the extracted folder, find **`시작하기.bat`** (Start Here).
2. **Double-click** it with your mouse.
3. If a blue **"Windows protected your PC"** box appears:
   - Click **[More info]** → then click the **[Run anyway]** button.
   - (It's just a one-time check for internet files — a **safe, normal step**.)
4. A **dashboard window** opens and **installation starts right away** (about 1–2 minutes). **Wait until it finishes.**
5. You succeeded when you see **"설치 완료"** (Installed). Press **"처음으로"** (Home).

> ✅ The **"Yes / No" administrator popup does NOT appear** (this kit installs without admin rights).
> ⚠️ If a black window opens instead of the dashboard, that is fine; installation continues there.

---

## 2. Use

1. Double-click **`시작하기.bat`**. → The dashboard window opens.
2. Just press the **"지금 할 일"** (What to do now) button on the dark band, in order.
3. **If it's your first time:**
   - **"로그인"** (Log in) → a black window opens → if it asks for a login type, press **Enter** on `UserAccount` → your browser opens → log in with your Atlas account
   - If you see **"로그인 확인 실패 (응답 없음)"** (login check failed), check your internet and press **"다시 확인"** (check again)
   - Return to the dashboard → **"고르기"** (Choose) → press **"기본으로"** on a project
   - **"보기"** (View) → your data clusters
4. When done, close the window. (The program ends too.)

> Small text? Press **"글자 크게"** at the top right. Lost? Press **"사용 방법"** (How to use).
> To type a command yourself, use **"직접 명령 ⧉"**, e.g. `clusters list` (leave out `atlas`).

---

## 3. Uninstall (only if you want to remove it)

1. Press **"제거"** in the dashboard, or double-click **`UNINSTALL.bat`**.
2. Check what will be removed and press **"제거하기"**. Nothing needs to be typed.
3. Your settings are auto-backed up to the **Desktop** before deletion. (Untick the box to keep them.)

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

If still stuck, press **"진단 저장"** (Diagnostics) in the window and share the file when asking for help. (It contains your login e-mail, PC name, user name and PATH, so do not post it publicly.)

---

## 5. The flow at a glance

```
Sign up (web)  →  시작하기.bat  →  auto install  →  log in  →  default project  →  view clusters
```

For more detail (commands, file locations, license), see [`README.en.md`](./README.en.md).
