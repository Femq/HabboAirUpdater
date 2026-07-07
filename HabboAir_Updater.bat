@echo off
setlocal EnableDelayedExpansion
title HabboAirPlus Console
color 0F

:: =========================================================
:: Settings
:: =========================================================
set "CONFIG_FILE=habboair_config.txt"
set "DEFAULT_DOWNLOAD_URL=https://raw.githubusercontent.com/LilithRainbows/HabboAirPlus/main/HabboAir.swf"
set "API_URL=https://api.github.com/repos/LilithRainbows/HabboAirPlus/commits?path=HabboAir.swf&per_page=1"
set "LOCAL_TEMP=HabboAir_new.swf"
set "TARGET_FILE=HabboAir.swf"
set "BACKUP_FILE=HabboAir.swf.bak"

:: =========================================================
:: ANSI colors
:: =========================================================
for /f "delims=" %%E in ('echo prompt $E^| cmd') do set "ESC=%%E"

set "C_RESET=%ESC%[0m"
set "C_TITLE=%ESC%[96m"
set "C_OK=%ESC%[92m"
set "C_WARN=%ESC%[93m"
set "C_ERR=%ESC%[91m"
set "C_INFO=%ESC%[97m"
set "C_DIM=%ESC%[90m"
set "C_MENU=%ESC%[94m"

:: =========================================================
:: Startup
:: =========================================================
call :LoadConfig
call :EnsureConfigDefaults

if not defined TARGET_DIR (
    call :DetectDefaultHabboDir
    if defined DETECTED_DIR (
        set "TARGET_DIR=%DETECTED_DIR%"
        call :SaveConfig
    )
)

goto :MainMenu

:: =========================================================
:: Main Menu
:: =========================================================
:MainMenu
cls
call :DetectDefaultHabboDir
call :PrintTitle
echo.
call :PrintDim "Current install location:"
if defined TARGET_DIR (
    call :PrintPath "  %TARGET_DIR%"
) else (
    call :PrintWarn "  Not set"
)

echo.
call :PrintDim "Detected default location:"
if defined DETECTED_DIR (
    call :PrintPath "  %DETECTED_DIR%"
) else (
    call :PrintWarn "  Could not auto-detect"
)

echo.
call :PrintDim "Last saved commit SHA:"
if defined LAST_COMMIT_SHA (
    call :PrintInfo "  %LAST_COMMIT_SHA%"
) else (
    call :PrintWarn "  None"
)

if "%BACKUP_AVAILABLE%"=="1" (
    echo.
    call :PrintDim "Backup status:"
    call :PrintOK "  Backup available"
)

echo.
call :PrintMenu "  [1] Update HabboAir"
call :PrintMenu "  [2] Reinstall HabboAir (force update)"
call :PrintMenu "  [3] Change install location"
call :PrintMenu "  [4] Use detected default location"
call :PrintMenu "  [5] Show config"
call :PrintMenu "  [6] Exit"
echo.
call :PrintDim "Tip: Press D for debug tools"
echo.

choice /c 123456D /n /m "Choose [1-6 or D]: "
if errorlevel 7 goto :DebugMenu
if errorlevel 6 goto :End
if errorlevel 5 goto :ShowConfig
if errorlevel 4 goto :UseDefaultLocation
if errorlevel 3 goto :ChangeLocationMenu
if errorlevel 2 goto :RunReinstall
if errorlevel 1 goto :RunUpdate
goto :MainMenu

:: =========================================================
:: Update
:: =========================================================
:RunUpdate
cls
call :PrintTitle
echo.

if not defined TARGET_DIR (
    call :PrintErr "No install location set."
    pause
    goto :MainMenu
)

set "TARGET_PATH=%TARGET_DIR%\%TARGET_FILE%"
set "BACKUP_PATH=%TARGET_DIR%\%BACKUP_FILE%"

call :PrintDim "Update target:"
call :PrintPath "  %TARGET_PATH%"
echo.

where curl >nul 2>nul
if errorlevel 1 (
    call :PrintErr "curl was not found on this system."
    pause
    goto :MainMenu
)

call :PrintInfo "Checking GitHub for updates..."
curl -s "%API_URL%" > temp_commit.json

if not exist temp_commit.json (
    call :PrintErr "Failed to contact GitHub API."
    pause
    goto :MainMenu
)

set "REMOTE_SHA="
for /f "tokens=2 delims=:" %%A in ('findstr /c:"\"sha\"" temp_commit.json') do (
    if not defined REMOTE_SHA (
        set "REMOTE_SHA=%%A"
    )
)

if not defined REMOTE_SHA (
    call :PrintErr "Could not read latest commit SHA."
    del temp_commit.json 2>nul
    pause
    goto :MainMenu
)

set "REMOTE_SHA=%REMOTE_SHA: =%"
set "REMOTE_SHA=%REMOTE_SHA:,=%"
set "REMOTE_SHA=%REMOTE_SHA:"=%"

call :PrintDim "Latest remote commit:"
call :PrintInfo "  %REMOTE_SHA%"
echo.

if /i "%REMOTE_SHA%"=="%LAST_COMMIT_SHA%" (
    call :PrintOK "You already have the latest version."
    del temp_commit.json 2>nul
    pause
    goto :MainMenu
)

call :PrintWarn "New version found. Downloading..."
curl -L -o "%LOCAL_TEMP%" "%DOWNLOAD_URL%"

if not exist "%LOCAL_TEMP%" (
    call :PrintErr "Download failed."
    del temp_commit.json 2>nul
    pause
    goto :MainMenu
)

if not exist "%TARGET_DIR%" (
    call :PrintWarn "Target folder does not exist. Creating it now..."
    mkdir "%TARGET_DIR%" 2>nul
)

if exist "%TARGET_PATH%" (
    call :PrintWarn "Backing up current HabboAir.swf..."
    copy /Y "%TARGET_PATH%" "%BACKUP_PATH%" >nul

    if errorlevel 1 (
        call :PrintErr "Failed to create backup."
        del temp_commit.json 2>nul
        pause
        goto :MainMenu
    )

    set "BACKUP_AVAILABLE=1"
    set "BACKUP_PATH=%BACKUP_PATH%"
    set "BACKUP_LAST_COMMIT_SHA=%LAST_COMMIT_SHA%"
)

move /Y "%LOCAL_TEMP%" "%TARGET_PATH%" >nul

if errorlevel 1 (
    call :PrintErr "Failed to move file into target location."
    del temp_commit.json 2>nul
    pause
    goto :MainMenu
)

set "LAST_COMMIT_SHA=%REMOTE_SHA%"
call :SaveConfig

echo.
call :PrintOK "Success! HabboAir.swf has been updated."
call :PrintDim "Saved commit SHA:"
call :PrintInfo "  %LAST_COMMIT_SHA%"

del temp_commit.json 2>nul
echo.
pause
goto :MainMenu

:: =========================================================
:: Reinstall (force update)
:: =========================================================
:RunReinstall
cls
call :PrintTitle
echo.

if not defined TARGET_DIR (
    call :PrintErr "No install location set."
    pause
    goto :MainMenu
)

set "TARGET_PATH=%TARGET_DIR%\%TARGET_FILE%"
set "BACKUP_PATH=%TARGET_DIR%\%BACKUP_FILE%"

call :PrintDim "Reinstall target:"
call :PrintPath "  %TARGET_PATH%"
echo.

where curl >nul 2>nul
if errorlevel 1 (
    call :PrintErr "curl was not found on this system."
    pause
    goto :MainMenu
)

call :PrintWarn "Reinstalling: ignoring saved commit SHA and downloading latest SWF..."
call :PrintInfo "Checking GitHub for latest commit..."
curl -s "%API_URL%" > temp_commit.json

if not exist temp_commit.json (
    call :PrintErr "Failed to contact GitHub API."
    pause
    goto :MainMenu
)

set "REMOTE_SHA="
for /f "tokens=2 delims=:" %%A in ('findstr /c:"\"sha\"" temp_commit.json') do (
    if not defined REMOTE_SHA (
        set "REMOTE_SHA=%%A"
    )
)

if not defined REMOTE_SHA (
    call :PrintErr "Could not read latest commit SHA."
    del temp_commit.json 2>nul
    pause
    goto :MainMenu
)

set "REMOTE_SHA=%REMOTE_SHA: =%"
set "REMOTE_SHA=%REMOTE_SHA:,=%"
set "REMOTE_SHA=%REMOTE_SHA:"=%"

call :PrintDim "Latest remote commit:"
call :PrintInfo "  %REMOTE_SHA%"
echo.

call :PrintWarn "Downloading SWF..."
curl -L -o "%LOCAL_TEMP%" "%DOWNLOAD_URL%"

if not exist "%LOCAL_TEMP%" (
    call :PrintErr "Download failed."
    del temp_commit.json 2>nul
    pause
    goto :MainMenu
)

if not exist "%TARGET_DIR%" (
    call :PrintWarn "Target folder does not exist. Creating it now..."
    mkdir "%TARGET_DIR%" 2>nul
)

if exist "%TARGET_PATH%" (
    call :PrintWarn "Backing up current HabboAir.swf..."
    copy /Y "%TARGET_PATH%" "%BACKUP_PATH%" >nul

    if errorlevel 1 (
        call :PrintErr "Failed to create backup."
        del temp_commit.json 2>nul
        pause
        goto :MainMenu
    )

    set "BACKUP_AVAILABLE=1"
    set "BACKUP_PATH=%BACKUP_PATH%"
    set "BACKUP_LAST_COMMIT_SHA=%LAST_COMMIT_SHA%"
)

move /Y "%LOCAL_TEMP%" "%TARGET_PATH%" >nul

if errorlevel 1 (
    call :PrintErr "Failed to move file into target location."
    del temp_commit.json 2>nul
    pause
    goto :MainMenu
)

set "LAST_COMMIT_SHA=%REMOTE_SHA%"
call :SaveConfig

echo.
call :PrintOK "Reinstall complete! HabboAir.swf has been replaced."
call :PrintDim "Saved commit SHA:"
call :PrintInfo "  %LAST_COMMIT_SHA%"

del temp_commit.json 2>nul
echo.
pause
goto :MainMenu

:: =========================================================
:: Debug Menu
:: =========================================================
:DebugMenu
cls
call :PrintTitle
echo.
call :PrintInfo "Debug Tools"
echo.
if "%BACKUP_AVAILABLE%"=="1" (
    call :PrintOK "Backup is available"
    call :PrintPath "  %BACKUP_PATH%"
) else (
    call :PrintWarn "No backup available"
)

echo.
call :PrintMenu "  [1] Restore backup"
call :PrintMenu "  [2] Clear backup info"
call :PrintMenu "  [3] Back"
echo.

choice /c 123 /n /m "Choose [1-3]: "
if errorlevel 3 goto :MainMenu
if errorlevel 2 goto :ClearBackupInfo
if errorlevel 1 goto :RestoreBackup
goto :MainMenu

:: =========================================================
:: Restore Backup
:: =========================================================
:RestoreBackup
cls
call :PrintTitle
echo.

if not "%BACKUP_AVAILABLE%"=="1" (
    call :PrintErr "No backup is available."
    pause
    goto :DebugMenu
)

if not exist "%BACKUP_PATH%" (
    call :PrintErr "Backup file does not exist."
    set "BACKUP_AVAILABLE=0"
    set "BACKUP_PATH="
    set "BACKUP_LAST_COMMIT_SHA="
    call :SaveConfig
    pause
    goto :DebugMenu
)

if not defined TARGET_DIR (
    call :PrintErr "No install location set."
    pause
    goto :DebugMenu
)

set "TARGET_PATH=%TARGET_DIR%\%TARGET_FILE%"

call :PrintWarn "Restoring backup..."
copy /Y "%BACKUP_PATH%" "%TARGET_PATH%" >nul

if errorlevel 1 (
    call :PrintErr "Failed to restore backup."
    pause
    goto :DebugMenu
)

set "LAST_COMMIT_SHA=%BACKUP_LAST_COMMIT_SHA%"
call :SaveConfig

echo.
call :PrintOK "Backup restored successfully."
if defined LAST_COMMIT_SHA (
    call :PrintDim "Commit SHA restored to:"
    call :PrintInfo "  %LAST_COMMIT_SHA%"
)
echo.
pause
goto :DebugMenu

:: =========================================================
:: Clear Backup Info
:: =========================================================
:ClearBackupInfo
set "BACKUP_AVAILABLE=0"
set "BACKUP_PATH="
set "BACKUP_LAST_COMMIT_SHA="
call :SaveConfig
echo.
call :PrintOK "Backup info cleared."
pause
goto :DebugMenu

:: =========================================================
:: Change Location Menu
:: =========================================================
:ChangeLocationMenu
cls
call :DetectDefaultHabboDir
call :PrintTitle
echo.
call :PrintInfo "Change Install Location"
echo.
call :PrintDim "Current location:"
if defined TARGET_DIR (
    call :PrintPath "  %TARGET_DIR%"
) else (
    call :PrintWarn "  Not set"
)

echo.
call :PrintDim "Detected default:"
if defined DETECTED_DIR (
    call :PrintPath "  %DETECTED_DIR%"
) else (
    call :PrintWarn "  Could not auto-detect"
)

echo.
call :PrintMenu "  [1] Use detected default"
call :PrintMenu "  [2] Enter custom path"
call :PrintMenu "  [3] Back"
echo.

choice /c 123 /n /m "Choose [1-3]: "
if errorlevel 3 goto :MainMenu
if errorlevel 2 goto :SetCustomLocation
if errorlevel 1 goto :UseDefaultLocation
goto :MainMenu

:: =========================================================
:: Set default location
:: =========================================================
:UseDefaultLocation
call :DetectDefaultHabboDir

if not defined DETECTED_DIR (
    echo.
    call :PrintErr "Could not detect the default Habbo install folder."
    pause
    goto :MainMenu
)

set "TARGET_DIR=%DETECTED_DIR%"
call :SaveConfig

echo.
call :PrintOK "Install location set to detected default."
call :PrintPath "  %TARGET_DIR%"
echo.
pause
goto :MainMenu

:: =========================================================
:: Set custom location
:: =========================================================
:SetCustomLocation
cls
call :DetectDefaultHabboDir
call :PrintTitle
echo.
call :PrintInfo "Enter Custom Install Location"
echo.

if defined DETECTED_DIR (
    call :PrintDim "Press Enter to use the detected default:"
    call :PrintPath "  %DETECTED_DIR%"
    echo.
    set "NEW_TARGET=%DETECTED_DIR%"
    set /p "NEW_TARGET=Custom path [%NEW_TARGET%]: "
) else (
    set "NEW_TARGET="
    set /p "NEW_TARGET=Enter custom path: "
)

if not defined NEW_TARGET (
    echo.
    call :PrintWarn "No path entered."
    pause
    goto :ChangeLocationMenu
)

set "TARGET_DIR=%NEW_TARGET%"
call :SaveConfig

echo.
call :PrintOK "Install location saved."
call :PrintPath "  %TARGET_DIR%"
echo.
pause
goto :MainMenu

:: =========================================================
:: Show Config
:: =========================================================
:ShowConfig
cls
call :PrintTitle
echo.
call :PrintInfo "Current Config"
echo.
call :PrintDim "CONFIG_FILE"
call :PrintInfo "  %CONFIG_FILE%"
echo.
call :PrintDim "TARGET_DIR"
if defined TARGET_DIR (
    call :PrintPath "  %TARGET_DIR%"
) else (
    call :PrintWarn "  Not set"
)
echo.
call :PrintDim "TARGET_FILE"
call :PrintInfo "  %TARGET_FILE%"
echo.
call :PrintDim "DOWNLOAD_URL"
call :PrintInfo "  %DOWNLOAD_URL%"
echo.
call :PrintDim "LAST_COMMIT_SHA"
if defined LAST_COMMIT_SHA (
    call :PrintInfo "  %LAST_COMMIT_SHA%"
) else (
    call :PrintWarn "  None"
)
echo.
pause
goto :MainMenu

:: =========================================================
:: Detect default Habbo folder
:: =========================================================
:DetectDefaultHabboDir
set "DETECTED_DIR="
set "AIR_BASE=%APPDATA%\Habbo Launcher\downloads\air"

if not exist "%AIR_BASE%" goto :eof

set /a HIGHEST=-1
for /d %%D in ("%AIR_BASE%\*") do (
    set "FOLDER_NAME=%%~nxD"
    echo(!FOLDER_NAME!| findstr /r "^[0-9][0-9]*$" >nul
    if not errorlevel 1 (
        if !FOLDER_NAME! GTR !HIGHEST! (
            set /a HIGHEST=!FOLDER_NAME!
            set "DETECTED_DIR=%%~fD"
        )
    )
)
goto :eof

:: =========================================================
:: Path display spoofing
:: =========================================================
:GetDisplayPath
set "DISPLAY_PATH=%~1"
if "%SPOOF_USER_IN_CONSOLE%"=="1" (
    set "DISPLAY_PATH=!DISPLAY_PATH:\Users\%USERNAME%\=\Users\user\!"
)
goto :eof

:: =========================================================
:: Config
:: =========================================================
:LoadConfig
if not exist "%CONFIG_FILE%" (
    (
        echo TARGET_DIR=
        echo LAST_COMMIT_SHA=
        echo DOWNLOAD_URL=%DEFAULT_DOWNLOAD_URL%
        echo SPOOF_USER_IN_CONSOLE=0
        echo BACKUP_AVAILABLE=0
        echo BACKUP_PATH=
        echo BACKUP_LAST_COMMIT_SHA=
    )> "%CONFIG_FILE%"
)

for /f "usebackq tokens=1,* delims==" %%A in ("%CONFIG_FILE%") do (
    set "%%A=%%B"
)
goto :eof

:EnsureConfigDefaults
set "CONFIG_UPDATED=0"

if not defined TARGET_DIR (
    set "TARGET_DIR="
    set "CONFIG_UPDATED=1"
)

if not defined LAST_COMMIT_SHA (
    set "LAST_COMMIT_SHA="
    set "CONFIG_UPDATED=1"
)

if not defined DOWNLOAD_URL (
    set "DOWNLOAD_URL=%DEFAULT_DOWNLOAD_URL%"
    set "CONFIG_UPDATED=1"
)

if "%DOWNLOAD_URL%"=="" (
    set "DOWNLOAD_URL=%DEFAULT_DOWNLOAD_URL%"
    set "CONFIG_UPDATED=1"
)

echo(%DOWNLOAD_URL%| findstr /b /i /c:"http://" /c:"https://" >nul
if errorlevel 1 (
    set "DOWNLOAD_URL=%DEFAULT_DOWNLOAD_URL%"
    set "CONFIG_UPDATED=1"
)

if not defined SPOOF_USER_IN_CONSOLE (
    set "SPOOF_USER_IN_CONSOLE=0"
    set "CONFIG_UPDATED=1"
)

if /I not "%SPOOF_USER_IN_CONSOLE%"=="1" (
    set "SPOOF_USER_IN_CONSOLE=0"
    set "CONFIG_UPDATED=1"
)

if not defined BACKUP_AVAILABLE (
    set "BACKUP_AVAILABLE=0"
    set "CONFIG_UPDATED=1"
)

if /I not "%BACKUP_AVAILABLE%"=="1" (
    set "BACKUP_AVAILABLE=0"
    set "CONFIG_UPDATED=1"
)

if not defined BACKUP_PATH (
    set "BACKUP_PATH="
    set "CONFIG_UPDATED=1"
)

if not defined BACKUP_LAST_COMMIT_SHA (
    set "BACKUP_LAST_COMMIT_SHA="
    set "CONFIG_UPDATED=1"
)

if "%CONFIG_UPDATED%"=="1" (
    call :SaveConfig
)
goto :eof

:SaveConfig
(
    echo TARGET_DIR=%TARGET_DIR%
    echo LAST_COMMIT_SHA=%LAST_COMMIT_SHA%
    echo DOWNLOAD_URL=%DOWNLOAD_URL%
    echo SPOOF_USER_IN_CONSOLE=%SPOOF_USER_IN_CONSOLE%
    echo BACKUP_AVAILABLE=%BACKUP_AVAILABLE%
    echo BACKUP_PATH=%BACKUP_PATH%
    echo BACKUP_LAST_COMMIT_SHA=%BACKUP_LAST_COMMIT_SHA%
) > "%CONFIG_FILE%"
goto :eof

:: =========================================================
:: Print Helpers
:: =========================================================
:PrintTitle
echo %C_TITLE%==================================================%C_RESET%
echo %C_TITLE%                HabboAirPlus Console              %C_RESET%
echo %C_TITLE%==================================================%C_RESET%
goto :eof

:PrintOK
echo %C_OK%[OK]%C_RESET% %~1
goto :eof

:PrintWarn
echo %C_WARN%[! ]%C_RESET% %~1
goto :eof

:PrintErr
echo %C_ERR%[X ]%C_RESET% %~1
goto :eof

:PrintInfo
echo %C_INFO%%~1%C_RESET%
goto :eof

:PrintDim
echo %C_DIM%%~1%C_RESET%
goto :eof

:PrintMenu
echo %C_MENU%%~1%C_RESET%
goto :eof

:PrintPath
call :GetDisplayPath "%~1"
echo %C_INFO%%DISPLAY_PATH%%C_RESET%
goto :eof

:: =========================================================
:: Exit
:: =========================================================
:End
cls
call :PrintTitle
echo.
call :PrintOK "Goodbye."
echo.
exit
