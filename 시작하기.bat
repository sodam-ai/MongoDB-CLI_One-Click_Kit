@echo off
chcp 949 >nul
setlocal EnableExtensions
title MongoDB Atlas CLI - 시작하기 (Start Here)
if not exist "%~dp0_common.ps1" goto :NOT_EXTRACTED
cd /d "%~dp0"

if /i "%~1"=="--classic" goto :CLASSIC
call "%~dp0_dashboard.bat" home
if not errorlevel 1 exit /b 0
:CLASSIC

REM --- atlas 설치 여부 자동 감지 ---
set "ATLAS_EXE=%LOCALAPPDATA%\Programs\MongoDBAtlasCLI\bin\atlas.exe"
set "INSTALLED=0"
if exist "%ATLAS_EXE%" set "INSTALLED=1"
where atlas >nul 2>&1
if %ERRORLEVEL%==0 set "INSTALLED=1"

cls
echo ============================================================
echo         MongoDB Atlas CLI - 시작하기 (Start Here)
echo ============================================================
echo.
if "%INSTALLED%"=="1" goto :INSTALLED

REM --- 아직 설치 안 됨: 묻지 않고 바로 설치한다 ---
echo   처음 오셨군요. 바로 설치를 시작합니다. 관리자 팝업 없이 1~2분이면 끝납니다.
echo   (Welcome. Installing now. No admin popup, about 1-2 minutes.)
echo.
call "%~dp0INSTALL.bat" --classic
goto :DONE

REM --- 이미 설치됨 ---
:INSTALLED
echo   이미 설치되어 있습니다. 무엇을 할까요?
echo   (Already installed. What would you like to do?)
echo.
echo     1) 사용하기 - 메뉴 열기       (Use - open the menu)
echo     2) 다시 설치 / 업데이트        (Reinstall / update)
echo     3) 제거하기                    (Uninstall)
echo     0) 닫기                        (Close)
echo.
choice /c 1230 /n /m "   번호 키를 누르세요 (Press a number key): "
if errorlevel 4 goto :BYE
if errorlevel 3 goto :DO_UNINSTALL
if errorlevel 2 goto :DO_INSTALL
if errorlevel 1 goto :DO_RUN

:DO_RUN
call "%~dp0RUN.bat" --classic
goto :DONE

:DO_INSTALL
call "%~dp0INSTALL.bat" --classic
goto :DONE

:DO_UNINSTALL
call "%~dp0UNINSTALL.bat" --classic
goto :DONE

:BYE
echo.
echo   닫습니다. (Closing.)

:DONE
endlocal
exit /b 0

:NOT_EXTRACTED
echo.
echo  [X] 키트의 다른 파일이 함께 있지 않습니다.
echo      압축(ZIP) 파일을 먼저 모두 푼 뒤, 풀린 폴더에서 실행하세요.
echo      (Extract the whole ZIP first, then run this from the extracted folder.)
echo.
pause
exit /b 5
