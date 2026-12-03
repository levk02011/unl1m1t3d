@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo [*] Перевірка необхідних компонентів...
echo.

set JAVA_FOUND=0
set PYTHON_FOUND=0
set "FOUND_JAVA_HOME="
set "FOUND_JAVA_VERSION="
set "ROOT_DIR=%~dp0"
set "DOWNLOAD_DIR=%~dp0download+"
set "JDK_INSTALL_DIR=%LOCALAPPDATA%\Programs\Java\jdk-21"

REM Перевірка JDK (потрібен справжній JDK 21-23 з javac.exe та java.exe)
echo [*] Перевіряю JDK 21...
call :find_jdk
if !JAVA_FOUND! equ 1 (
    echo [OK] JDK знайдена: версія !FOUND_JAVA_VERSION! ^(!FOUND_JAVA_HOME!^)
) else (
    echo [X] Справжня JDK 21 ^(з javac.exe^) не знайдена
)

REM Перевірка Python
echo [*] Перевіряю Python 3.x...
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
            echo [OK] Python знайдена: версія !PYTHON_VERSION!
        )
    )
)

if !PYTHON_FOUND! equ 0 (
    echo [X] Python 3.x не знайдена в системному PATH
)

echo.
echo ===============================================
echo [*] Результат первинної перевірки:
echo    JDK 21: %JAVA_FOUND%
echo    Python 3.x: %PYTHON_FOUND%
echo ===============================================
echo.

REM Якщо чогось немає - качаємо та ставимо
if !JAVA_FOUND! equ 0 (
    call :download_jdk
    if errorlevel 1 (
        echo [X] Критична помилка: Не вдалося встановити JDK 21.
        pause
        exit /b 1
    )
    call :find_jdk
)
if !PYTHON_FOUND! equ 0 call :download_python

if !JAVA_FOUND! equ 0 (
    echo [X] Критична помилка: JDK 21 ^(javac.exe^) не підтверджена після встановлення.
    pause
    exit /b 1
)

echo.
echo [*] Налаштування середовища...

REM Оновлюємо JAVA_HOME та PATH для поточної сесії реальним шляхом до JDK
set "JAVA_HOME=!FOUND_JAVA_HOME!"
set "PATH=!JAVA_HOME!\bin;%PATH%;C:\Program Files\Python312\;C:\Program Files\Python312\Scripts\;%USERPROFILE%\AppData\Local\Programs\Python\Python312\;%USERPROFILE%\AppData\Local\Programs\Python\Python312\Scripts\"

echo [*] JAVA_HOME встановлено: !JAVA_HOME!
echo [*] PATH оновлено

REM Визначаємо точний шлях до робочого файлу python.exe
set "FINAL_PYTHON="

if exist ".venv\Scripts\python.exe" (
    set "FINAL_PYTHON=.venv\Scripts\python.exe"
    echo [OK] Використовується віртуальне оточення .venv
) else (
    python --version >nul 2>&1
    if !ERRORLEVEL! equ 0 (
        set "FINAL_PYTHON=python"
        echo [OK] Використовується системний Python з PATH
    ) else if exist "C:\Program Files\Python312\python.exe" (
        set "FINAL_PYTHON=C:\Program Files\Python312\python.exe"
        echo [OK] Знайдено Python у Program Files
    ) else if exist "%USERPROFILE%\AppData\Local\Programs\Python\Python312\python.exe" (
        set "FINAL_PYTHON=%USERPROFILE%\AppData\Local\Programs\Python\Python312\python.exe"
        echo [OK] Знайдено Python у AppData Local
    )
)

if "%FINAL_PYTHON%"=="" (
    echo [X] Критична помилка: Не вдалося знайти інсталяцію Python.
    echo     Будь ласка, запустіть інсталятор з папки download+ вручну.
    pause
    exit /b 1
)

echo.
echo [*] Перевірка та автоматичне встановлення бібліотек...
echo     (Будь ласка, зачекайте, це може зайняти хвилину)...
echo.

REM Перевірка та встановлення PyQt5
"%FINAL_PYTHON%" -c "import PyQt5" >nul 2>&1
if errorlevel 1 (
    echo [*] Встановлюю PyQt5...
    "%FINAL_PYTHON%" -m pip install PyQt5 --quiet
    if errorlevel 1 (echo [X] Не вдалося встановити PyQt5) else (echo [OK] PyQt5 успішно встановлено)
) else (
    echo [OK] PyQt5 вже встановлено.
)

REM Перевірка та встановлення minecraft_launcher_lib
"%FINAL_PYTHON%" -c "import minecraft_launcher_lib" >nul 2>&1
if errorlevel 1 (
    echo [*] Встановлюю minecraft_launcher_lib...
    "%FINAL_PYTHON%" -m pip install minecraft-launcher-lib --quiet
    if errorlevel 1 (echo [X] Не вдалося встановити minecraft_launcher_lib) else (echo [OK] minecraft_launcher_lib успішно встановлено)
) else (
    echo [OK] minecraft_launcher_lib вже встановлено.
)

REM Перевірка та встановлення random_username
"%FINAL_PYTHON%" -c "import random_username" >nul 2>&1
if errorlevel 1 (
    echo [*] Встановлюю random_username...
    "%FINAL_PYTHON%" -m pip install random-username --quiet
    if errorlevel 1 (echo [X] Не вдалося встановити random_username) else (echo [OK] random_username успішно встановлено)
) else (
    echo [OK] random_username вже встановлено.
)

echo.
echo [*] Пошук та запуск лаунчера...
cd /d "%~dp0"
if exist qt_version.py (
    echo [OK] Файл qt_version.py знайдено. Запуск додатка...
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
    echo [X] Помилка: Файл qt_version.py не знайдено в %CD%
    pause
    exit /b 1
)

exit /b 0

:find_jdk
set JAVA_FOUND=0
set "FOUND_JAVA_HOME="
set "FOUND_JAVA_VERSION="
set "PS_FIND_JDK=%TEMP%\_find_jdk_temp.ps1"
(
echo $cands = New-Object System.Collections.Generic.List[string]
echo if ($env:JAVA_HOME^) { $cands.Add($env:JAVA_HOME.TrimEnd('\'^)^) }
echo $cmd = Get-Command javac.exe -ErrorAction SilentlyContinue
echo if ($cmd^) { $cands.Add((Split-Path (Split-Path $cmd.Source -Parent^) -Parent^)^) }
echo if ($env:ROOT_DIR^) { $r = $env:ROOT_DIR.TrimEnd('\'^); $cands.Add((Join-Path $r 'jdk-21'^)^); $cands.Add((Join-Path $r 'jdk21'^)^) }
echo $roots = @(^)
echo if ($env:LOCALAPPDATA^) { $roots += (Join-Path $env:LOCALAPPDATA 'Programs\Java'^) }
echo if ($env:ProgramFiles^) { foreach ($s in @('Java','Eclipse Adoptium','Microsoft','Zulu','Amazon Corretto','BellSoft'^)^) { $roots += (Join-Path $env:ProgramFiles $s^) } }
echo if (${env:ProgramFiles(x86)}^) { $roots += (Join-Path ${env:ProgramFiles(x86)} 'Java'^) }
echo foreach ($rt in $roots^) { if (Test-Path -LiteralPath $rt^) { $dirs = Get-ChildItem -LiteralPath $rt -Directory -ErrorAction SilentlyContinue; foreach ($d in $dirs^) { $cands.Add($d.FullName^) } } }
echo $seen = @{}
echo $bestPath = ''
echo $bestScore = -1
echo $bestVer = ''
echo foreach ($dir in $cands^) {
echo   if (-not $dir -or -not (Test-Path -LiteralPath $dir^)^) { continue }
echo   $rp = (Resolve-Path -LiteralPath $dir -ErrorAction SilentlyContinue^).Path
echo   if (-not $rp -or $seen.ContainsKey($rp.ToLower(^)^)^) { continue }
echo   $seen[$rp.ToLower(^)] = $true
echo   $jExe = Join-Path $rp 'bin\java.exe'
echo   $jcExe = Join-Path $rp 'bin\javac.exe'
echo   if (-not ((Test-Path -LiteralPath $jExe^) -and (Test-Path -LiteralPath $jcExe^)^)^) { continue }
echo   try {
echo     $psi = New-Object System.Diagnostics.ProcessStartInfo
echo     $psi.FileName = $jcExe
echo     $psi.Arguments = '-version'
echo     $psi.RedirectStandardOutput = $true
echo     $psi.RedirectStandardError = $true
echo     $psi.UseShellExecute = $false
echo     $psi.CreateNoWindow = $true
echo     $p = [System.Diagnostics.Process]::Start($psi^)
echo     $out = $p.StandardOutput.ReadToEnd(^) + ' ' + $p.StandardError.ReadToEnd(^)
echo     $p.WaitForExit(^)
echo     if ($p.ExitCode -ne 0^) { continue }
echo     if ($out -match '([0-9]+)(?:\.([0-9._+]+))?'^) {
echo       $maj = [int]$matches[1]
echo       if ($maj -eq 1 -and $matches[2] -match '^([0-9]+)'^) { $maj = [int]$matches[1] }
echo       if ($maj -ge 21 -and $maj -le 23^) {
echo         $score = if ($maj -eq 21^) { 1000 } else { 500 + $maj }
echo         if ($score -gt $bestScore^) { $bestScore = $score; $bestPath = $rp; $bestVer = $matches[0] }
echo       }
echo     }
echo   } catch {}
echo }
echo if ($bestPath^) { Write-Output ($bestPath + '*' + $bestVer^) }
) > "%PS_FIND_JDK%"
for /f "tokens=1,2 delims=*" %%a in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_FIND_JDK%"') do (
    set "FOUND_JAVA_HOME=%%a"
    set "FOUND_JAVA_VERSION=%%b"
    set JAVA_FOUND=1
)
del /q "%PS_FIND_JDK%" >nul 2>&1
exit /b 0

:download_jdk
if not exist "!DOWNLOAD_DIR!" mkdir "!DOWNLOAD_DIR!"
echo [*] Завантажую та встановлюю JDK 21 ^(без потреби в правах адміністратора^)...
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
    "      Write-Host ('[*] Завантаження з: ' + $url); " ^
    "      Invoke-WebRequest -Uri $url -OutFile $tmpZip -UseBasicParsing; " ^
    "      if ((Get-Item -LiteralPath $tmpZip).Length -lt 50MB) { throw 'Завантажений файл занадто малий або пошкоджений' }; " ^
    "      $arch = [System.IO.Compression.ZipFile]::OpenRead($tmpZip); " ^
    "      $arch.Dispose(); " ^
    "      Move-Item -LiteralPath $tmpZip -Destination $zipPath -Force; " ^
    "      $downloaded = $true; " ^
    "      break " ^
    "    } catch { " ^
    "      Write-Host ('[WARN] Дзеркало недоступне: ' + $_.Exception.Message); " ^
    "      if (Test-Path -LiteralPath $tmpZip) { Remove-Item -LiteralPath $tmpZip -Force -ErrorAction SilentlyContinue } " ^
    "    } " ^
    "  }; " ^
    "  if (-not $downloaded) { throw 'Не вдалося завантажити архів JDK 21 з жодного джерела' }; " ^
    "  Write-Host '[OK] Архів JDK 21 завантажено та перевірено'; " ^
    "  if (Test-Path -LiteralPath $extractDir) { Remove-Item -LiteralPath $extractDir -Recurse -Force }; " ^
    "  Write-Host '[*] Розпакування JDK 21...'; " ^
    "  [System.IO.Compression.ZipFile]::ExtractToDirectory($zipPath, $extractDir); " ^
    "  $javacFound = Get-ChildItem -LiteralPath $extractDir -Filter 'javac.exe' -Recurse -File | Where-Object { $_.Directory.Name -eq 'bin' } | Select-Object -First 1; " ^
    "  if (-not $javacFound) { throw 'У розпакованому архіві не знайдено bin\javac.exe' }; " ^
    "  $jdkRoot = $javacFound.Directory.Parent.FullName; " ^
    "  $parentDir = Split-Path -Path $targetDir -Parent; " ^
    "  if (-not (Test-Path -LiteralPath $parentDir)) { New-Item -ItemType Directory -Path $parentDir -Force | Out-Null }; " ^
    "  if (Test-Path -LiteralPath $targetDir) { Remove-Item -LiteralPath $targetDir -Recurse -Force }; " ^
    "  Move-Item -LiteralPath $jdkRoot -Destination $targetDir -Force; " ^
    "  $javaExe = Join-Path $targetDir 'bin\java.exe'; " ^
    "  $javacExe = Join-Path $targetDir 'bin\javac.exe'; " ^
    "  if (-not ((Test-Path -LiteralPath $javaExe) -and (Test-Path -LiteralPath $javacExe))) { throw 'Відсутні java.exe або javac.exe після розпакування' }; " ^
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
    "  if ($p.ExitCode -ne 0 -or $verOut -notmatch '(?:^|\s)21(?:\.|\+|\s|$)') { throw ('Перевірка javac.exe не пройдена: ' + $verOut) }; " ^
    "  Write-Host ('[OK] JDK 21 реально встановлена та перевірена: ' + $verOut + ' (' + $targetDir + ')'); " ^
    "  [Environment]::SetEnvironmentVariable('JAVA_HOME', $targetDir, 'User'); " ^
    "  $userPath = [Environment]::GetEnvironmentVariable('PATH', 'User'); " ^
    "  $binDir = Join-Path $targetDir 'bin'; " ^
    "  $parts = @(); " ^
    "  if ($userPath) { $parts = $userPath -split ';' | Where-Object { $_ -and $_.TrimEnd('\') -ine $binDir } }; " ^
    "  $newUserPath = (@($binDir) + $parts) -join ';'; " ^
    "  [Environment]::SetEnvironmentVariable('PATH', $newUserPath, 'User'); " ^
    "  Write-Host '[OK] JAVA_HOME та PATH оновлено для поточного користувача' " ^
    "} catch { " ^
    "  Write-Host ('[X] Помилка встановлення JDK 21: ' + $_.Exception.Message); " ^
    "  exit 1 " ^
    "} finally { " ^
    "  if (Test-Path -LiteralPath $extractDir) { Remove-Item -LiteralPath $extractDir -Recurse -Force -ErrorAction SilentlyContinue }; " ^
    "  if (Test-Path -LiteralPath $zipPath) { Remove-Item -LiteralPath $zipPath -Force -ErrorAction SilentlyContinue } " ^
    "}"
if errorlevel 1 exit /b 1
exit /b 0

:download_python
if not exist "!DOWNLOAD_DIR!" mkdir "!DOWNLOAD_DIR!"
echo [*] Завантажую Python 3.12...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$ProgressPreference = 'SilentlyContinue'; " ^
    "$url = 'https://www.python.org/ftp/python/3.12.0/python-3.12.0-amd64.exe'; " ^
    "$output = '!DOWNLOAD_DIR!\python-3.12-installer.exe'; " ^
    "try { " ^
    "  Invoke-WebRequest -Uri $url -OutFile $output -UseBasicParsing; " ^
    "  Write-Host '[OK] Python 3.12 завантажено'; " ^
    "  Write-Host '[*] Запуск установника Python (тиха інсталяція)...'; " ^
    "  Start-Process -FilePath $output -ArgumentList '/quiet InstallAllUsers=1 PrependPath=1 Include_test=0' -Wait; " ^
    "  Write-Host '[OK] Python 3.12 встановлена'; " ^
    "} catch { " ^
    "  Write-Host '[X] Помилка завантаження Python: ' + $_.Exception.Message; " ^
    "}"
exit /b 0