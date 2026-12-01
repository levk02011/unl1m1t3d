@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0minecraft"

set "APPDATA=%~dp0minecraft"
set "JAVA_EXE="

if defined JAVA_HOME if exist "%JAVA_HOME%\bin\java.exe" set "JAVA_EXE=%JAVA_HOME%\bin\java.exe"
if not defined JAVA_EXE if exist "%LOCALAPPDATA%\Programs\Java\jdk-21\bin\java.exe" set "JAVA_EXE=%LOCALAPPDATA%\Programs\Java\jdk-21\bin\java.exe"
if not defined JAVA_EXE (
    for /d %%d in ("C:\Program Files\Java\jdk-21*" "C:\Program Files\Eclipse Adoptium\jdk-21*") do (
        if exist "%%~d\bin\java.exe" set "JAVA_EXE=%%~d\bin\java.exe"
    )
)
if not defined JAVA_EXE set "JAVA_EXE=java"

"%JAVA_EXE%" -Xmx2G -XX:+UnlockExperimentalVMOptions -XX:+UseG1GC -XX:G1NewSizePercent=20 -XX:G1ReservePercent=20 -XX:MaxGCPauseMillis=50 -XX:G1HeapRegionSize=32M -Djava.library.path=natives -cp "libraries/*;versions\1.21.11\1.21.11.jar;libraries\net\fabricmc\fabric-loader\0.20.1\fabric-loader-0.20.1.jar" net.fabricmc.loader.launch.knot.KnotClient --version fabric-loader-0.20.1-1.21.11 --accessToken 0 --gameDir . --assetsDir assets --assetIndex 1.21 --userType mojang --versionType release

pause