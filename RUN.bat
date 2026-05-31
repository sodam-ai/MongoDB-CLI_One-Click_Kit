@echo off
chcp 65001 >nul
setlocal EnableExtensions EnableDelayedExpansion
title MongoDB Atlas CLI - Control Panel

set "SCRIPT_DIR=%~dp0"
set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"
cd /d "%SCRIPT_DIR%"
set "LAST_LOG=%SCRIPT_DIR%\last-run.log"

where atlas >nul 2>&1
if %ERRORLEVEL%==0 goto :MENU
set "SYS_PATH="
set "USR_PATH="
for /f "tokens=2,*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v Path 2^>nul ^| findstr /i "Path"') do set "SYS_PATH=%%b"
for /f "tokens=2,*" %%a in ('reg query "HKCU\Environment" /v Path 2^>nul ^| findstr /i "Path"') do set "USR_PATH=%%b"
if defined SYS_PATH set "PATH=!SYS_PATH!;!PATH!"
if defined USR_PATH set "PATH=!USR_PATH!;!PATH!"
set "PATH=%ProgramFiles%\MongoDB\MongoDB Atlas CLI\;!PATH!"
where atlas >nul 2>&1
if %ERRORLEVEL%==0 goto :MENU
echo.
echo [X] Atlas CLI is not installed yet.
echo     Please run INSTALL.bat first.
pause
exit /b 2

:MENU
set "SYS_PATH2="
set "USR_PATH2="
for /f "tokens=2,*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v Path 2^>nul ^| findstr /i "Path"') do set "SYS_PATH2=%%b"
for /f "tokens=2,*" %%a in ('reg query "HKCU\Environment" /v Path 2^>nul ^| findstr /i "Path"') do set "USR_PATH2=%%b"
if defined SYS_PATH2 set "PATH=!SYS_PATH2!;!PATH!"
if defined USR_PATH2 set "PATH=!USR_PATH2!;!PATH!"
set "PATH=%ProgramFiles%\MongoDB\MongoDB Atlas CLI\;!PATH!"
cls
echo ============================================================
echo         MongoDB Atlas CLI - Control Panel
echo ============================================================
for /f "tokens=*" %%v in ('atlas --version 2^>nul') do set "CUR_VER_LINE=%%v"
echo   Installed version : !CUR_VER_LINE!
set "WHOAMI_OUT=%TEMP%\atlas-whoami.txt"
atlas auth whoami >"%WHOAMI_OUT%" 2>&1
set "LOGGED_AS=(not logged in)"
set /p LOGGED_AS=<"%WHOAMI_OUT%"
del /f /q "%WHOAMI_OUT%" >nul 2>&1
echo !LOGGED_AS! | findstr /i /b /c:"Error" >nul 2>&1
if %ERRORLEVEL%==0 set "LOGGED_AS=(not logged in)"
echo !LOGGED_AS! | findstr /i /b /c:"ERROR" >nul 2>&1
if %ERRORLEVEL%==0 set "LOGGED_AS=(not logged in)"
echo   Logged in as      : !LOGGED_AS!
echo   Folder            : %SCRIPT_DIR%
echo ------------------------------------------------------------
echo   ACCOUNT
echo     1) Log In   (atlas auth login)
echo     2) Log Out  (atlas auth logout)
echo     3) Who Am I (atlas auth whoami)
echo.
echo   VERSION
echo     4) Show Version
echo     5) Check For Update (compare with newest online)
echo     6) Update To Latest Version
echo.
echo   RESOURCES
echo     7) List My Projects     (atlas projects list)
echo     8) List My Clusters     (atlas clusters list)
echo     9) List Organizations   (atlas organizations list)
echo    10) Show Current Config  (atlas config describe default)
echo    11) Set Default Project  (atlas config set project_id)
echo    12) First-Time Configure (atlas config init)
echo.
echo   HELP and TOOLS
echo    13) Show Built-in Help
echo    14) Open Online Documentation
echo    15) Free Atlas Command (type your own)
echo    16) Open Project Folder in Explorer
echo    17) Open Atlas Config Folder in Explorer
echo    18) Export Diagnostics To a File
echo.
echo     0) Quit
echo ------------------------------------------------------------
set "CHOICE="
set /p "CHOICE=Type a number and press Enter: "
if not defined CHOICE goto :MENU
if "!CHOICE!"=="1"  goto :OPT_LOGIN
if "!CHOICE!"=="2"  goto :OPT_LOGOUT
if "!CHOICE!"=="3"  goto :OPT_WHOAMI
if "!CHOICE!"=="4"  goto :OPT_VERSION
if "!CHOICE!"=="5"  goto :OPT_CHECK_UPDATE
if "!CHOICE!"=="6"  goto :OPT_UPDATE
if "!CHOICE!"=="7"  goto :OPT_PROJECTS
if "!CHOICE!"=="8"  goto :OPT_CLUSTERS
if "!CHOICE!"=="9"  goto :OPT_ORGS
if "!CHOICE!"=="10" goto :OPT_CONFIG_SHOW
if "!CHOICE!"=="11" goto :OPT_SET_PROJECT
if "!CHOICE!"=="12" goto :OPT_CONFIG_INIT
if "!CHOICE!"=="13" goto :OPT_HELP
if "!CHOICE!"=="14" goto :OPT_DOCS
if "!CHOICE!"=="15" goto :OPT_FREE
if "!CHOICE!"=="16" goto :OPT_OPEN_FOLDER
if "!CHOICE!"=="17" goto :OPT_OPEN_CONFIG
if "!CHOICE!"=="18" goto :OPT_DIAG
if "!CHOICE!"=="0"  goto :BYE
echo   That is not a valid choice. Please try again.
timeout /t 2 /nobreak >nul
goto :MENU

:OPT_LOGIN
cls & echo === LOG IN === & echo.
echo  A browser window will open. Sign in to MongoDB Atlas.
atlas auth login
goto :BACK

:OPT_LOGOUT
cls & echo === LOG OUT === & echo.
atlas auth logout --force
goto :BACK

:OPT_WHOAMI
cls & echo === WHO AM I === & echo.
atlas auth whoami
goto :BACK

:OPT_VERSION
cls & echo === VERSION === & echo.
atlas --version
goto :BACK

:OPT_CHECK_UPDATE
cls & echo === CHECK FOR UPDATE === & echo.
for /f "tokens=*" %%v in ('atlas --version 2^>nul') do set "LOCAL_VER_LINE=%%v"
echo  Installed: !LOCAL_VER_LINE!
set "LATEST_VER="
where curl >nul 2>&1
if %ERRORLEVEL%==0 goto :CHECK_VIA_CURL
goto :CHECK_VIA_PS

:CHECK_VIA_CURL
for /f "tokens=2 delims= " %%a in ('curl -sI -A atlas-cli-check "https://github.com/mongodb/mongodb-atlas-cli/releases/latest" ^| findstr /i "^location:"') do set "LATEST_LOC=%%a"
if not defined LATEST_LOC goto :CHECK_FAILED
set "LATEST_LAST_TOKEN="
for %%a in (!LATEST_LOC:/= !) do set "LATEST_LAST_TOKEN=%%a"
if not defined LATEST_LAST_TOKEN goto :CHECK_FAILED
set "LATEST_TAG=!LATEST_LAST_TOKEN!"
if /i "!LATEST_TAG:~0,1!"=="v" set "LATEST_TAG=!LATEST_TAG:~1!"
set "LATEST_VER=!LATEST_TAG!"
echo !LATEST_VER! | findstr /r /c:"^[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*" >nul 2>&1
if not %ERRORLEVEL%==0 goto :CHECK_FAILED
goto :CHECK_SHOW

:CHECK_VIA_PS
set "ATLAS_TAG_OUT=%TEMP%\atlas-check-tag.txt"
if exist "%ATLAS_TAG_OUT%" del /f /q "%ATLAS_TAG_OUT%" >nul 2>&1
if exist "%TEMP%\atlas-check.b64" del /f /q "%TEMP%\atlas-check.b64" >nul 2>&1
if exist "%TEMP%\atlas-check.ps1" del /f /q "%TEMP%\atlas-check.ps1" >nul 2>&1
>>"%TEMP%\atlas-check.b64" echo JEVycm9yQWN0aW9uUHJlZmVyZW5jZSA9ICdTdG9wJwpbTmV0LlNlcnZpY2VQb2lu
>>"%TEMP%\atlas-check.b64" echo dE1hbmFnZXJdOjpTZWN1cml0eVByb3RvY29sID0gW05ldC5TZWN1cml0eVByb3Rv
>>"%TEMP%\atlas-check.b64" echo Y29sVHlwZV06OlRsczEyCiRvdXRGaWxlID0gJGVudjpBVExBU19UQUdfT1VUCnRy
>>"%TEMP%\atlas-check.b64" echo eSB7CiAgJHJlcSA9IFtTeXN0ZW0uTmV0Lkh0dHBXZWJSZXF1ZXN0XTo6Q3JlYXRl
>>"%TEMP%\atlas-check.b64" echo KCdodHRwczovL2dpdGh1Yi5jb20vbW9uZ29kYi9tb25nb2RiLWF0bGFzLWNsaS9y
>>"%TEMP%\atlas-check.b64" echo ZWxlYXNlcy9sYXRlc3QnKQogICRyZXEuVXNlckFnZW50ID0gJ2F0bGFzLWNsaS1p
>>"%TEMP%\atlas-check.b64" echo bnN0YWxsZXInCiAgJHJlcS5BbGxvd0F1dG9SZWRpcmVjdCA9ICRmYWxzZQogICRy
>>"%TEMP%\atlas-check.b64" echo ZXEuVGltZW91dCA9IDIwMDAwCiAgJHJlcS5LZWVwQWxpdmUgPSAkZmFsc2UKICAk
>>"%TEMP%\atlas-check.b64" echo cmVzcCA9ICRyZXEuR2V0UmVzcG9uc2UoKQogICRsb2MgPSAkcmVzcC5IZWFkZXJz
>>"%TEMP%\atlas-check.b64" echo WydMb2NhdGlvbiddCiAgJHJlc3AuQ2xvc2UoKQogIGlmICgtbm90ICRsb2MpIHsg
>>"%TEMP%\atlas-check.b64" echo dGhyb3cgJ05vIExvY2F0aW9uIGhlYWRlci4nIH0KICAkbG9jID0gJGxvYy5Ucmlt
>>"%TEMP%\atlas-check.b64" echo KCkKICAjIFRha2UgdGhlIGxhc3Qgc2VnbWVudCBhZnRlciAnLycuIEV4YW1wbGUg
>>"%TEMP%\atlas-check.b64" echo dGFnLXBhdGg6CiAgIyAgIGh0dHBzOi8vZ2l0aHViLmNvbS9tb25nb2RiL21vbmdv
>>"%TEMP%\atlas-check.b64" echo ZGItYXRsYXMtY2xpL3JlbGVhc2VzL3RhZy9hdGxhc2NsaS92MS41NS4wCiAgIyBM
>>"%TEMP%\atlas-check.b64" echo YXN0IHNlZ21lbnQgaXMgJ3YxLjU1LjAnLiBTdHJpcCBhIGxlYWRpbmcgJ3YnLgog
>>"%TEMP%\atlas-check.b64" echo ICR0YWcgPSAkbG9jLlNwbGl0KCcvJylbLTFdLlRyaW0oKQogICR2ZXIgPSAoJHRh
>>"%TEMP%\atlas-check.b64" echo ZyAtcmVwbGFjZSAnXnYnLCcnKS5UcmltKCkKICAjIE11c3QgbG9vayBsaWtlIFgu
>>"%TEMP%\atlas-check.b64" echo WS5aIChkaWdpdHMsIGRvdHMsIHBvc3NpYmx5IGh5cGhlbnMgZm9yIHByZS1yZWxl
>>"%TEMP%\atlas-check.b64" echo YXNlcykKICBpZiAoJHZlciAtbm90bWF0Y2ggJ15cZCtcLlxkK1wuXGQrKFsuXC1d
>>"%TEMP%\atlas-check.b64" echo LiopPyQnKSB7CiAgICB0aHJvdyAoJ1ZlcnNpb24gZG9lcyBub3QgbG9vayByaWdo
>>"%TEMP%\atlas-check.b64" echo dDogIicgKyAkdmVyICsgJyIgKGZyb20gdGFnICInICsgJHRhZyArICciKScpCiAg
>>"%TEMP%\atlas-check.b64" echo fQogIFtTeXN0ZW0uSU8uRmlsZV06OldyaXRlQWxsVGV4dCgkb3V0RmlsZSwgJHZl
>>"%TEMP%\atlas-check.b64" echo ciwgW1N5c3RlbS5UZXh0LkVuY29kaW5nXTo6VVRGOCkKICBbRW52aXJvbm1lbnRd
>>"%TEMP%\atlas-check.b64" echo OjpFeGl0KDApCn0gY2F0Y2ggewogIFdyaXRlLUhvc3QgKCdUYWcgbG9va3VwIEZB
>>"%TEMP%\atlas-check.b64" echo SUxFRDogJyArICRfLkV4Y2VwdGlvbi5NZXNzYWdlKQogIFtFbnZpcm9ubWVudF06
>>"%TEMP%\atlas-check.b64" echo OkV4aXQoMSkKfQo=
certutil -decode "%TEMP%\atlas-check.b64" "%TEMP%\atlas-check.ps1" >nul 2>&1
del /f /q "%TEMP%\atlas-check.b64" >nul 2>&1
powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%TEMP%\atlas-check.ps1"
del /f /q "%TEMP%\atlas-check.ps1" >nul 2>&1
if not exist "%ATLAS_TAG_OUT%" goto :CHECK_FAILED
set /p LATEST_VER=<"%ATLAS_TAG_OUT%"
del /f /q "%ATLAS_TAG_OUT%" >nul 2>&1
goto :CHECK_SHOW

:CHECK_FAILED
echo  Could not reach GitHub. Please try again later.
goto :BACK

:CHECK_SHOW
if not defined LATEST_VER goto :CHECK_FAILED
echo  Newest online : !LATEST_VER!
echo.
echo  If the two versions are different, choose option 6 to update.
goto :BACK

:OPT_UPDATE
cls & echo === UPDATE TO LATEST === & echo.
echo  This will install the newest Atlas CLI on top of the old one.
echo  You may need administrator rights.
echo.
where winget >nul 2>&1
if %ERRORLEVEL%==0 goto :UPDATE_WINGET
goto :UPDATE_RERUN_INSTALLER

:UPDATE_WINGET
winget upgrade --id MongoDB.MongoDBAtlasCLI --silent --accept-source-agreements --accept-package-agreements
goto :BACK

:UPDATE_RERUN_INSTALLER
echo  winget is not on this PC. Please re-run INSTALL.bat to update.
echo  It will download the newest MSI and replace the old one.
goto :BACK

:OPT_PROJECTS
cls & echo === MY PROJECTS === & echo.
atlas projects list
goto :BACK

:OPT_CLUSTERS
cls & echo === MY CLUSTERS === & echo.
atlas clusters list
goto :BACK

:OPT_ORGS
cls & echo === MY ORGANIZATIONS === & echo.
atlas organizations list
goto :BACK

:OPT_CONFIG_SHOW
cls & echo === CURRENT CONFIG === & echo.
atlas config describe default
goto :BACK

:OPT_SET_PROJECT
cls & echo === SET DEFAULT PROJECT === & echo.
echo  Please paste your Project ID (24 hex characters).
set "PROJ_ID="
set /p "PROJ_ID=Project ID: "
if not defined PROJ_ID goto :BACK
atlas config set project_id "!PROJ_ID!"
goto :BACK

:OPT_CONFIG_INIT
cls & echo === FIRST-TIME CONFIGURE === & echo.
echo  This will ask you for your API key and default project.
atlas config init
goto :BACK

:OPT_HELP
cls & echo === BUILT-IN HELP === & echo.
atlas --help
goto :BACK

:OPT_DOCS
cls & echo === ONLINE DOCS === & echo.
start "" "https://www.mongodb.com/docs/atlas/cli/current/"
echo  Opened your browser.
goto :BACK

:OPT_FREE
cls & echo === FREE COMMAND === & echo.
echo  Type any Atlas CLI command, for example:  projects list
echo  (Just leave out the word "atlas" - we add it for you.)
set "FREE_CMD="
set /p "FREE_CMD=atlas "
if not defined FREE_CMD goto :BACK
atlas !FREE_CMD!
goto :BACK

:OPT_OPEN_FOLDER
cls & echo === OPEN PROJECT FOLDER === & echo.
start "" explorer "%SCRIPT_DIR%"
echo  Opened: %SCRIPT_DIR%
goto :BACK

:OPT_OPEN_CONFIG
cls & echo === OPEN ATLAS CONFIG FOLDER === & echo.
set "ATLAS_CFG_DIR=%USERPROFILE%\.config\atlascli"
if not exist "!ATLAS_CFG_DIR!" mkdir "!ATLAS_CFG_DIR!" >nul 2>&1
start "" explorer "!ATLAS_CFG_DIR!"
echo  Opened: !ATLAS_CFG_DIR!
goto :BACK

:OPT_DIAG
cls & echo === EXPORT DIAGNOSTICS === & echo.
set "DIAG_FILE=%SCRIPT_DIR%\atlas-diagnostics.txt"
echo Atlas CLI Diagnostics > "!DIAG_FILE!"
echo Date: %DATE% %TIME% >> "!DIAG_FILE!"
echo Computer: %COMPUTERNAME% >> "!DIAG_FILE!"
echo User: %USERNAME% >> "!DIAG_FILE!"
echo OS Arch: %PROCESSOR_ARCHITECTURE% >> "!DIAG_FILE!"
for /f "tokens=2 delims=[]" %%v in ('ver') do echo Windows: %%v >> "!DIAG_FILE!"
echo Folder: %SCRIPT_DIR% >> "!DIAG_FILE!"
echo. >> "!DIAG_FILE!"
echo --- atlas --version --- >> "!DIAG_FILE!"
atlas --version >> "!DIAG_FILE!" 2>&1
echo. >> "!DIAG_FILE!"
echo --- atlas auth whoami --- >> "!DIAG_FILE!"
atlas auth whoami >> "!DIAG_FILE!" 2>&1
echo. >> "!DIAG_FILE!"
echo --- where atlas --- >> "!DIAG_FILE!"
where atlas >> "!DIAG_FILE!" 2>&1
echo. >> "!DIAG_FILE!"
echo --- PATH --- >> "!DIAG_FILE!"
echo !PATH! >> "!DIAG_FILE!"
echo. >> "!DIAG_FILE!"
echo --- Disk Space --- >> "!DIAG_FILE!"
powershell -NoProfile -Command "[System.IO.DriveInfo]::GetDrives() | Where-Object { $_.IsReady } | Format-Table Name, @{Name='FreeGB';Expression={[math]::Round($_.AvailableFreeSpace/1GB,2)}}, @{Name='TotalGB';Expression={[math]::Round($_.TotalSize/1GB,2)}} -AutoSize" >> "!DIAG_FILE!" 2>&1
echo  Saved to: !DIAG_FILE!
goto :BACK

:BACK
echo.
echo ------------------------------------------------------------
pause
goto :MENU

:BYE
echo Bye!
exit /b 0
