@echo off
chcp 949 >nul
setlocal EnableExtensions
title MongoDB Atlas CLI - 제거 (Safe Uninstaller)
cd /d "%~dp0"

cls
echo ============================================================
echo    MongoDB Atlas CLI - 안전 제거 (Safe Uninstaller)
echo ============================================================
echo   * 관리자 권한이 필요 없습니다. (No administrator needed.)
echo.
echo   이 작업은 다음을 합니다:
echo     1) 설정을 바탕화면에 백업 (Back up settings to Desktop)
echo     2) 프로그램 폴더 삭제 (Remove the program folder)
echo     3) PATH에서 제거 (Remove from PATH)
echo.
echo   계속하려면 대문자로 YES 를 입력하세요.
echo   다른 것을 입력하면 취소됩니다.
echo   (Type YES in capital letters to continue. Anything else cancels.)
echo ------------------------------------------------------------
set "CONFIRM="
set /p "CONFIRM=계속하려면 YES 입력 (Type YES): "
if not "%CONFIRM%"=="YES" goto :CANCEL

echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0_uninstall.ps1"
set "RC=%ERRORLEVEL%"
echo.
pause
exit /b %RC%

:CANCEL
echo.
echo 취소되었습니다. 아무것도 바뀌지 않았습니다.
echo (Cancelled. Nothing was changed.)
echo.
pause
exit /b 0
