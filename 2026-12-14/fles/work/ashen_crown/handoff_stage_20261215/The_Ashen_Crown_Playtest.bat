@echo off
setlocal
set "GODOT_EXE=%USERPROFILE%\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe"
if not exist "%GODOT_EXE%" (
  echo Godot 4.8 was not found at:
  echo %GODOT_EXE%
  echo Open the project folder in Godot Project Manager instead.
  pause
  exit /b 1
)
start "The Ashen Crown" "%GODOT_EXE%" --path "%~dp0project" --windowed --resolution 1280x720 --max-fps 60 --log-file "%~dp0project\playtest.log"
endlocal
