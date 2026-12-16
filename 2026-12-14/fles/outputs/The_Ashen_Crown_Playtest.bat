@echo off
setlocal
set "GAME_DIR=%~dp0project"
set "GODOT=%USERPROFILE%\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe"

if not exist "%GODOT%" (
    echo Godot 4.8 was not found at:
    echo %GODOT%
    echo Edit GODOT in this file to match your Godot executable path.
    pause
    exit /b 1
)

if not exist "%GAME_DIR%\project.godot" (
    echo The project folder was not found at:
    echo %GAME_DIR%
    pause
    exit /b 1
)

start "The Ashen Crown Playtest" "%GODOT%" --path "%GAME_DIR%" --windowed --resolution 1280x720 --max-fps 60 --log-file "%GAME_DIR%\playtest.log"
endlocal
