@echo off
chcp 949 >nul
setlocal EnableExtensions
title MongoDB Atlas CLI - 설치 (One-Click Installer)
if not exist "%~dp0_common.ps1" goto :NOT_EXTRACTED
cd /d "%~dp0"

if /i "%~1"=="--classic" goto :CLASSIC
call "%~dp0_dashboard.bat" install
if not errorlevel 1 exit /b 0
:CLASSIC

cls
echo ============================================================
echo    MongoDB Atlas CLI - 원클릭 설치 (One-Click Installer)
echo ============================================================
echo   * 관리자 권한이 필요 없습니다.
echo   * "예 / 아니오" 팝업(UAC)이 뜨지 않습니다.
echo   (No administrator rights. No Yes/No popup.)
echo.
echo   1~2분 정도 걸립니다. 잠시 기다리세요.
echo   (It takes about 1-2 minutes. Please wait.)
echo ------------------------------------------------------------
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0_install.ps1"
set "RC=%ERRORLEVEL%"

echo.
if not "%RC%"=="0" goto :FAIL
echo ------------------------------------------------------------
echo   끝났습니다. 이제 RUN.bat 을 더블클릭해 사용하세요.
echo   (Done. Double-click RUN.bat to start using it.)
echo ------------------------------------------------------------
echo.
timeout /t 10
exit /b 0

:FAIL
echo ------------------------------------------------------------
echo  [X] 설치 중 문제가 발생했습니다. 위 메시지를 확인하세요.
echo      (Something went wrong. Please read the message above.)
echo      인터넷 연결을 확인하고 다시 실행해 보세요.
echo      (Check your internet and run this again.)
echo ------------------------------------------------------------
echo.
pause
exit /b %RC%

:NOT_EXTRACTED
echo.
echo  [X] 키트의 다른 파일이 함께 있지 않습니다.
echo      압축(ZIP) 파일을 먼저 모두 푼 뒤, 풀린 폴더에서 실행하세요.
echo      (Extract the whole ZIP first, then run this from the extracted folder.)
echo.
pause
exit /b 5
