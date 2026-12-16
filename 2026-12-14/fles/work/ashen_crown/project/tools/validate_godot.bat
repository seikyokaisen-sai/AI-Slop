@echo off
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0validate_godot.ps1" %*
set RESULT=%ERRORLEVEL%
echo.
echo Validation exit code: %RESULT%
pause
exit /b %RESULT%
