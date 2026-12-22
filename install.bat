@echo off
setlocal EnableExtensions
title GCMC AllGemsStack Installer

rem Keep all paths relative to this .bat so it works when launched by double-click.
rem The real work is in install.ps1: locate Steam libraries, check game build, copy the three mod files.
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*
set "GCMC_RC=%ERRORLEVEL%"

echo.
if not "%GCMC_RC%"=="0" (
    echo Installation failed. Error code: %GCMC_RC%
    echo Read the message above. You can also right-click this .bat and choose "Run as administrator".
) else (
    echo Installation finished.
)
echo.
pause
exit /b %GCMC_RC%
