@echo off
chcp 65001 >nul
setlocal EnableExtensions EnableDelayedExpansion
title MongoDB Atlas CLI - Safe Uninstaller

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
set "UNINST_LOG=%TEMP%\atlas-uninstaller.log"
set "LAST_LOG=%SCRIPT_DIR%\last-run.log"
if exist "%UNINST_LOG%" del /f /q "%UNINST_LOG%" >nul 2>&1
echo [UNINSTALL] starting at %DATE% %TIME% >> "%LAST_LOG%"

cls
echo ============================================================
echo          MongoDB Atlas CLI - Safe Uninstaller
echo ============================================================
echo  This will:
echo    1) Back up your Atlas CLI settings to your Temp folder
echo    2) Log you out of Atlas
echo    3) Remove the Atlas CLI program
echo    4) Clean up leftover settings on your PC
echo.
echo  To go ahead, you must type the word YES (in capital letters).
echo  Anything else will cancel.
echo ------------------------------------------------------------
set "CONFIRM="
set /p "CONFIRM=Type YES to continue: "
if not "!CONFIRM!"=="YES" goto :CANCEL

echo [Step 1 of 5] Backing up your settings...
set "BACKUP_DIR=%TEMP%\atlas-config-backup-%RANDOM%"
mkdir "!BACKUP_DIR!" >nul 2>&1
if exist "%USERPROFILE%\.config\atlascli" xcopy /e /i /q /y "%USERPROFILE%\.config\atlascli" "!BACKUP_DIR!\.config-atlascli\" >nul 2>&1
if exist "%USERPROFILE%\.config\mongocli.toml" copy /y "%USERPROFILE%\.config\mongocli.toml" "!BACKUP_DIR!\" >nul 2>&1
if exist "%USERPROFILE%\.mongocli.toml" copy /y "%USERPROFILE%\.mongocli.toml" "!BACKUP_DIR!\" >nul 2>&1
if exist "%APPDATA%\atlascli" xcopy /e /i /q /y "%APPDATA%\atlascli" "!BACKUP_DIR!\appdata-atlascli\" >nul 2>&1
if exist "%LOCALAPPDATA%\atlascli" xcopy /e /i /q /y "%LOCALAPPDATA%\atlascli" "!BACKUP_DIR!\localappdata-atlascli\" >nul 2>&1
echo   - Backup folder: !BACKUP_DIR!

echo [Step 2 of 5] Trying to log you out of Atlas...
where atlas >nul 2>&1
if %ERRORLEVEL%==0 atlas auth logout --force >nul 2>&1
echo   - Done (or skipped if you were not logged in).

echo [Step 3 of 5] Removing the Atlas CLI program...
where winget >nul 2>&1
if %ERRORLEVEL%==0 goto :UNINST_WINGET
goto :UNINST_MSI

:UNINST_WINGET
winget uninstall --id MongoDB.MongoDBAtlasCLI --silent --accept-source-agreements --disable-interactivity
set "UN_RC=!ERRORLEVEL!"
echo   - winget uninstall exit code: !UN_RC!
if !UN_RC!==0 goto :REMOVED
goto :UNINST_MSI

:UNINST_MSI
echo   - Trying MSI uninstall via registry lookup...
set "PRODUCT_KEY="
for /f "tokens=*" %%k in ('reg query "HKLM\Software\Microsoft\Windows\CurrentVersion\Uninstall" /s /f "MongoDB Atlas CLI" 2^>nul ^| findstr /i "HKEY_LOCAL_MACHINE.*Uninstall\\{"') do set "PRODUCT_KEY=%%k"
if not defined PRODUCT_KEY goto :UNINST_NOT_FOUND
for %%k in ("!PRODUCT_KEY!") do set "PRODUCT_CODE=%%~nxk"
if not defined PRODUCT_CODE goto :UNINST_NOT_FOUND
echo   - Found product code: !PRODUCT_CODE!
msiexec /x "!PRODUCT_CODE!" /qn /norestart /l*v "%UNINST_LOG%"
set "UN_RC=!ERRORLEVEL!"
echo   - msiexec exit code: !UN_RC!
if !UN_RC!==0 goto :REMOVED
goto :UNINST_PARTIAL

:UNINST_NOT_FOUND
echo   - Atlas CLI is not listed in Programs and Features.
echo   - Maybe it was already uninstalled.
goto :CLEANUP

:REMOVED
echo   - Program removed.
goto :CLEANUP

:UNINST_PARTIAL
echo   - Could not remove with msiexec. Will still clean up settings.
goto :CLEANUP

:CLEANUP
echo [Step 4 of 5] Cleaning up settings and stray files...
rmdir /s /q "%USERPROFILE%\.config\atlascli" >nul 2>&1
del /f /q "%USERPROFILE%\.config\mongocli.toml" >nul 2>&1
del /f /q "%USERPROFILE%\.mongocli.toml" >nul 2>&1
rmdir /s /q "%APPDATA%\atlascli" >nul 2>&1
rmdir /s /q "%LOCALAPPDATA%\atlascli" >nul 2>&1
rmdir /s /q "%ProgramFiles%\MongoDB\MongoDB Atlas CLI" >nul 2>&1
del /f /q "%LOCALAPPDATA%\Microsoft\WinGet\Packages\MongoDB.MongoDBAtlasCLI_*\atlas.exe" >nul 2>&1
rmdir /s /q "%LOCALAPPDATA%\Microsoft\WinGet\Packages\MongoDB.MongoDBAtlasCLI_Microsoft.Winget.Source_8wekyb3d8bbwe" >nul 2>&1
echo   - Cleanup done.

echo [Step 5 of 5] Checking that Atlas CLI is gone...
where atlas >nul 2>&1
if %ERRORLEVEL%==0 goto :STILL_HERE
goto :ALL_GONE

:STILL_HERE
echo   - Atlas CLI is still on PATH for THIS window.
echo     Open a new Command Prompt and try   where atlas
goto :FINISH

:ALL_GONE
echo   - Atlas CLI is no longer available.
goto :FINISH

:FINISH
echo.
echo ============================================================
echo                UNINSTALL FINISHED
echo ============================================================
echo   Your settings backup: !BACKUP_DIR!
dir /b "!BACKUP_DIR!" 2>nul | findstr /r ".*" >nul 2>&1
if %ERRORLEVEL% NEQ 0 echo                          ^(backup folder is empty - no settings found to back up^)
echo   Uninstall log       : %UNINST_LOG%
echo ============================================================
start "" explorer "!BACKUP_DIR!"
echo [UNINSTALL] OK >> "%LAST_LOG%"
pause
exit /b 0

:CANCEL
echo Cancelled. Nothing was changed.
echo [UNINSTALL] cancelled >> "%LAST_LOG%"
pause
exit /b 0
