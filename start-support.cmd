@echo off
title Andrew Remote Support

REM Change this whenever you make a meaningful launcher update.
set "LAUNCHER_VERSION=2026-Dec-14"

REM Always download the latest version of this file from:
REM https://github.com/abyoga72/rustdesk-launcher/releases/latest/download/start-support.cmd

REM ============================================================
REM Display information
REM ============================================================

echo ============================================================
echo                   ANDREW REMOTE SUPPORT
echo                  Last updated: %LAUNCHER_VERSION%
echo ============================================================
echo.
echo Andrew Bartelt  ^|  281-236-9522  ^|  andrew@ABcomputerSolutions.com
echo.
echo.
echo This tool will:
echo   1. Verify the remote support password.
echo   2. Download the RustDesk configuration.
echo   3. Download the latest version of RustDesk.
echo   4. Start RustDesk so Andrew can connect to your computer.
echo.
echo After we are done working together, RustDesk will stay saved in:
echo   %LOCALAPPDATA%\AndrewRustDesk
echo and there will be an "Andrew RustDesk" shortcut on your desktop.
echo A file named "Uninstall Andrew RustDesk.txt" on your desktop
echo explains how to remove RustDesk completely.
echo.
echo Andrew cannot access your computer without your help.
echo As currently set up, RustDesk only runs when you start it.
echo It does not run in the background. However, if you choose
echo to install RustDesk from inside the program, it would run
echo all the time and could allow remote access whenever your
echo computer is on. Please do not install it unless Andrew asks.
echo.

REM ============================================================
REM Settings
REM ============================================================

set "RUSTDESK_CONFIG_DIR=%APPDATA%\RustDesk\config"
set "RUSTDESK_CONFIG_FILE=%RUSTDESK_CONFIG_DIR%\RustDesk2.toml"
set "RUSTDESK_DIR=%LOCALAPPDATA%\AndrewRustDesk"

REM ============================================================
REM Create RustDesk config and download folders if necessary
REM ============================================================

if not exist "%RUSTDESK_CONFIG_DIR%" (
    mkdir "%RUSTDESK_CONFIG_DIR%"
)

if not exist "%RUSTDESK_DIR%" (
    mkdir "%RUSTDESK_DIR%"
)

REM ============================================================
REM Verify password and retrieve RustDesk configuration
REM ============================================================

echo ------------------------------------------------------------
echo STEP 1 OF 3 - VERIFY SUPPORT ACCESS
echo ------------------------------------------------------------
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$secure = Read-Host 'Support password' -AsSecureString;" ^
  "$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure);" ^
  "try { $password = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr) } finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) };" ^
  "$os = Get-CimInstance Win32_OperatingSystem;" ^
  "$body = @{" ^
  "  password = $password;" ^
  "  computerName = $env:COMPUTERNAME;" ^
  "  userName = $env:USERNAME;" ^
  "  windowsEdition = $os.Caption;" ^
  "  windowsVersion = $os.Version;" ^
  "  windowsBuild = $os.BuildNumber;" ^
  "  architecture = $env:PROCESSOR_ARCHITECTURE;" ^
  "  clientTime = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss zzz');" ^
  "  launcherVersion = '%LAUNCHER_VERSION%'" ^
  "};" ^
  "try {" ^
  "  $response = Invoke-WebRequest -Uri 'https://script.google.com/macros/s/AKfycbycPdK0dV_MmDHbNuFaZctWjruPNO1ir9Wr7g7lNROORWI0zxYGIRGGyVtlGWpxl2nz/exec' -Method POST -Body $body -UseBasicParsing;" ^
  "  if ($response.Content.Trim() -eq 'ACCESS DENIED') { exit 2 };" ^
  "  [IO.File]::WriteAllText($env:RUSTDESK_CONFIG_FILE, $response.Content, [Text.UTF8Encoding]::new($false));" ^
  "} catch {" ^
  "  Write-Host '';" ^
  "  Write-Host 'Unable to retrieve the RustDesk configuration.';" ^
  "  Write-Host $_.Exception.Message;" ^
  "  exit 1" ^
  "}"

if errorlevel 2 (
    echo.
    echo ACCESS DENIED - Incorrect support password.
    echo.
    pause
    exit /b 1
)

if errorlevel 1 (
    echo.
    echo ERROR - Could not retrieve the support configuration.
    echo.
    pause
    exit /b 1
)

if not exist "%RUSTDESK_CONFIG_FILE%" (
    echo.
    echo ERROR - RustDesk configuration was not created.
    echo.
    pause
    exit /b 1
)

echo Access verified.
echo.

REM ============================================================
REM Find the latest RustDesk Windows x86-64 release on GitHub
REM ============================================================

echo ------------------------------------------------------------
echo STEP 2 OF 3 - DOWNLOAD RUSTDESK
echo ------------------------------------------------------------
echo.

echo Checking for the latest version of RustDesk...

set "RUSTDESK_NAME="
set "RUSTDESK_URL="

for /f "usebackq tokens=1,* delims=|" %%A in (`powershell -NoProfile -Command ^
  "$r = Invoke-RestMethod 'https://api.github.com/repos/rustdesk/rustdesk/releases/latest';" ^
  "$a = $r.assets | Where-Object { $_.name -match '^rustdesk-.*-x86_64\.exe$' } | Select-Object -First 1;" ^
  "if (-not $a) { exit 1 };" ^
  "Write-Output ($a.name + '|' + $a.browser_download_url)"`) do (
    set "RUSTDESK_NAME=%%A"
    set "RUSTDESK_URL=%%B"
)

if not defined RUSTDESK_NAME (
    echo.
    echo ERROR - Could not determine the latest RustDesk filename.
    echo.
    pause
    exit /b 1
)

if not defined RUSTDESK_URL (
    echo.
    echo ERROR - Could not determine the RustDesk download address.
    echo.
    pause
    exit /b 1
)

set "RUSTDESK_EXE=%RUSTDESK_DIR%\%RUSTDESK_NAME%"

REM ============================================================
REM Download RustDesk using curl.exe
REM
REM Downloads to a .part file first, so an interrupted download
REM never leaves a broken RustDesk file behind.
REM
REM If the latest version is already in the download folder, the
REM download is skipped. (Only complete downloads are ever saved
REM under the real name, so an existing file is a good copy.)
REM ============================================================

echo Version: %RUSTDESK_NAME%

if exist "%RUSTDESK_EXE%" (
    echo The latest version is already on this computer. Skipping download.
    echo.
    goto :rustdesk_ready
)

echo Downloading...

curl.exe -L --fail --silent --show-error --ssl-revoke-best-effort --output "%RUSTDESK_EXE%.part" "%RUSTDESK_URL%"

if errorlevel 1 (
    del /q "%RUSTDESK_EXE%.part" >nul 2>&1
    echo.
    echo ERROR - RustDesk could not be downloaded.
    echo.
    pause
    exit /b 1
)

REM If this same version of RustDesk is already open, Windows will
REM not let us replace it. In that case keep using the existing copy.
move /y "%RUSTDESK_EXE%.part" "%RUSTDESK_EXE%" >nul 2>&1

if errorlevel 1 (
    del /q "%RUSTDESK_EXE%.part" >nul 2>&1
    echo Note: RustDesk is already open. Using the existing copy.
)

if not exist "%RUSTDESK_EXE%" (
    echo.
    echo ERROR - Downloaded RustDesk file was not found.
    echo.
    pause
    exit /b 1
)

echo Download complete.
echo.

:rustdesk_ready

REM ============================================================
REM Remove older RustDesk versions from the download folder
REM (a copy that is still open is skipped and removed next time)
REM ============================================================

for %%F in ("%RUSTDESK_DIR%\rustdesk-*.exe") do (
    if /i not "%%~nxF"=="%RUSTDESK_NAME%" del /q "%%F" >nul 2>&1
)

REM ============================================================
REM Create or update the "Andrew RustDesk" desktop shortcut
REM
REM The shortcut always has the same name, so each run replaces
REM it and points it at the newest RustDesk. There is never more
REM than one. Paths are read from environment variables so names
REM with apostrophes (such as O'Brien) do not break PowerShell.
REM ============================================================

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$desktop = [Environment]::GetFolderPath('Desktop');" ^
  "$s = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $desktop 'Andrew RustDesk.lnk'));" ^
  "$s.TargetPath = $env:RUSTDESK_EXE;" ^
  "$s.WorkingDirectory = $env:RUSTDESK_DIR;" ^
  "$s.Description = 'RustDesk remote support with Andrew';" ^
  "$s.Save()" >nul 2>&1

if errorlevel 1 (
    echo Note: The desktop shortcut could not be created.
    echo.
)

REM ============================================================
REM Write "Uninstall Andrew RustDesk.txt" to the desktop
REM
REM Explains how to remove RustDesk completely. Rewritten on
REM every run so it always shows this computer's real folders.
REM The desktop is looked up the same way as for the shortcut,
REM so a desktop moved to OneDrive is handled too.
REM ============================================================

set "DESKTOP_DIR="
for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"`) do set "DESKTOP_DIR=%%D"

if defined DESKTOP_DIR (
    call :write_uninstall_notes > "%DESKTOP_DIR%\Uninstall Andrew RustDesk.txt" 2>nul
)

REM ============================================================
REM Start RustDesk
REM ============================================================

echo ------------------------------------------------------------
echo STEP 3 OF 3 - START RUSTDESK
echo ------------------------------------------------------------
echo.

echo Starting RustDesk...
start "" "%RUSTDESK_EXE%"

echo.
echo ============================================================
echo                     READY FOR SUPPORT
echo ============================================================
echo.
echo Please tell Andrew:
echo.
echo   1. Your RustDesk ID
echo   2. Your one-time password
echo.

pause

goto :eof

REM ============================================================
REM Text of "Uninstall Andrew RustDesk.txt"
REM
REM Delayed expansion (!VAR!) keeps folder names containing
REM characters such as & or ) from breaking the echo lines.
REM Do not use exclamation marks in this text.
REM ============================================================

:write_uninstall_notes
setlocal EnableDelayedExpansion
set "PARENT_LOCAL=%LOCALAPPDATA%"
set "PARENT_ROAMING=%APPDATA%"
echo HOW TO REMOVE ANDREW REMOTE SUPPORT (RUSTDESK)
echo ==============================================
echo.
echo RustDesk was not installed on this computer. It is a single
echo program file that only runs when you start it. However, if
echo RustDesk was later installed from inside the program, it would
echo run all the time and could allow remote access whenever your
echo computer is on. See the note at the end of this file.
echo.
echo To remove it completely, follow these steps.
echo.
echo To open a folder listed below: copy the folder name, paste it
echo into the address bar at the top of File Explorer, and press Enter.
echo.
echo 1. Close the RustDesk window if it is open.
echo.
echo 2. Open this folder and delete the "AndrewRustDesk" folder
echo    inside it (this is the RustDesk program):
echo.
echo      !PARENT_LOCAL!
echo.
echo 3. Open this folder and delete the "RustDesk" folder inside it
echo    (these are the RustDesk settings and logs):
echo.
echo      !PARENT_ROAMING!
echo.
echo 4. Delete these from your desktop:
echo      - the "Andrew RustDesk" shortcut
echo      - this file, "Uninstall Andrew RustDesk.txt"
echo.
echo 5. Delete "start-support.cmd" from your Downloads folder, or
echo    wherever you saved it.
echo.
echo 6. Empty the Recycle Bin.
echo.
echo If "RustDesk" also appears in your list of installed apps
echo (Windows Settings, Apps), uninstall it there as well.
echo.
echo Questions? Andrew Bartelt  ^|  281-236-9522  ^|  andrew@ABcomputerSolutions.com
endlocal
goto :eof
