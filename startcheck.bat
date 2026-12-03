@echo off
setlocal enabledelayedexpansion

echo [*] Checking required components...
echo.

set JAVA_FOUND=0
set PYTHON_FOUND=0
set "FOUND_JAVA_HOME="
set "FOUND_JAVA_VERSION="
set "ROOT_DIR=%~dp0"
set "DOWNLOAD_DIR=%~dp0download+"
set "JDK_INSTALL_DIR=%LOCALAPPDATA%\Programs\Java\jdk-21"

REM Check JDK (requires full JDK 21-23 with javac.exe and java.exe)
echo [*] Checking JDK 21...
call :find_jdk
if !JAVA_FOUND! equ 1 (
    echo [OK] JDK found: version !FOUND_JAVA_VERSION! ^(!FOUND_JAVA_HOME!^)
) else (
    echo [X] JDK 21 ^(with javac.exe^) not found
)

REM Check Python
echo [*] Checking Python 3.x...
python --version >nul 2>&1
if %ERRORLEVEL% equ 0 (
    for /f "tokens=2" %%i in ('python --version 2^>^&1') do (
        set "PYTHON_VERSION=%%i"
        set "PYTHON_VERSION=!PYTHON_VERSION:"=!"
        for /f "tokens=1 delims=." %%a in ("!PYTHON_VERSION!") do (
            set "PYTHON_MAJOR=%%a"
        )
        if !PYTHON_MAJOR! equ 3 (
            set PYTHON_FOUND=1
            echo [OK] Python found: version !PYTHON_VERSION!
        )
    )
)

if !PYTHON_FOUND! equ 0 (
    echo [X] Python 3.x not found in system PATH
)

echo.
echo ===============================================
echo [*] Initial check result:
echo    JDK 21: %JAVA_FOUND%
echo    Python 3.x: %PYTHON_FOUND%
echo ===============================================
echo.

REM Download and install missing components
if !JAVA_FOUND! equ 0 (
    call :download_jdk
    if errorlevel 1 (
        echo [X] Critical error: Failed to install JDK 21.
        pause
        exit /b 1
    )
    call :find_jdk
)
if !PYTHON_FOUND! equ 0 call :download_python

if !JAVA_FOUND! equ 0 (
    echo [X] Critical error: JDK 21 ^(javac.exe^) not confirmed after install.
    pause
    exit /b 1
)

echo.
echo [*] Configuring environment...

set "JAVA_HOME=!FOUND_JAVA_HOME!"
set "PATH=!JAVA_HOME!\bin;%PATH%;C:\Program Files\Python312\;C:\Program Files\Python312\Scripts\;%USERPROFILE%\AppData\Local\Programs\Python\Python312\;%USERPROFILE%\AppData\Local\Programs\Python\Python312\Scripts\"

echo [*] JAVA_HOME set to: !JAVA_HOME!
echo [*] PATH updated

REM Find working python.exe
set "FINAL_PYTHON="

if exist ".venv\Scripts\python.exe" (
    set "FINAL_PYTHON=.venv\Scripts\python.exe"
    echo [OK] Using virtual environment .venv
) else (
    python --version >nul 2>&1
    if !ERRORLEVEL! equ 0 (
        set "FINAL_PYTHON=python"
        echo [OK] Using system Python from PATH
    ) else if exist "C:\Program Files\Python312\python.exe" (
        set "FINAL_PYTHON=C:\Program Files\Python312\python.exe"
        echo [OK] Found Python in Program Files
    ) else if exist "%USERPROFILE%\AppData\Local\Programs\Python\Python312\python.exe" (
        set "FINAL_PYTHON=%USERPROFILE%\AppData\Local\Programs\Python\Python312\python.exe"
        echo [OK] Found Python in AppData Local
    )
)

if "%FINAL_PYTHON%"=="" (
    echo [X] Critical error: Could not find Python installation.
    echo     Please run the installer from download+ folder manually.
    pause
    exit /b 1
)

echo.
echo [*] Checking and installing Python libraries...
echo     (Please wait, this may take a minute)...
echo.

"%FINAL_PYTHON%" -c "import PyQt5" >nul 2>&1
if errorlevel 1 (
    echo [*] Installing PyQt5...
    "%FINAL_PYTHON%" -m pip install PyQt5 --quiet
    if errorlevel 1 (echo [X] Failed to install PyQt5) else (echo [OK] PyQt5 installed)
) else (
    echo [OK] PyQt5 already installed.
)

"%FINAL_PYTHON%" -c "import minecraft_launcher_lib" >nul 2>&1
if errorlevel 1 (
    echo [*] Installing minecraft_launcher_lib...
    "%FINAL_PYTHON%" -m pip install minecraft-launcher-lib --quiet
    if errorlevel 1 (echo [X] Failed to install minecraft_launcher_lib) else (echo [OK] minecraft_launcher_lib installed)
) else (
    echo [OK] minecraft_launcher_lib already installed.
)

"%FINAL_PYTHON%" -c "import random_username" >nul 2>&1
if errorlevel 1 (
    echo [*] Installing random_username...
    "%FINAL_PYTHON%" -m pip install random-username --quiet
    if errorlevel 1 (echo [X] Failed to install random_username) else (echo [OK] random_username installed)
) else (
    echo [OK] random_username already installed.
)

echo.
echo [*] Searching and launching launcher...
cd /d "%~dp0"
if exist qt_version.py (
    echo [OK] Found qt_version.py. Starting app...
    echo.
    if "%FINAL_PYTHON%"=="python" (
        if exist .venv\Scripts\pythonw.exe (
            call .venv\Scripts\pythonw.exe qt_version.py
        ) else (
            call python qt_version.py
        )
    ) else (
        call "%FINAL_PYTHON%" qt_version.py
    )
    exit /b 0
) else (
    echo [X] Error: qt_version.py not found in %CD%
    pause
    exit /b 1
)

exit /b 0

:find_jdk
set JAVA_FOUND=0
set "FOUND_JAVA_HOME="
set "FOUND_JAVA_VERSION="
for /f "tokens=1,2 delims=*" %%a in ('powershell -NoProfile -ExecutionPolicy Bypass -EncodedCommand JABjAGEAbgBkAHMAIAA9ACAATgBlAHcALQBPAGIAagBlAGMAdAAgAFMAeQBzAHQAZQBtAC4AQwBvAGwAbABlAGMAdABpAG8AbgBzAC4ARwBlAG4AZQByAGkAYwAuAEwAaQBzAHQAWwBzAHQAcgBpAG4AZwBdAAoAaQBmACAAKAAkAGUAbgB2ADoASgBBAFYAQQBfAEgATwBNAEUAKQAgAHsAIAAkAGMAYQBuAGQAcwAuAEEAZABkACgAJABlAG4AdgA6AEoAQQBWAEEAXwBIAE8ATQBFAC4AVAByAGkAbQBFAG4AZAAoACcAXAAnACkAKQAgAH0ACgAkAGMAbQBkACAAPQAgAEcAZQB0AC0AQwBvAG0AbQBhAG4AZAAgAGoAYQB2AGEAYwAuAGUAeABlACAALQBFAHIAcgBvAHIAQQBjAHQAaQBvAG4AIABTAGkAbABlAG4AdABsAHkAQwBvAG4AdABpAG4AdQBlAAoAaQBmACAAKAAkAGMAbQBkACkAIAB7ACAAJABjAGEAbgBkAHMALgBBAGQAZAAoACgAUwBwAGwAaQB0AC0AUABhAHQAaAAgACgAUwBwAGwAaQB0AC0AUABhAHQAaAAgACQAYwBtAGQALgBTAG8AdQByAGMAZQAgAC0AUABhAHIAZQBuAHQAKQAgAC0AUABhAHIAZQBuAHQAKQApACAAfQAKAGkAZgAgACgAJABlAG4AdgA6AFIATwBPAFQAXwBEAEkAUgApACAAewAKACAAIAAgACAAJAByACAAPQAgACQAZQBuAHYAOgBSAE8ATwBUAF8ARABJAFIALgBUAHIAaQBtAEUAbgBkACgAJwBcACcAKQAKACAAIAAgACAAJABjAGEAbgBkAHMALgBBAGQAZAAoACgASgBvAGkAbgAtAFAAYQB0AGgAIAAkAHIAIAAnAGoAZABrAC0AMgAxACcAKQApAAoAIAAgACAAIAAkAGMAYQBuAGQAcwAuAEEAZABkACgAKABKAG8AaQBuAC0AUABhAHQAaAAgACQAcgAgACcAagBkAGsAMgAxACcAKQApAAoAfQAKACQAcgBvAG8AdABzACAAPQAgAEAAKAApAAoAaQBmACAAKAAkAGUAbgB2ADoATABPAEMAQQBMAEEAUABQAEQAQQBUAEEAKQAgAHsAIAAkAHIAbwBvAHQAcwAgACsAPQAgACgASgBvAGkAbgAtAFAAYQB0AGgAIAAkAGUAbgB2ADoATABPAEMAQQBMAEEAUABQAEQAQQBUAEEAIAAnAFAAcgBvAGcAcgBhAG0AcwBcAEoAYQB2AGEAJwApACAAfQAKAGkAZgAgACgAJABlAG4AdgA6AFAAcgBvAGcAcgBhAG0ARgBpAGwAZQBzACkAIAB7AAoAIAAgACAAIABmAG8AcgBlAGEAYwBoACAAKAAkAHMAIABpAG4AIABAACgAJwBKAGEAdgBhACcALAAnAEUAYwBsAGkAcABzAGUAIABBAGQAbwBwAHQAaQB1AG0AJwAsACcATQBpAGMAcgBvAHMAbwBmAHQAJwAsACcAWgB1AGwAdQAnACwAJwBBAG0AYQB6AG8AbgAgAEMAbwByAHIAZQB0AHQAbwAnACwAJwBCAGUAbABsAFMAbwBmAHQAJwApACkAIAB7AAoAIAAgACAAIAAgACAAIAAgACQAcgBvAG8AdABzACAAKwA9ACAAKABKAG8AaQBuAC0AUABhAHQAaAAgACQAZQBuAHYAOgBQAHIAbwBnAHIAYQBtAEYAaQBsAGUAcwAgACQAcwApAAoAIAAgACAAIAB9AAoAfQAKAGkAZgAgACgAJAB7AGUAbgB2ADoAUAByAG8AZwByAGEAbQBGAGkAbABlAHMAKAB4ADgANgApAH0AKQAgAHsAIAAkAHIAbwBvAHQAcwAgACsAPQAgACgASgBvAGkAbgAtAFAAYQB0AGgAIAAkAHsAZQBuAHYAOgBQAHIAbwBnAHIAYQBtAEYAaQBsAGUAcwAoAHgAOAA2ACkAfQAgACcASgBhAHYAYQAnACkAIAB9AAoAZgBvAHIAZQBhAGMAaAAgACgAJAByAHQAIABpAG4AIAAkAHIAbwBvAHQAcwApACAAewAKACAAIAAgACAAaQBmACAAKABUAGUAcwB0AC0AUABhAHQAaAAgAC0ATABpAHQAZQByAGEAbABQAGEAdABoACAAJAByAHQAKQAgAHsACgAgACAAIAAgACAAIAAgACAAJABkAGkAcgBzACAAPQAgAEcAZQB0AC0AQwBoAGkAbABkAEkAdABlAG0AIAAtAEwAaQB0AGUAcgBhAGwAUABhAHQAaAAgACQAcgB0ACAALQBEAGkAcgBlAGMAdABvAHIAeQAgAC0ARQByAHIAbwByAEEAYwB0AGkAbwBuACAAUwBpAGwAZQBuAHQAbAB5AEMAbwBuAHQAaQBuAHUAZQAKACAAIAAgACAAIAAgACAAIABmAG8AcgBlAGEAYwBoACAAKAAkAGQAIABpAG4AIAAkAGQAaQByAHMAKQAgAHsAIAAkAGMAYQBuAGQAcwAuAEEAZABkACgAJABkAC4ARgB1AGwAbABOAGEAbQBlACkAIAB9AAoAIAAgACAAIAB9AAoAfQAKACQAcwBlAGUAbgAgAD0AIABAAHsAfQAKACQAYgBlAHMAdABQAGEAdABoACAAPQAgACcAJwAKACQAYgBlAHMAdABTAGMAbwByAGUAIAA9ACAALQAxAAoAJABiAGUAcwB0AFYAZQByACAAPQAgACcAJwAKAGYAbwByAGUAYQBjAGgAIAAoACQAZABpAHIAIABpAG4AIAAkAGMAYQBuAGQAcwApACAAewAKACAAIAAgACAAaQBmACAAKAAtAG4AbwB0ACAAJABkAGkAcgAgAC0AbwByACAALQBuAG8AdAAgACgAVABlAHMAdAAtAFAAYQB0AGgAIAAtAEwAaQB0AGUAcgBhAGwAUABhAHQAaAAgACQAZABpAHIAKQApACAAewAgAGMAbwBuAHQAaQBuAHUAZQAgAH0ACgAgACAAIAAgACQAcgBwACAAPQAgACgAUgBlAHMAbwBsAHYAZQAtAFAAYQB0AGgAIAAtAEwAaQB0AGUAcgBhAGwAUABhAHQAaAAgACQAZABpAHIAIAAtAEUAcgByAG8AcgBBAGMAdABpAG8AbgAgAFMAaQBsAGUAbgB0AGwAeQBDAG8AbgB0AGkAbgB1AGUAKQAuAFAAYQB0AGgACgAgACAAIAAgAGkAZgAgACgALQBuAG8AdAAgACQAcgBwACAALQBvAHIAIAAkAHMAZQBlAG4ALgBDAG8AbgB0AGEAaQBuAHMASwBlAHkAKAAkAHIAcAAuAFQAbwBMAG8AdwBlAHIAKAApACkAKQAgAHsAIABjAG8AbgB0AGkAbgB1AGUAIAB9AAoAIAAgACAAIAAkAHMAZQBlAG4AWwAkAHIAcAAuAFQAbwBMAG8AdwBlAHIAKAApAF0AIAA9ACAAJAB0AHIAdQBlAAoAIAAgACAAIAAkAGoARQB4AGUAIAA9ACAASgBvAGkAbgAtAFAAYQB0AGgAIAAkAHIAcAAgACcAYgBpAG4AXABqAGEAdgBhAC4AZQB4AGUAJwAKACAAIAAgACAAJABqAGMARQB4AGUAIAA9ACAASgBvAGkAbgAtAFAAYQB0AGgAIAAkAHIAcAAgACcAYgBpAG4AXABqAGEAdgBhAGMALgBlAHgAZQAnAAoAIAAgACAAIABpAGYAIAAoAC0AbgBvAHQAIAAoACgAVABlAHMAdAAtAFAAYQB0AGgAIAAtAEwAaQB0AGUAcgBhAGwAUABhAHQAaAAgACQAagBFAHgAZQApACAALQBhAG4AZAAgACgAVABlAHMAdAAtAFAAYQB0AGgAIAAtAEwAaQB0AGUAcgBhAGwAUABhAHQAaAAgACQAagBjAEUAeABlACkAKQApACAAewAgAGMAbwBuAHQAaQBuAHUAZQAgAH0ACgAgACAAIAAgAHQAcgB5ACAAewAKACAAIAAgACAAIAAgACAAIAAkAHAAcwBpACAAPQAgAE4AZQB3AC0ATwBiAGoAZQBjAHQAIABTAHkAcwB0AGUAbQAuAEQAaQBhAGcAbgBvAHMAdABpAGMAcwAuAFAAcgBvAGMAZQBzAHMAUwB0AGEAcgB0AEkAbgBmAG8ACgAgACAAIAAgACAAIAAgACAAJABwAHMAaQAuAEYAaQBsAGUATgBhAG0AZQAgAD0AIAAkAGoAYwBFAHgAZQAKACAAIAAgACAAIAAgACAAIAAkAHAAcwBpAC4AQQByAGcAdQBtAGUAbgB0AHMAIAA9ACAAJwAtAHYAZQByAHMAaQBvAG4AJwAKACAAIAAgACAAIAAgACAAIAAkAHAAcwBpAC4AUgBlAGQAaQByAGUAYwB0AFMAdABhAG4AZABhAHIAZABPAHUAdABwAHUAdAAgAD0AIAAkAHQAcgB1AGUACgAgACAAIAAgACAAIAAgACAAJABwAHMAaQAuAFIAZQBkAGkAcgBlAGMAdABTAHQAYQBuAGQAYQByAGQARQByAHIAbwByACAAPQAgACQAdAByAHUAZQAKACAAIAAgACAAIAAgACAAIAAkAHAAcwBpAC4AVQBzAGUAUwBoAGUAbABsAEUAeABlAGMAdQB0AGUAIAA9ACAAJABmAGEAbABzAGUACgAgACAAIAAgACAAIAAgACAAJABwAHMAaQAuAEMAcgBlAGEAdABlAE4AbwBXAGkAbgBkAG8AdwAgAD0AIAAkAHQAcgB1AGUACgAgACAAIAAgACAAIAAgACAAJABwACAAPQAgAFsAUwB5AHMAdABlAG0ALgBEAGkAYQBnAG4AbwBzAHQAaQBjAHMALgBQAHIAbwBjAGUAcwBzAF0AOgA6AFMAdABhAHIAdAAoACQAcABzAGkAKQAKACAAIAAgACAAIAAgACAAIAAkAG8AdQB0ACAAPQAgACQAcAAuAFMAdABhAG4AZABhAHIAZABPAHUAdABwAHUAdAAuAFIAZQBhAGQAVABvAEUAbgBkACgAKQAgACsAIAAnACAAJwAgACsAIAAkAHAALgBTAHQAYQBuAGQAYQByAGQARQByAHIAbwByAC4AUgBlAGEAZABUAG8ARQBuAGQAKAApAAoAIAAgACAAIAAgACAAIAAgACQAcAAuAFcAYQBpAHQARgBvAHIARQB4AGkAdAAoACkACgAgACAAIAAgACAAIAAgACAAaQBmACAAKAAkAHAALgBFAHgAaQB0AEMAbwBkAGUAIAAtAG4AZQAgADAAKQAgAHsAIABjAG8AbgB0AGkAbgB1AGUAIAB9AAoAIAAgACAAIAAgACAAIAAgAGkAZgAgACgAJABvAHUAdAAgAC0AbQBhAHQAYwBoACAAJwAoAFsAMAAtADkAXQArACkAKAA/ADoAXAAuACgAWwAwAC0AOQAuAF8AKwBdACsAKQApAD8AJwApACAAewAKACAAIAAgACAAIAAgACAAIAAgACAAIAAgACQAbQBhAGoAIAA9ACAAWwBpAG4AdABdACQAbQBhAHQAYwBoAGUAcwBbADEAXQAKACAAIAAgACAAIAAgACAAIAAgACAAIAAgAGkAZgAgACgAJABtAGEAagAgAC0AZQBxACAAMQAgAC0AYQBuAGQAIAAkAG0AYQB0AGMAaABlAHMAWwAyAF0AIAAtAG0AYQB0AGMAaAAgACcAXgAoAFsAMAAtADkAXQArACkAJwApACAAewAgACQAbQBhAGoAIAA9ACAAWwBpAG4AdABdACQAbQBhAHQAYwBoAGUAcwBbADEAXQAgAH0ACgAgACAAIAAgACAAIAAgACAAIAAgACAAIABpAGYAIAAoACQAbQBhAGoAIAAtAGcAZQAgADIAMQAgAC0AYQBuAGQAIAAkAG0AYQBqACAALQBsAGUAIAAyADMAKQAgAHsACgAgACAAIAAgACAAIAAgACAAIAAgACAAIAAgACAAIAAgACQAcwBjAG8AcgBlACAAPQAgAGkAZgAgACgAJABtAGEAagAgAC0AZQBxACAAMgAxACkAIAB7ACAAMQAwADAAMAAgAH0AIABlAGwAcwBlACAAewAgADUAMAAwACAAKwAgACQAbQBhAGoAIAB9AAoAIAAgACAAIAAgACAAIAAgACAAIAAgACAAIAAgACAAIABpAGYAIAAoACQAcwBjAG8AcgBlACAALQBnAHQAIAAkAGIAZQBzAHQAUwBjAG8AcgBlACkAIAB7AAoAIAAgACAAIAAgACAAIAAgACAAIAAgACAAIAAgACAAIAAgACAAIAAgACQAYgBlAHMAdABTAGMAbwByAGUAIAA9ACAAJABzAGMAbwByAGUACgAgACAAIAAgACAAIAAgACAAIAAgACAAIAAgACAAIAAgACAAIAAgACAAJABiAGUAcwB0AFAAYQB0AGgAIAA9ACAAJAByAHAACgAgACAAIAAgACAAIAAgACAAIAAgACAAIAAgACAAIAAgACAAIAAgACAAJABiAGUAcwB0AFYAZQByACAAPQAgACQAbQBhAHQAYwBoAGUAcwBbADAAXQAKACAAIAAgACAAIAAgACAAIAAgACAAIAAgACAAIAAgACAAfQAKACAAIAAgACAAIAAgACAAIAAgACAAIAAgAH0ACgAgACAAIAAgACAAIAAgACAAfQAKACAAIAAgACAAfQAgAGMAYQB0AGMAaAAgAHsAfQAKAH0ACgBpAGYAIAAoACQAYgBlAHMAdABQAGEAdABoACkAIAB7ACAAVwByAGkAdABlAC0ATwB1AHQAcAB1AHQAIAAoACQAYgBlAHMAdABQAGEAdABoACAAKwAgACcAKgAnACAAKwAgACQAYgBlAHMAdABWAGUAcgApACAAfQA=') do (
    set "FOUND_JAVA_HOME=%%a"
    set "FOUND_JAVA_VERSION=%%b"
    set JAVA_FOUND=1
)
exit /b 0

:download_jdk
if not exist "!DOWNLOAD_DIR!" mkdir "!DOWNLOAD_DIR!"
echo [*] Downloading and installing JDK 21 (no admin rights required)...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$ErrorActionPreference = 'Stop'; " ^
    "$ProgressPreference = 'SilentlyContinue'; " ^
    "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; " ^
    "Add-Type -AssemblyName System.IO.Compression.FileSystem; " ^
    "$downloadDir = $env:DOWNLOAD_DIR; " ^
    "$targetDir = $env:JDK_INSTALL_DIR; " ^
    "$zipPath = Join-Path $downloadDir 'jdk-21.zip'; " ^
    "$tmpZip = Join-Path $downloadDir 'jdk-21.zip.tmp'; " ^
    "$extractDir = Join-Path $downloadDir '_jdk21_extract'; " ^
    "$urls = @( " ^
    "  'https://api.adoptium.net/v3/binary/latest/21/ga/windows/x64/jdk/hotspot/normal/eclipse', " ^
    "  'https://aka.ms/download-jdk/microsoft-jdk-21-windows-x64.zip', " ^
    "  'https://download.oracle.com/java/21/latest/jdk-21_windows-x64_bin.zip' " ^
    "); " ^
    "try { " ^
    "  if (-not (Test-Path -LiteralPath $downloadDir)) { New-Item -ItemType Directory -Path $downloadDir -Force | Out-Null }; " ^
    "  $downloaded = $false; " ^
    "  foreach ($url in $urls) { " ^
    "    try { " ^
    "      if (Test-Path -LiteralPath $tmpZip) { Remove-Item -LiteralPath $tmpZip -Force }; " ^
    "      Write-Host ('[*] Downloading from: ' + $url); " ^
    "      Invoke-WebRequest -Uri $url -OutFile $tmpZip -UseBasicParsing; " ^
    "      if ((Get-Item -LiteralPath $tmpZip).Length -lt 50MB) { throw 'Downloaded file is too small or corrupted' }; " ^
    "      $arch = [System.IO.Compression.ZipFile]::OpenRead($tmpZip); " ^
    "      $arch.Dispose(); " ^
    "      Move-Item -LiteralPath $tmpZip -Destination $zipPath -Force; " ^
    "      $downloaded = $true; " ^
    "      break " ^
    "    } catch { " ^
    "      Write-Host ('[WARN] Mirror unavailable: ' + $_.Exception.Message); " ^
    "      if (Test-Path -LiteralPath $tmpZip) { Remove-Item -LiteralPath $tmpZip -Force -ErrorAction SilentlyContinue } " ^
    "    } " ^
    "  }; " ^
    "  if (-not $downloaded) { throw 'Failed to download JDK 21 archive from any mirror' }; " ^
    "  Write-Host '[OK] JDK 21 archive downloaded and verified'; " ^
    "  if (Test-Path -LiteralPath $extractDir) { Remove-Item -LiteralPath $extractDir -Recurse -Force }; " ^
    "  Write-Host '[*] Extracting JDK 21...'; " ^
    "  [System.IO.Compression.ZipFile]::ExtractToDirectory($zipPath, $extractDir); " ^
    "  $javacFound = Get-ChildItem -LiteralPath $extractDir -Filter 'javac.exe' -Recurse -File | Where-Object { $_.Directory.Name -eq 'bin' } | Select-Object -First 1; " ^
    "  if (-not $javacFound) { throw 'bin\javac.exe not found in extracted archive' }; " ^
    "  $jdkRoot = $javacFound.Directory.Parent.FullName; " ^
    "  $parentDir = Split-Path -Path $targetDir -Parent; " ^
    "  if (-not (Test-Path -LiteralPath $parentDir)) { New-Item -ItemType Directory -Path $parentDir -Force | Out-Null }; " ^
    "  if (Test-Path -LiteralPath $targetDir) { Remove-Item -LiteralPath $targetDir -Recurse -Force }; " ^
    "  Move-Item -LiteralPath $jdkRoot -Destination $targetDir -Force; " ^
    "  $javaExe = Join-Path $targetDir 'bin\java.exe'; " ^
    "  $javacExe = Join-Path $targetDir 'bin\javac.exe'; " ^
    "  if (-not ((Test-Path -LiteralPath $javaExe) -and (Test-Path -LiteralPath $javacExe))) { throw 'Missing java.exe or javac.exe after extraction' }; " ^
    "  $psi = New-Object System.Diagnostics.ProcessStartInfo; " ^
    "  $psi.FileName = $javacExe; " ^
    "  $psi.Arguments = '-version'; " ^
    "  $psi.RedirectStandardOutput = $true; " ^
    "  $psi.RedirectStandardError = $true; " ^
    "  $psi.UseShellExecute = $false; " ^
    "  $psi.CreateNoWindow = $true; " ^
    "  $p = [System.Diagnostics.Process]::Start($psi); " ^
    "  $verOut = ($p.StandardOutput.ReadToEnd() + ' ' + $p.StandardError.ReadToEnd()).Trim(); " ^
    "  $p.WaitForExit(); " ^
    "  if ($p.ExitCode -ne 0 -or $verOut -notmatch '(?:^|\s)21(?:\.|\+|\s|$)') { throw ('javac.exe check failed: ' + $verOut) }; " ^
    "  Write-Host ('[OK] JDK 21 installed and verified: ' + $verOut + ' (' + $targetDir + ')'); " ^
    "  [Environment]::SetEnvironmentVariable('JAVA_HOME', $targetDir, 'User'); " ^
    "  $userPath = [Environment]::GetEnvironmentVariable('PATH', 'User'); " ^
    "  $binDir = Join-Path $targetDir 'bin'; " ^
    "  $parts = @(); " ^
    "  if ($userPath) { $parts = $userPath -split ';' | Where-Object { $_ -and $_.TrimEnd('\') -ine $binDir } }; " ^
    "  $newUserPath = (@($binDir) + $parts) -join ';'; " ^
    "  [Environment]::SetEnvironmentVariable('PATH', $newUserPath, 'User'); " ^
    "  Write-Host '[OK] JAVA_HOME and PATH updated for current user' " ^
    "} catch { " ^
    "  Write-Host ('[X] JDK 21 installation error: ' + $_.Exception.Message); " ^
    "  exit 1 " ^
    "} finally { " ^
    "  if (Test-Path -LiteralPath $extractDir) { Remove-Item -LiteralPath $extractDir -Recurse -Force -ErrorAction SilentlyContinue }; " ^
    "  if (Test-Path -LiteralPath $zipPath) { Remove-Item -LiteralPath $zipPath -Force -ErrorAction SilentlyContinue } " ^
    "}"
if errorlevel 1 exit /b 1
exit /b 0

:download_python
if not exist "!DOWNLOAD_DIR!" mkdir "!DOWNLOAD_DIR!"
echo [*] Downloading Python 3.12...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$ProgressPreference = 'SilentlyContinue'; " ^
    "$url = 'https://www.python.org/ftp/python/3.12.0/python-3.12.0-amd64.exe'; " ^
    "$output = '!DOWNLOAD_DIR!\python-3.12-installer.exe'; " ^
    "try { " ^
    "  Invoke-WebRequest -Uri $url -OutFile $output -UseBasicParsing; " ^
    "  Write-Host '[OK] Python 3.12 downloaded'; " ^
    "  Write-Host '[*] Running Python installer (silent)...'; " ^
    "  Start-Process -FilePath $output -ArgumentList '/quiet InstallAllUsers=1 PrependPath=1 Include_test=0' -Wait; " ^
    "  Write-Host '[OK] Python 3.12 installed'; " ^
    "} catch { " ^
    "  Write-Host '[X] Python download error: ' + $_.Exception.Message; " ^
    "}"
exit /b 0
