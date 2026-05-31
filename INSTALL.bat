@echo off
chcp 65001 >nul
setlocal EnableExtensions EnableDelayedExpansion
title MongoDB Atlas CLI - One Click Installer

net session >nul 2>&1
if not %ERRORLEVEL%==0 goto :ASK_ADMIN
goto :IS_ADMIN

:ASK_ADMIN
echo Asking for administrator permission...
echo (A Windows pop-up will appear. Please click Yes.)
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
exit /b 0

:IS_ADMIN
set "SCRIPT_DIR=%~dp0"
set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"
cd /d "%SCRIPT_DIR%"
set "ATLAS_LOG=%TEMP%\atlas-installer.log"
set "LAST_LOG=%SCRIPT_DIR%\last-run.log"
if exist "%ATLAS_LOG%" del /f /q "%ATLAS_LOG%" >nul 2>&1
echo [INSTALL] starting at %DATE% %TIME% > "%LAST_LOG%"

if exist "%TEMP%\mongodb-atlas-cli-setup.msi" del /f /q "%TEMP%\mongodb-atlas-cli-setup.msi" >nul 2>&1
if exist "%TEMP%\atlas-tag.b64" del /f /q "%TEMP%\atlas-tag.b64" >nul 2>&1
if exist "%TEMP%\atlas-tag.ps1" del /f /q "%TEMP%\atlas-tag.ps1" >nul 2>&1
if exist "%TEMP%\atlas-dl.b64" del /f /q "%TEMP%\atlas-dl.b64" >nul 2>&1
if exist "%TEMP%\atlas-dl.ps1" del /f /q "%TEMP%\atlas-dl.ps1" >nul 2>&1
if exist "%TEMP%\atlas-latest-tag.txt" del /f /q "%TEMP%\atlas-latest-tag.txt" >nul 2>&1
if exist "%TEMP%\atlas-freemb.txt" del /f /q "%TEMP%\atlas-freemb.txt" >nul 2>&1
echo [INSTALL] stale temp files cleaned >> "%LAST_LOG%"

cls
echo ============================================================
echo            MongoDB Atlas CLI - One Click Installer
echo ============================================================
echo  This will install MongoDB Atlas CLI on your computer.
echo  It can take 1 to 3 minutes. Please wait.
echo  Folder    : %SCRIPT_DIR%
echo  Log file  : %ATLAS_LOG%
echo  OS Arch   : %PROCESSOR_ARCHITECTURE%
echo  User      : %USERNAME%
for /f "tokens=2 delims=[]" %%v in ('ver') do set "WIN_VER=%%v"
echo  Windows   : !WIN_VER!
echo ------------------------------------------------------------

if /i not "%PROCESSOR_ARCHITECTURE%"=="AMD64" goto :ARCH_BAD
goto :ARCH_OK

:ARCH_BAD
echo [X] Your computer is not 64-bit Windows.
echo     MongoDB Atlas CLI only supports 64-bit Windows.
pause
exit /b 2

:ARCH_OK
echo [Pre-flight 1 of 2] Checking disk space...
for %%D in ("%TEMP%") do set "TEMP_DRIVE_LETTER=%%~dD"
set "FREE_MB="
set "FREE_MB_OUT=%TEMP%\atlas-freemb.txt"
if exist "%FREE_MB_OUT%" del /f /q "%FREE_MB_OUT%" >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { $d = [System.IO.DriveInfo]::new($env:TEMP); [int]($d.AvailableFreeSpace / 1MB) } catch { 0 }" > "%FREE_MB_OUT%" 2>nul
if not exist "%FREE_MB_OUT%" goto :DISK_UNKNOWN
set /p FREE_MB=<"%FREE_MB_OUT%"
del /f /q "%FREE_MB_OUT%" >nul 2>&1
if not defined FREE_MB goto :DISK_UNKNOWN
set "FREE_MB=!FREE_MB: =!"
if "!FREE_MB!"=="" goto :DISK_UNKNOWN
if "!FREE_MB!"=="0" goto :DISK_UNKNOWN
echo   - Free on !TEMP_DRIVE_LETTER! : !FREE_MB! MB
if !FREE_MB! LSS 100 goto :LOW_DISK
goto :DISK_OK

:DISK_UNKNOWN
echo   - Could not measure free disk space. Continuing anyway.
goto :DISK_OK

:LOW_DISK
echo [X] Not enough free disk space. Need at least 100 MB on !TEMP_DRIVE_LETTER!.
pause
exit /b 2

:DISK_OK
echo [Pre-flight 2 of 2] Checking internet connection...
ping -n 1 -w 3000 fastdl.mongodb.org >nul 2>&1
if %ERRORLEVEL%==0 goto :NET_OK
ping -n 1 -w 3000 github.com >nul 2>&1
if %ERRORLEVEL%==0 goto :NET_OK
ping -n 1 -w 3000 1.1.1.1 >nul 2>&1
if %ERRORLEVEL%==0 goto :NET_OK_LIMITED
echo   - Could not ping any host. Maybe ICMP is blocked by a firewall.
echo   - Will try the download anyway in Step 3.
goto :NET_OK_LIMITED

:NET_OK_LIMITED
echo   - Internet check skipped (firewall may block ping). Continuing.
goto :NET_DONE
:NET_OK
echo   - Internet looks good.
goto :NET_DONE
:NET_DONE

echo [Step 1 of 6] Looking for Atlas CLI on this PC...
where atlas >nul 2>&1
if %ERRORLEVEL%==0 goto :ALREADY_INSTALLED
echo   - Not found. Let us install it now.
set "BEFORE_VER=(not installed)"
goto :STEP_2

:ALREADY_INSTALLED
for /f "tokens=*" %%v in ('atlas --version 2^>nul') do set "ATLAS_VER_LINE=%%v"
set "BEFORE_VER=!ATLAS_VER_LINE!"
echo   - Already installed: !ATLAS_VER_LINE!
echo   - Skipping install. Will still refresh PATH and verify.
goto :REFRESH_PATH

:STEP_2
echo [Step 2 of 6] Looking for winget (Windows Package Manager)...
where winget >nul 2>&1
if not %ERRORLEVEL%==0 goto :WINGET_MISSING
echo   - winget is on this PC. Trying winget install first.
goto :TRY_WINGET

:WINGET_MISSING
echo   - winget is NOT on this PC. We will use the MSI installer.
goto :STEP_3

:TRY_WINGET
winget install --id MongoDB.MongoDBAtlasCLI --silent --accept-source-agreements --accept-package-agreements --disable-interactivity
set "WG_RC=!ERRORLEVEL!"
echo   - winget exit code: !WG_RC!
if !WG_RC! NEQ 0 goto :STEP_3
goto :REFRESH_PATH

:STEP_3
echo [Step 3 of 6] Downloading the installer from MongoDB...
set "ATLAS_MSI_OUT=%TEMP%\mongodb-atlas-cli-setup.msi"
if exist "%ATLAS_MSI_OUT%" del /f /q "%ATLAS_MSI_OUT%" >nul 2>&1
set "ATLAS_TAG_OUT=%TEMP%\atlas-latest-tag.txt"
if exist "%ATLAS_TAG_OUT%" del /f /q "%ATLAS_TAG_OUT%" >nul 2>&1
echo   - Looking up the newest version...
where curl >nul 2>&1
if %ERRORLEVEL%==0 goto :TAG_VIA_CURL
goto :TAG_VIA_PS

:TAG_VIA_CURL
for /f "tokens=2 delims= " %%a in ('curl -sI -A atlas-cli-installer "https://github.com/mongodb/mongodb-atlas-cli/releases/latest" ^| findstr /i "^location:"') do set "ATLAS_LOC=%%a"
if not defined ATLAS_LOC goto :TAG_VIA_PS
for /f "tokens=* delims= " %%a in ("!ATLAS_LOC!") do set "ATLAS_LOC=%%a"
set "ATLAS_LAST_TOKEN="
for %%a in (!ATLAS_LOC:/= !) do set "ATLAS_LAST_TOKEN=%%a"
if not defined ATLAS_LAST_TOKEN goto :TAG_VIA_PS
set "ATLAS_TAG=!ATLAS_LAST_TOKEN!"
if /i "!ATLAS_TAG:~0,1!"=="v" set "ATLAS_TAG=!ATLAS_TAG:~1!"
set "ATLAS_VER=!ATLAS_TAG!"
echo !ATLAS_VER! | findstr /r /c:"^[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*" >nul 2>&1
if not %ERRORLEVEL%==0 goto :TAG_VIA_PS
goto :HAVE_VERSION

:TAG_VIA_PS
if exist "%TEMP%\atlas-tag.b64" del /f /q "%TEMP%\atlas-tag.b64" >nul 2>&1
if exist "%TEMP%\atlas-tag.ps1" del /f /q "%TEMP%\atlas-tag.ps1" >nul 2>&1
>>"%TEMP%\atlas-tag.b64" echo JEVycm9yQWN0aW9uUHJlZmVyZW5jZSA9ICdTdG9wJwpbTmV0LlNlcnZpY2VQb2lu
>>"%TEMP%\atlas-tag.b64" echo dE1hbmFnZXJdOjpTZWN1cml0eVByb3RvY29sID0gW05ldC5TZWN1cml0eVByb3Rv
>>"%TEMP%\atlas-tag.b64" echo Y29sVHlwZV06OlRsczEyCiRvdXRGaWxlID0gJGVudjpBVExBU19UQUdfT1VUCnRy
>>"%TEMP%\atlas-tag.b64" echo eSB7CiAgJHJlcSA9IFtTeXN0ZW0uTmV0Lkh0dHBXZWJSZXF1ZXN0XTo6Q3JlYXRl
>>"%TEMP%\atlas-tag.b64" echo KCdodHRwczovL2dpdGh1Yi5jb20vbW9uZ29kYi9tb25nb2RiLWF0bGFzLWNsaS9y
>>"%TEMP%\atlas-tag.b64" echo ZWxlYXNlcy9sYXRlc3QnKQogICRyZXEuVXNlckFnZW50ID0gJ2F0bGFzLWNsaS1p
>>"%TEMP%\atlas-tag.b64" echo bnN0YWxsZXInCiAgJHJlcS5BbGxvd0F1dG9SZWRpcmVjdCA9ICRmYWxzZQogICRy
>>"%TEMP%\atlas-tag.b64" echo ZXEuVGltZW91dCA9IDIwMDAwCiAgJHJlcS5LZWVwQWxpdmUgPSAkZmFsc2UKICAk
>>"%TEMP%\atlas-tag.b64" echo cmVzcCA9ICRyZXEuR2V0UmVzcG9uc2UoKQogICRsb2MgPSAkcmVzcC5IZWFkZXJz
>>"%TEMP%\atlas-tag.b64" echo WydMb2NhdGlvbiddCiAgJHJlc3AuQ2xvc2UoKQogIGlmICgtbm90ICRsb2MpIHsg
>>"%TEMP%\atlas-tag.b64" echo dGhyb3cgJ05vIExvY2F0aW9uIGhlYWRlci4nIH0KICAkbG9jID0gJGxvYy5Ucmlt
>>"%TEMP%\atlas-tag.b64" echo KCkKICAjIFRha2UgdGhlIGxhc3Qgc2VnbWVudCBhZnRlciAnLycuIEV4YW1wbGUg
>>"%TEMP%\atlas-tag.b64" echo dGFnLXBhdGg6CiAgIyAgIGh0dHBzOi8vZ2l0aHViLmNvbS9tb25nb2RiL21vbmdv
>>"%TEMP%\atlas-tag.b64" echo ZGItYXRsYXMtY2xpL3JlbGVhc2VzL3RhZy9hdGxhc2NsaS92MS41NS4wCiAgIyBM
>>"%TEMP%\atlas-tag.b64" echo YXN0IHNlZ21lbnQgaXMgJ3YxLjU1LjAnLiBTdHJpcCBhIGxlYWRpbmcgJ3YnLgog
>>"%TEMP%\atlas-tag.b64" echo ICR0YWcgPSAkbG9jLlNwbGl0KCcvJylbLTFdLlRyaW0oKQogICR2ZXIgPSAoJHRh
>>"%TEMP%\atlas-tag.b64" echo ZyAtcmVwbGFjZSAnXnYnLCcnKS5UcmltKCkKICAjIE11c3QgbG9vayBsaWtlIFgu
>>"%TEMP%\atlas-tag.b64" echo WS5aIChkaWdpdHMsIGRvdHMsIHBvc3NpYmx5IGh5cGhlbnMgZm9yIHByZS1yZWxl
>>"%TEMP%\atlas-tag.b64" echo YXNlcykKICBpZiAoJHZlciAtbm90bWF0Y2ggJ15cZCtcLlxkK1wuXGQrKFsuXC1d
>>"%TEMP%\atlas-tag.b64" echo LiopPyQnKSB7CiAgICB0aHJvdyAoJ1ZlcnNpb24gZG9lcyBub3QgbG9vayByaWdo
>>"%TEMP%\atlas-tag.b64" echo dDogIicgKyAkdmVyICsgJyIgKGZyb20gdGFnICInICsgJHRhZyArICciKScpCiAg
>>"%TEMP%\atlas-tag.b64" echo fQogIFtTeXN0ZW0uSU8uRmlsZV06OldyaXRlQWxsVGV4dCgkb3V0RmlsZSwgJHZl
>>"%TEMP%\atlas-tag.b64" echo ciwgW1N5c3RlbS5UZXh0LkVuY29kaW5nXTo6VVRGOCkKICBbRW52aXJvbm1lbnRd
>>"%TEMP%\atlas-tag.b64" echo OjpFeGl0KDApCn0gY2F0Y2ggewogIFdyaXRlLUhvc3QgKCdUYWcgbG9va3VwIEZB
>>"%TEMP%\atlas-tag.b64" echo SUxFRDogJyArICRfLkV4Y2VwdGlvbi5NZXNzYWdlKQogIFtFbnZpcm9ubWVudF06
>>"%TEMP%\atlas-tag.b64" echo OkV4aXQoMSkKfQo=
certutil -decode "%TEMP%\atlas-tag.b64" "%TEMP%\atlas-tag.ps1" >nul 2>&1
del /f /q "%TEMP%\atlas-tag.b64" >nul 2>&1
powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%TEMP%\atlas-tag.ps1"
del /f /q "%TEMP%\atlas-tag.ps1" >nul 2>&1
if not exist "%ATLAS_TAG_OUT%" goto :TAG_FAILED
set /p ATLAS_VER=<"%ATLAS_TAG_OUT%"
del /f /q "%ATLAS_TAG_OUT%" >nul 2>&1
if not defined ATLAS_VER goto :TAG_FAILED
echo !ATLAS_VER! | findstr /r /c:"^[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*" >nul 2>&1
if not %ERRORLEVEL%==0 goto :TAG_FAILED
goto :HAVE_VERSION

:TAG_FAILED
echo   - Could not look up the latest version.
echo     Falling back to a known good version.
set "ATLAS_VER=1.55.0"
goto :HAVE_VERSION

:HAVE_VERSION
echo   - Latest version: !ATLAS_VER!
set "ATLAS_URL=https://fastdl.mongodb.org/mongocli/mongodb-atlas-cli_!ATLAS_VER!_windows_x86_64.msi"
set "ATLAS_OUT=!ATLAS_MSI_OUT!"
echo   - URL: !ATLAS_URL!
echo   - Saving to: !ATLAS_MSI_OUT!

set /a DL_ATTEMPT=0
set "ATLAS_FALLBACK_VER=1.55.0"

:DOWNLOAD_TRY
set /a DL_ATTEMPT+=1
echo   - Download attempt !DL_ATTEMPT! of 2
where curl >nul 2>&1
if %ERRORLEVEL%==0 goto :DOWNLOAD_VIA_CURL
goto :DOWNLOAD_VIA_PS

:DOWNLOAD_VIA_CURL
echo   - Downloader: curl (built-in)
curl -fL -A atlas-cli-installer --connect-timeout 30 --max-time 600 --retry 2 --retry-delay 3 -# -o "!ATLAS_MSI_OUT!" "!ATLAS_URL!"
set "DL_RC=!ERRORLEVEL!"
if not !DL_RC!==0 goto :DOWNLOAD_FAILED
if not exist "!ATLAS_MSI_OUT!" goto :DOWNLOAD_FAILED
goto :DOWNLOAD_VERIFY

:DOWNLOAD_VIA_PS
echo   - Downloader: PowerShell (fallback, curl not found)
if exist "%TEMP%\atlas-dl.b64" del /f /q "%TEMP%\atlas-dl.b64" >nul 2>&1
if exist "%TEMP%\atlas-dl.ps1" del /f /q "%TEMP%\atlas-dl.ps1" >nul 2>&1
>>"%TEMP%\atlas-dl.b64" echo JEVycm9yQWN0aW9uUHJlZmVyZW5jZSA9ICdTdG9wJwpbTmV0LlNlcnZpY2VQb2lu
>>"%TEMP%\atlas-dl.b64" echo dE1hbmFnZXJdOjpTZWN1cml0eVByb3RvY29sID0gW05ldC5TZWN1cml0eVByb3Rv
>>"%TEMP%\atlas-dl.b64" echo Y29sVHlwZV06OlRsczEyCiR1cmwgICAgID0gJGVudjpBVExBU19VUkwKJG91dEZp
>>"%TEMP%\atlas-dl.b64" echo bGUgPSAkZW52OkFUTEFTX09VVAokbG9nRmlsZSA9ICRlbnY6QVRMQVNfTE9HCmZ1
>>"%TEMP%\atlas-dl.b64" echo bmN0aW9uIExvZygkbXNnKSB7CiAgJHN0YW1wID0gKEdldC1EYXRlKS5Ub1N0cmlu
>>"%TEMP%\atlas-dl.b64" echo ZygnSEg6bW06c3MnKQogICRsaW5lICA9ICdbJyArICRzdGFtcCArICddICcgKyAk
>>"%TEMP%\atlas-dl.b64" echo bXNnCiAgV3JpdGUtSG9zdCAkbGluZQogIGlmICgkbG9nRmlsZSkgeyB0cnkgeyBB
>>"%TEMP%\atlas-dl.b64" echo ZGQtQ29udGVudCAtUGF0aCAkbG9nRmlsZSAtVmFsdWUgJGxpbmUgLUVycm9yQWN0
>>"%TEMP%\atlas-dl.b64" echo aW9uIFNpbGVudGx5Q29udGludWUgfSBjYXRjaCB7fSB9Cn0KJHJlc3AgPSAkbnVs
>>"%TEMP%\atlas-dl.b64" echo bAokc3RyZWFtID0gJG51bGwKJGZpbGVTdHJlYW0gPSAkbnVsbAp0cnkgewogIExv
>>"%TEMP%\atlas-dl.b64" echo ZyAoJ1NvdXJjZTogJyArICR1cmwpCiAgTG9nICgnU2F2aW5nIHRvOiAnICsgJG91
>>"%TEMP%\atlas-dl.b64" echo dEZpbGUpCiAgJHJlcSA9IFtTeXN0ZW0uTmV0Lkh0dHBXZWJSZXF1ZXN0XTo6Q3Jl
>>"%TEMP%\atlas-dl.b64" echo YXRlKCR1cmwpCiAgJHJlcS5Vc2VyQWdlbnQgPSAnYXRsYXMtY2xpLWluc3RhbGxl
>>"%TEMP%\atlas-dl.b64" echo cicKICAkcmVxLlRpbWVvdXQgPSAzMDAwMAogICRyZXEuUmVhZFdyaXRlVGltZW91
>>"%TEMP%\atlas-dl.b64" echo dCA9IDEyMDAwMAogICRyZXEuS2VlcEFsaXZlID0gJGZhbHNlCiAgJHJlcS5BbGxv
>>"%TEMP%\atlas-dl.b64" echo d0F1dG9SZWRpcmVjdCA9ICR0cnVlCiAgJHJlc3AgPSAkcmVxLkdldFJlc3BvbnNl
>>"%TEMP%\atlas-dl.b64" echo KCkKICAkdG90YWwgPSAkcmVzcC5Db250ZW50TGVuZ3RoCiAgTG9nICgnVG90YWwg
>>"%TEMP%\atlas-dl.b64" echo c2l6ZTogJyArIFtNYXRoXTo6Um91bmQoJHRvdGFsIC8gMU1CLCAyKSArICcgTUIn
>>"%TEMP%\atlas-dl.b64" echo KQogICRzdHJlYW0gPSAkcmVzcC5HZXRSZXNwb25zZVN0cmVhbSgpCiAgJGZpbGVT
>>"%TEMP%\atlas-dl.b64" echo dHJlYW0gPSBbU3lzdGVtLklPLkZpbGVdOjpDcmVhdGUoJG91dEZpbGUpCiAgJGJ1
>>"%TEMP%\atlas-dl.b64" echo ZmZlciA9IE5ldy1PYmplY3QgYnl0ZVtdIDY1NTM2CiAgJGRvd25sb2FkZWQgPSAw
>>"%TEMP%\atlas-dl.b64" echo CiAgJGxhc3RQY3QgPSAtMQogIHdoaWxlICgoJHJlYWQgPSAkc3RyZWFtLlJlYWQo
>>"%TEMP%\atlas-dl.b64" echo JGJ1ZmZlciwgMCwgJGJ1ZmZlci5MZW5ndGgpKSAtZ3QgMCkgewogICAgJGZpbGVT
>>"%TEMP%\atlas-dl.b64" echo dHJlYW0uV3JpdGUoJGJ1ZmZlciwgMCwgJHJlYWQpCiAgICAkZG93bmxvYWRlZCAr
>>"%TEMP%\atlas-dl.b64" echo PSAkcmVhZAogICAgaWYgKCR0b3RhbCAtZ3QgMCkgewogICAgICAkcGN0ID0gW2lu
>>"%TEMP%\atlas-dl.b64" echo dF0oW01hdGhdOjpGbG9vcigoJGRvd25sb2FkZWQgKiAxMDApIC8gJHRvdGFsKSkK
>>"%TEMP%\atlas-dl.b64" echo ICAgICAgaWYgKCRwY3QgLW5lICRsYXN0UGN0IC1hbmQgKCRwY3QgJSAxMCAtZXEg
>>"%TEMP%\atlas-dl.b64" echo MCkpIHsKICAgICAgICAkbGFzdFBjdCA9ICRwY3QKICAgICAgICAkbWIgPSBbTWF0
>>"%TEMP%\atlas-dl.b64" echo aF06OlJvdW5kKCRkb3dubG9hZGVkIC8gMU1CLCAxKQogICAgICAgIFdyaXRlLUhv
>>"%TEMP%\atlas-dl.b64" echo c3QgKCcgIC4uLiAnICsgJHBjdCArICclICAoJyArICRtYiArICcgTUIpJykKICAg
>>"%TEMP%\atlas-dl.b64" echo ICAgfQogICAgfQogIH0KICBpZiAoJGZpbGVTdHJlYW0pIHsgJGZpbGVTdHJlYW0u
>>"%TEMP%\atlas-dl.b64" echo Rmx1c2goKTsgJGZpbGVTdHJlYW0uQ2xvc2UoKTsgJGZpbGVTdHJlYW0gPSAkbnVs
>>"%TEMP%\atlas-dl.b64" echo bCB9CiAgaWYgKCRzdHJlYW0pICAgICB7ICRzdHJlYW0uQ2xvc2UoKTsgICAgICRz
>>"%TEMP%\atlas-dl.b64" echo dHJlYW0gICAgID0gJG51bGwgfQogIGlmICgkcmVzcCkgICAgICAgeyAkcmVzcC5D
>>"%TEMP%\atlas-dl.b64" echo bG9zZSgpOyAgICAgICAkcmVzcCAgICAgICA9ICRudWxsIH0KICBpZiAoLW5vdCAo
>>"%TEMP%\atlas-dl.b64" echo VGVzdC1QYXRoICRvdXRGaWxlKSkgeyB0aHJvdyAnT3V0cHV0IGZpbGUgd2FzIG5v
>>"%TEMP%\atlas-dl.b64" echo dCBzYXZlZC4nIH0KICAkc2l6ZSA9IChHZXQtSXRlbSAkb3V0RmlsZSkuTGVuZ3Ro
>>"%TEMP%\atlas-dl.b64" echo CiAgaWYgKCRzaXplIC1sdCAxMDI0KSB7IHRocm93ICgnRG93bmxvYWRlZCBmaWxl
>>"%TEMP%\atlas-dl.b64" echo IHRvbyBzbWFsbDogJyArICRzaXplICsgJyBieXRlcycpIH0KICBMb2cgKCdEb3du
>>"%TEMP%\atlas-dl.b64" echo bG9hZCBjb21wbGV0ZS4gU2l6ZTogJyArIFtNYXRoXTo6Um91bmQoJHNpemUgLyAx
>>"%TEMP%\atlas-dl.b64" echo TUIsIDIpICsgJyBNQicpCiAgW0Vudmlyb25tZW50XTo6RXhpdCgwKQp9IGNhdGNo
>>"%TEMP%\atlas-dl.b64" echo IHsKICBMb2cgKCdEb3dubG9hZCBGQUlMRUQ6ICcgKyAkXy5FeGNlcHRpb24uTWVz
>>"%TEMP%\atlas-dl.b64" echo c2FnZSkKICB0cnkgeyBpZiAoJGZpbGVTdHJlYW0pIHsgJGZpbGVTdHJlYW0uQ2xv
>>"%TEMP%\atlas-dl.b64" echo c2UoKSB9IH0gY2F0Y2gge30KICB0cnkgeyBpZiAoJHN0cmVhbSkgICAgIHsgJHN0
>>"%TEMP%\atlas-dl.b64" echo cmVhbS5DbG9zZSgpICAgICB9IH0gY2F0Y2gge30KICB0cnkgeyBpZiAoJHJlc3Ap
>>"%TEMP%\atlas-dl.b64" echo ICAgICAgIHsgJHJlc3AuQ2xvc2UoKSAgICAgICB9IH0gY2F0Y2gge30KICBbRW52
>>"%TEMP%\atlas-dl.b64" echo aXJvbm1lbnRdOjpFeGl0KDEpCn0K
certutil -decode "%TEMP%\atlas-dl.b64" "%TEMP%\atlas-dl.ps1" >nul 2>&1
del /f /q "%TEMP%\atlas-dl.b64" >nul 2>&1
powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%TEMP%\atlas-dl.ps1"
set "DL_RC=!ERRORLEVEL!"
del /f /q "%TEMP%\atlas-dl.ps1" >nul 2>&1
echo   - Downloader returned: !DL_RC!
if not !DL_RC!==0 goto :DOWNLOAD_FAILED
if not exist "!ATLAS_MSI_OUT!" goto :DOWNLOAD_FAILED
goto :DOWNLOAD_VERIFY

:DOWNLOAD_VERIFY
echo   - Verifying the downloaded file...
for %%a in ("!ATLAS_MSI_OUT!") do set "ATLAS_SIZE=%%~za"
echo   - File size: !ATLAS_SIZE! bytes
if !ATLAS_SIZE! LSS 1048576 goto :DOWNLOAD_TOO_SMALL
set "MAGIC_OUT=%TEMP%\atlas-magic.txt"
if exist "%MAGIC_OUT%" del /f /q "%MAGIC_OUT%" >nul 2>&1
set "ATLAS_MSI_PATH=!ATLAS_MSI_OUT!"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$b = [System.IO.File]::ReadAllBytes($env:ATLAS_MSI_PATH) | Select-Object -First 4; -join ($b | ForEach-Object { $_.ToString('X2') })" > "%MAGIC_OUT%" 2>nul
if not exist "%MAGIC_OUT%" goto :DOWNLOAD_OK
set "MAGIC_BYTES="
set /p MAGIC_BYTES=<"%MAGIC_OUT%"
del /f /q "%MAGIC_OUT%" >nul 2>&1
set "MAGIC_BYTES=!MAGIC_BYTES: =!"
if /i not "!MAGIC_BYTES!"=="D0CF11E0" goto :BAD_MSI_MAGIC
echo   - File looks like a real MSI ^(magic: !MAGIC_BYTES!^)
goto :DOWNLOAD_OK

:DOWNLOAD_TOO_SMALL
echo   - File too small (!ATLAS_SIZE! bytes). Will retry with fallback version.
del /f /q "!ATLAS_MSI_OUT!" >nul 2>&1
goto :DOWNLOAD_RETRY

:BAD_MSI_MAGIC
echo   - Magic bytes !MAGIC_BYTES! do not match D0CF11E0. Will retry with fallback.
del /f /q "!ATLAS_MSI_OUT!" >nul 2>&1
goto :DOWNLOAD_RETRY

:DOWNLOAD_FAILED
echo   - Download attempt !DL_ATTEMPT! failed.
goto :DOWNLOAD_RETRY

:DOWNLOAD_RETRY
if !DL_ATTEMPT! GEQ 2 goto :DOWNLOAD_GIVE_UP
echo   - Trying again with known-good fallback version !ATLAS_FALLBACK_VER!...
echo !ATLAS_FALLBACK_VER! | findstr /r /c:"^[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*" >nul 2>&1
if not %ERRORLEVEL%==0 goto :DOWNLOAD_GIVE_UP
set "ATLAS_VER=!ATLAS_FALLBACK_VER!"
set "ATLAS_URL=https://fastdl.mongodb.org/mongocli/mongodb-atlas-cli_!ATLAS_VER!_windows_x86_64.msi"
echo   - Fallback URL: !ATLAS_URL!
goto :DOWNLOAD_TRY

:DOWNLOAD_GIVE_UP
echo.
echo [X] Download failed twice. Please check your internet connection.
echo     1st attempt URL: !ATLAS_URL!
echo     Fallback was   : !ATLAS_FALLBACK_VER!
echo [INSTALL] FAILED: download retry exhausted >> "%LAST_LOG%"
echo [INSTALL] last URL: !ATLAS_URL! >> "%LAST_LOG%"
echo [INSTALL] last DL_RC: !DL_RC! >> "%LAST_LOG%"
pause
exit /b 3

:DOWNLOAD_OK
echo   - Download verified.

:STEP_4
echo [Step 4 of 6] Installing Atlas CLI...
echo   - Running msiexec quietly. This can take 1 to 2 minutes.
msiexec /i "!ATLAS_MSI_OUT!" /qn /norestart /l*v "%ATLAS_LOG%"
set "MSI_RC=!ERRORLEVEL!"
echo   - msiexec exit code: !MSI_RC!
if not !MSI_RC!==0 goto :MSI_FAILED
echo   - Install finished.
del /f /q "!ATLAS_MSI_OUT!" >nul 2>&1
goto :REFRESH_PATH

:MSI_FAILED
echo.
echo [X] MSI install failed. See log file:
echo     %ATLAS_LOG%
echo [INSTALL] FAILED at msiexec >> "%LAST_LOG%"
pause
exit /b 3

:REFRESH_PATH
echo [Step 5 of 6] Refreshing PATH...
set "SYS_PATH="
set "USR_PATH="
for /f "tokens=2,*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v Path 2^>nul ^| findstr /i "Path"') do set "SYS_PATH=%%b"
for /f "tokens=2,*" %%a in ('reg query "HKCU\Environment" /v Path 2^>nul ^| findstr /i "Path"') do set "USR_PATH=%%b"
if defined SYS_PATH set "PATH=!SYS_PATH!;!PATH!"
if defined USR_PATH set "PATH=!USR_PATH!;!PATH!"
set "PATH=%ProgramFiles%\MongoDB\MongoDB Atlas CLI\;!PATH!"

:VERIFY_VERSION
echo [Step 6 of 6] Checking the installed version...
set /a VERIFY_TRY=0
:VERIFY_LOOP
where atlas >nul 2>&1
if %ERRORLEVEL%==0 goto :GOT_ATLAS
set /a VERIFY_TRY+=1
if !VERIFY_TRY! GEQ 5 goto :NEEDS_NEW_SHELL
echo   - Not visible yet. Waiting 3 seconds (try !VERIFY_TRY!/5)...
timeout /t 3 /nobreak >nul
goto :VERIFY_LOOP

:GOT_ATLAS
for /f "tokens=*" %%v in ('atlas --version 2^>nul') do set "ATLAS_INSTALLED=%%v"
echo   - Installed: !ATLAS_INSTALLED!
goto :SUCCESS

:NEEDS_NEW_SHELL
echo.
echo ============================================================
echo  Install finished.
echo  Atlas CLI is not visible in THIS Command Prompt window yet,
echo  because Windows updated PATH after this window opened.
echo.
echo  Please OPEN A NEW Command Prompt (or restart your PC),
echo  then type:    atlas --version
echo ============================================================
echo [INSTALL] need new shell >> "%LAST_LOG%"
pause
exit /b 0

:SUCCESS
echo.
echo ============================================================
echo                  INSTALL FINISHED
echo ============================================================
echo   Before : !BEFORE_VER!
echo   After  : !ATLAS_INSTALLED!
echo.
echo   Next step: run RUN.bat to start using Atlas CLI.
echo ============================================================
echo [INSTALL] OK: !ATLAS_INSTALLED! >> "%LAST_LOG%"
pause
exit /b 0
