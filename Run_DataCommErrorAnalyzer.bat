@echo off
setlocal EnableExtensions

set "PROJECT_DIR=%~dp0"
set "OCTAVE_EXE="
set "OCTAVE_CONFIG="

if exist "%PROJECT_DIR%octave-gui-path.txt" set /p "OCTAVE_CONFIG="<"%PROJECT_DIR%octave-gui-path.txt"
if defined OCTAVE_CONFIG if /i not "%OCTAVE_CONFIG%"=="AUTO" (
    if "%OCTAVE_CONFIG:~1,1%"==":" (
        set "OCTAVE_EXE=%OCTAVE_CONFIG%"
    ) else if "%OCTAVE_CONFIG:~0,1%"=="\\" (
        set "OCTAVE_EXE=%OCTAVE_CONFIG%"
    ) else (
        set "OCTAVE_EXE=%PROJECT_DIR%%OCTAVE_CONFIG%"
    )
)

if not defined OCTAVE_EXE (
    for /d %%D in ("%PROJECT_DIR%..\Octave-*") do if not defined OCTAVE_EXE if exist "%%~fD\mingw64\bin\octave-gui.exe" set "OCTAVE_EXE=%%~fD\mingw64\bin\octave-gui.exe"
)
if not defined OCTAVE_EXE (
    for /d %%D in ("%PROJECT_DIR%..\Octave-*") do if not defined OCTAVE_EXE if exist "%%~fD\bin\octave-gui.exe" set "OCTAVE_EXE=%%~fD\bin\octave-gui.exe"
)

if not defined OCTAVE_EXE (
    echo Could not find octave-gui.exe.
    echo Place a portable Octave folder beside this project, or edit:
    echo   "%PROJECT_DIR%octave-gui-path.txt"
    echo Put AUTO or the executable path on its first line.
    pause
    exit /b 1
)
if not exist "%OCTAVE_EXE%" (
    echo The configured Octave executable was not found:
    echo   "%OCTAVE_EXE%"
    pause
    exit /b 1
)

set "QT_QPA_PLATFORM_PLUGIN_PATH=%OCTAVE_EXE%\..\..\qt6\plugins\platforms"
set "QT_PLUGIN_PATH=%OCTAVE_EXE%\..\..\qt6\plugins"
pushd "%PROJECT_DIR%"
set "DATACOMM_PROJECT=%PROJECT_DIR%"
start "DataCommErrorAnalyzer - GNU Octave" "%OCTAVE_EXE%" --persist --eval "cd (getenv ('DATACOMM_PROJECT')); DataCommErrorAnalyzer"
popd
exit /b 0
