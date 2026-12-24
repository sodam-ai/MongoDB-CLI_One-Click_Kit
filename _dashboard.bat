@echo off
chcp 949 >nul
setlocal EnableExtensions DisableDelayedExpansion
REM 대시보드 창을 띄운다. 사용: call "%~dp0_dashboard.bat" home 또는 install, uninstall
REM 결과: 0 = 창이 열림, 1 = 부른 bat 이 검은 창으로 이어간다
echo.
echo   대시보드 창을 여는 중입니다... (Opening the dashboard...)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\dashboard\dash_open.ps1" -Screen "%~1"
if errorlevel 1 goto :CLASSIC
exit /b 0

:CLASSIC
echo   대시보드를 열지 못해 예전 방식(검은 창)으로 엽니다. (Falling back to this window.)
exit /b 1
