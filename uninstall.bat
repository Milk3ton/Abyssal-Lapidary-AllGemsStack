@echo off
setlocal EnableExtensions
title GCMC AllGemsStack Uninstaller

rem Remove only the three GCMC-AllGemsStack_P.* files that this mod added.
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0uninstall.ps1" %*
set "GCMC_RC=%ERRORLEVEL%"

echo.
if not "%GCMC_RC%"=="0" (
    echo Uninstall failed. Error code: %GCMC_RC%
    echo Read the message above. You can also right-click this .bat and choose "Run as administrator".
) else (
    echo Uninstall finished.
)
echo.
pause
exit /b %GCMC_RC%
