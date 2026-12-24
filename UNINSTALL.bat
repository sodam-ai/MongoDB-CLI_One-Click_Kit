@echo off
chcp 949 >nul
setlocal EnableExtensions
title MongoDB Atlas CLI - 제거 (Safe Uninstaller)
if not exist "%~dp0_common.ps1" goto :NOT_EXTRACTED
cd /d "%~dp0"

if /i "%~1"=="--classic" goto :CLASSIC
call "%~dp0_dashboard.bat" uninstall
if not errorlevel 1 exit /b 0
:CLASSIC

cls
echo ============================================================
echo    MongoDB Atlas CLI - 안전 제거 (Safe Uninstaller)
echo ============================================================
echo   * 관리자 권한이 필요 없습니다. (No administrator needed.)
echo.
echo   이 작업은 다음을 합니다:
echo     1) 설정을 바탕화면에 백업하고 로그아웃 (Back up and log out)
echo     2) 프로그램 폴더 삭제 (Remove the program folder)
echo     3) PATH에서 제거 (Remove from PATH)
echo   * 다른 atlas 가 있으면 설정과 로그인은 남깁니다.
echo ------------------------------------------------------------
choice /c YN /n /m "   제거할까요?  Y=제거  N=취소 (Y/N): "
if errorlevel 2 goto :CANCEL
set "MODE=Auto"

:RUN
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0_uninstall.ps1" -Settings %MODE%
set "RC=%ERRORLEVEL%"
echo.
if "%RC%"=="11" goto :LOGOUT_FAILED
if not "%RC%"=="0" goto :FAIL
timeout /t 10
exit /b 0

:LOGOUT_FAILED
echo     1) 다시 시도 (Try again)
echo     2) 설정, 로그인은 남기고 프로그램만 제거 (Keep settings)
echo     0) 그만 (Stop)
choice /c 120 /n /m "   번호 키를 누르세요 (Press a number key): "
if errorlevel 3 goto :STOPPED
if errorlevel 2 goto :KEEP
goto :RUN

:KEEP
set "MODE=Keep"
goto :RUN

:STOPPED
exit /b 11

:FAIL
pause
exit /b %RC%

:CANCEL
echo.
echo 취소되었습니다. 아무것도 바뀌지 않았습니다. (Cancelled.)
timeout /t 10
exit /b 0

:NOT_EXTRACTED
echo.
echo  [X] 키트의 다른 파일이 함께 있지 않습니다.
echo      압축(ZIP) 파일을 먼저 모두 푼 뒤, 풀린 폴더에서 실행하세요.
echo      (Extract the whole ZIP first, then run this from the extracted folder.)
echo.
pause
exit /b 5
