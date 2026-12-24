@echo off
chcp 949 >nul
setlocal EnableExtensions DisableDelayedExpansion
title MongoDB Atlas CLI - Control Panel

if not exist "%~dp0_common.ps1" goto :NOT_EXTRACTED
set "SCRIPT_DIR=%~dp0"
set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"
cd /d "%SCRIPT_DIR%"
if /i "%~1"=="--menu" goto :NO_DASH
if /i "%~1"=="--diag" goto :NO_DASH
if /i "%~1"=="--classic" goto :NO_DASH
call "%SCRIPT_DIR%\_dashboard.bat" home
if not errorlevel 1 exit /b 0
:NO_DASH
setlocal EnableDelayedExpansion
set "ONESHOT="
if /i "%~1"=="--menu" set "ONESHOT=%~2"
if /i "%~1"=="--diag" set "ONESHOT=diag"
if "!ONESHOT!"=="diag" goto :ONESHOT_RUN

where atlas >nul 2>&1
if %ERRORLEVEL%==0 goto :START
set "SYS_PATH="
set "USR_PATH="
for /f "tokens=2,*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v Path 2^>nul ^| findstr /i "Path"') do set "SYS_PATH=%%b"
for /f "tokens=2,*" %%a in ('reg query "HKCU\Environment" /v Path 2^>nul ^| findstr /i "Path"') do set "USR_PATH=%%b"
if defined SYS_PATH set "PATH=!SYS_PATH!;!PATH!"
if defined USR_PATH set "PATH=!USR_PATH!;!PATH!"
set "PATH=%LOCALAPPDATA%\Programs\MongoDBAtlasCLI\bin;%ProgramFiles%\MongoDB\MongoDB Atlas CLI\;!PATH!"
where atlas >nul 2>&1
if %ERRORLEVEL%==0 goto :START
echo.
echo [X] Atlas CLI가 아직 설치되지 않았습니다. (Atlas CLI is not installed yet.)
echo     먼저 INSTALL.bat을 실행하세요. (Please run INSTALL.bat first.)
pause
exit /b 2

:START
if defined ONESHOT goto :ONESHOT_RUN
goto :MENU

:SET_PATH
set "SYS_PATH2="
set "USR_PATH2="
for /f "tokens=2,*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v Path 2^>nul ^| findstr /i "Path"') do set "SYS_PATH2=%%b"
for /f "tokens=2,*" %%a in ('reg query "HKCU\Environment" /v Path 2^>nul ^| findstr /i "Path"') do set "USR_PATH2=%%b"
if defined SYS_PATH2 set "PATH=!SYS_PATH2!;!PATH!"
if defined USR_PATH2 set "PATH=!USR_PATH2!;!PATH!"
set "PATH=%LOCALAPPDATA%\Programs\MongoDBAtlasCLI\bin;%ProgramFiles%\MongoDB\MongoDB Atlas CLI\;!PATH!"
exit /b 0

REM 대시보드 창이 부르는 방식: 번호 하나만 실행하고 끝난다.
:ONESHOT_RUN
call :SET_PATH
set "CHOICE=!ONESHOT!"
if "!CHOICE!"=="diag" goto :OPT_DIAG
goto :DISPATCH

:MENU
call :SET_PATH
cls
echo ============================================================
echo         MongoDB Atlas CLI - Control Panel  (제어판)
echo ============================================================
call :GET_VER
echo   Installed version (설치된 버전) : !CUR_VER!
set "WHOAMI_OUT=%TEMP%\atlas-whoami.txt"
atlas auth whoami >"%WHOAMI_OUT%" 2>&1
set "LOGGED_AS=(not logged in)"
set /p LOGGED_AS=<"%WHOAMI_OUT%"
del /f /q "%WHOAMI_OUT%" >nul 2>&1
echo !LOGGED_AS! | findstr /i /b /c:"Error" >nul 2>&1
if %ERRORLEVEL%==0 set "LOGGED_AS=(not logged in)"
echo !LOGGED_AS! | findstr /i /b /c:"ERROR" >nul 2>&1
if %ERRORLEVEL%==0 set "LOGGED_AS=(not logged in)"
echo   Logged in as (로그인 계정) : !LOGGED_AS!
echo   Folder (폴더)            : !SCRIPT_DIR!
echo ------------------------------------------------------------
echo   ACCOUNT  (계정)
echo     1) Log In   로그인          (atlas auth login)
echo     2) Log Out  로그아웃        (atlas auth logout)
echo     3) Who Am I 내 정보 확인    (atlas auth whoami)
echo.
echo   VERSION  (버전)
echo     4) Show Version  버전 보기
echo     5) Check For Update  업데이트 확인 (최신과 비교)
echo     6) Update To Latest Version  최신으로 업데이트
echo.
echo   RESOURCES  (내 자원)
echo     7) List My Projects     내 프로젝트 목록     (atlas projects list)
echo     8) List My Clusters     내 클러스터 목록     (atlas clusters list)
echo     9) List Organizations   조직 목록            (atlas organizations list)
echo    10) Show Current Config  현재 설정 보기       (atlas config describe default)
echo    11) Set Default Project  기본 프로젝트 설정   (atlas config set project_id)
echo    12) First-Time Configure 최초 설정            (atlas config init)
echo.
echo   HELP and TOOLS  (도움말과 도구)
echo    13) Show Built-in Help  도움말 보기
echo    14) Open Online Documentation  온라인 설명서 열기
echo    15) Free Atlas Command  직접 명령 입력 (type your own)
echo    16) Open Project Folder in Explorer  키트 폴더 열기
echo    17) Open Atlas Config Folder in Explorer  설정 폴더 열기
echo    18) Export Diagnostics To a File  진단 파일 저장
echo.
echo     0) Quit  종료
echo.
echo !LOGGED_AS! | findstr /i /c:"not logged in" >nul 2>&1
if %ERRORLEVEL%==0 goto :HINT_LOGIN
echo   * 지금 누를 번호: 준비 완료. 8 번 누르면 내 클러스터가 보여요.   [Press 8 = Clusters]
goto :HINT_DONE
:HINT_LOGIN
echo   * 지금 누를 번호: 아직 로그인 전. 1 번 누르고 Enter 하세요.   [Press 1 = Log in]
:HINT_DONE
echo ------------------------------------------------------------
set "CHOICE="
set /p "CHOICE=번호를 입력하고 Enter (Type a number and press Enter): "
if not defined CHOICE goto :MENU
:DISPATCH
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
echo   없는 번호입니다. 다시 선택하세요. (That is not a valid choice.)
if defined ONESHOT exit /b 1
timeout /t 2 /nobreak >nul
goto :MENU

:OPT_LOGIN
cls & echo === LOG IN  로그인 === & echo.
echo  로그인 방식을 물으면, 처음이라면 UserAccount 에서 Enter 를 누르세요. 브라우저가 열립니다.
echo  (If asked for a login type, press Enter on UserAccount. A browser opens.)
atlas auth login
goto :BACK

:OPT_LOGOUT
cls & echo === LOG OUT  로그아웃 === & echo.
atlas auth logout --force
goto :BACK

:OPT_WHOAMI
cls & echo === WHO AM I  내 정보 === & echo.
atlas auth whoami
goto :BACK

:OPT_VERSION
cls & echo === VERSION  버전 === & echo.
atlas --version
goto :BACK

:OPT_CHECK_UPDATE
cls & echo === CHECK FOR UPDATE  업데이트 확인 === & echo.
call :GET_VER
echo  Installed     : !CUR_VER!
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
echo !LATEST_VER!| findstr /e /l /c:"!CUR_VER!" >nul 2>&1
if %ERRORLEVEL%==0 goto :CHECK_SAME
echo  업데이트가 있습니다. 6번을 누르세요. (An update is available: choose 6.)
goto :BACK
:CHECK_SAME
echo  최신입니다. (You are up to date.)
goto :BACK

:OPT_UPDATE
cls & echo === UPDATE TO LATEST  최신 업데이트 === & echo.
echo  키트 설치 절차를 다시 실행해 최신으로 바꿉니다. 관리자 권한은 필요 없습니다.
echo  (Re-running the kit installer. No administrator rights needed.)
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File ".\_install.ps1"
goto :BACK


:OPT_PROJECTS
cls & echo === MY PROJECTS  내 프로젝트 === & echo.
atlas projects list --limit 500
goto :BACK

:OPT_CLUSTERS
cls & echo === MY CLUSTERS  내 클러스터 === & echo.
atlas clusters list --limit 500
goto :BACK

:OPT_ORGS
cls & echo === MY ORGANIZATIONS  내 조직 === & echo.
atlas organizations list --limit 500
goto :BACK

:OPT_CONFIG_SHOW
cls & echo === CURRENT CONFIG  현재 설정 === & echo.
atlas config describe default
goto :BACK

:OPT_SET_PROJECT
cls & echo === SET DEFAULT PROJECT  기본 프로젝트 설정 === & echo.
echo  프로젝트 ID(24자리)를 붙여넣으세요. Please paste your Project ID (24 hex characters).
set "PROJ_ID="
set /p "PROJ_ID=Project ID: "
if not defined PROJ_ID goto :BACK
atlas config set project_id "!PROJ_ID!"
goto :BACK

:OPT_CONFIG_INIT
cls & echo === FIRST-TIME CONFIGURE  최초 설정 === & echo.
echo  로그인 방식 고르기(계정, 서비스 계정, API 키). Choose how to log in.
atlas config init
goto :BACK

:OPT_HELP
cls & echo === BUILT-IN HELP  도움말 === & echo.
atlas --help
goto :BACK

:OPT_DOCS
cls & echo === ONLINE DOCS  온라인 설명서 === & echo.
start "" "https://www.mongodb.com/docs/atlas/cli/current/"
echo  Opened your browser.
goto :BACK

:OPT_FREE
cls & echo === FREE COMMAND  직접 명령 입력 === & echo.
echo  Atlas 명령을 직접 입력하세요. 예:  projects list
echo  ("atlas"는 빼고 입력하세요. 자동으로 붙여줍니다.)
:FREE_LOOP
set "FREE_CMD="
set /p "FREE_CMD=atlas "
if not defined FREE_CMD goto :FREE_DONE
atlas !FREE_CMD!
if defined ONESHOT goto :FREE_LOOP
goto :BACK
:FREE_DONE
if defined ONESHOT exit /b 0
goto :BACK

:OPT_OPEN_FOLDER
cls & echo === OPEN PROJECT FOLDER  키트 폴더 열기 === & echo.
start "" explorer "!SCRIPT_DIR!"
echo  Opened: !SCRIPT_DIR!
goto :BACK

:OPT_OPEN_CONFIG
cls & echo === OPEN ATLAS CONFIG FOLDER  설정 폴더 === & echo.
set "ATLAS_CFG_DIR=%APPDATA%\atlascli"
if not exist "!ATLAS_CFG_DIR!" mkdir "!ATLAS_CFG_DIR!" >nul 2>&1
start "" explorer "!ATLAS_CFG_DIR!"
echo  Opened: !ATLAS_CFG_DIR!
goto :BACK

:OPT_DIAG
cls & echo === EXPORT DIAGNOSTICS  진단 파일 저장 === & echo.
set "DIAG_FILE=!SCRIPT_DIR!\atlas-diagnostics.txt"
echo Atlas CLI Diagnostics > "!DIAG_FILE!"
echo Date: %DATE% %TIME% >> "!DIAG_FILE!"
echo Computer: %COMPUTERNAME% >> "!DIAG_FILE!"
echo User: %USERNAME% >> "!DIAG_FILE!"
echo OS Arch: %PROCESSOR_ARCHITECTURE% >> "!DIAG_FILE!"
for /f "tokens=2 delims=[]" %%v in ('ver') do echo Windows: %%v >> "!DIAG_FILE!"
echo Folder: !SCRIPT_DIR! >> "!DIAG_FILE!"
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
if defined ONESHOT goto :ONESHOT_END
echo.
echo ------------------------------------------------------------
pause
goto :MENU

:ONESHOT_END
set "RC=%ERRORLEVEL%"
if "!ONESHOT!"=="diag" exit /b 0
if not "!RC!"=="0" goto :ONESHOT_FAIL
echo.
echo  완료했습니다. 잠시 뒤 창이 닫힙니다. (Done.)
timeout /t 3 >nul 2>&1
exit /b 0
:ONESHOT_FAIL
echo.
echo  [X] 실패했습니다. 위 내용을 확인하세요. (Something went wrong.)
pause
exit /b !RC!

:GET_VER
set "CUR_VER="
for /f "tokens=3" %%v in ('atlas --version 2^>nul ^| findstr /b /c:"atlascli version:"') do set "CUR_VER=%%v"
exit /b 0

:BYE
echo Bye!
exit /b 0

:NOT_EXTRACTED
echo.
echo  [X] 키트의 다른 파일이 함께 있지 않습니다.
echo      압축(ZIP) 파일을 먼저 모두 푼 뒤, 풀린 폴더에서 실행하세요.
echo      (Extract the whole ZIP first, then run this from the extracted folder.)
echo.
pause
exit /b 5
