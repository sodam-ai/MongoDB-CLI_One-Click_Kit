@echo off
chcp 949 >nul
setlocal EnableExtensions
title MongoDB Atlas CLI - 시작하기 (Start Here)
cd /d "%~dp0"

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

REM --- 아직 설치 안 됨 ---
echo   처음 오셨군요. 아직 설치되어 있지 않습니다.
echo   (Welcome. It is not installed yet.)
echo.
echo   지금 설치할까요?  관리자 팝업 없이 1~2분이면 끝납니다.
echo   (Install now? No admin popup, about 1-2 minutes.)
echo.
choice /c YN /n /m "   설치=Y, 취소=N 을 누르세요 (Y=install, N=cancel): "
if errorlevel 2 goto :BYE
echo.
call "%~dp0INSTALL.bat"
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
call "%~dp0RUN.bat"
goto :DONE

:DO_INSTALL
call "%~dp0INSTALL.bat"
goto :DONE

:DO_UNINSTALL
call "%~dp0UNINSTALL.bat"
goto :DONE

:BYE
echo.
echo   닫습니다. (Closing.)

:DONE
endlocal
exit /b 0
