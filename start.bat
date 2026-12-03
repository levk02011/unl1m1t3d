@echo off
cd /d "%~dp0"
REM Run dependency check and auto-setup (JDK 21, Python, libraries)
call startcheck.bat
if errorlevel 1 (
    echo [!] startcheck.bat finished with an error
    pause
    exit /b 1
)
echo.
echo [*] Program finished.
pause
exit /b 0