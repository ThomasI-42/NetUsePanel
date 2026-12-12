@echo off
setlocal EnableDelayedExpansion

rem ============================================
rem Generic Delphi Build Script (command-line)
rem Usage: build.bat [Debug|Release] [Win32|Win64] [AppName]
rem
rem Requires: Delphi 13.x (RAD Studio 37.0)
rem Adjust the Studio version path if needed.
rem ============================================

rem Parse parameters
set CONFIG=%1
set PLATFORM=%2
set APPNAME=%3

rem Defaults
if "%CONFIG%"=="" set CONFIG=Debug
if "%PLATFORM%"=="" set PLATFORM=Win64
if "%APPNAME%"=="" set APPNAME=NetUsePanel

echo ============================================
echo Building project
echo Configuration: %CONFIG%
echo Platform:      %PLATFORM%
echo AppName:       %APPNAME%
echo ============================================
echo.

rem Set compiler based on platform
if /i "%PLATFORM%"=="Win64" (
    set COMPILER=dcc64.exe
    set LIBPATH=Win64
) else (
    set COMPILER=dcc32.exe
    set LIBPATH=Win32
)

rem Defaults for output path variables
if "%onsDelphi%"==""        set onsDelphi=C:\Delphi
if "%onsDelphiVersion%"=="" set onsDelphiVersion=D37_Florence

rem Output paths
set OUT_BASE=%onsDelphi%\%onsDelphiVersion%\osTools\%APPNAME%\%PLATFORM%\%CONFIG%
set DCU_PATH=%OUT_BASE%\DCU

rem Create output directories
if not exist "!DCU_PATH!" mkdir "!DCU_PATH!"

set DCP_PATH=%USERPROFILE%\Documents\Embarcadero\Studio\37.0\Dcp
set BPL_PATH=%USERPROFILE%\Documents\Embarcadero\Studio\37.0\Bpl

rem Find the .dpr file automatically (exact extension match to avoid picking up .dproj)
set DPR_FILE=
for %%f in (*.dpr) do if /i "%%~xf"==".dpr" set DPR_FILE=%%f

if "%DPR_FILE%"=="" (
    echo ERROR: No .dpr file found in current directory
    exit /b 1
)

echo Compiling: %DPR_FILE%
echo.

"c:\program files (x86)\embarcadero\studio\37.0\bin\!COMPILER!" ^
  -$O- -$W+ -$R+ -$Q+ --no-config -B -Q -TX.exe ^
  -AGenerics.Collections=System.Generics.Collections;Generics.Defaults=System.Generics.Defaults ^
  -D%CONFIG% ^
  -E!OUT_BASE!\ ^
  -I"c:\program files (x86)\embarcadero\studio\37.0\lib\!LIBPATH!\release";%USERPROFILE%\Documents\Embarcadero\Studio\37.0\Imports;"c:\program files (x86)\embarcadero\studio\37.0\Imports";!DCP_PATH!;"c:\program files (x86)\embarcadero\studio\37.0\include" ^
  -LE!BPL_PATH! ^
  -LN!DCP_PATH! ^
  -NSSystem;Xml;Data;Datasnap;Web;Soap;Winapi;Vcl;System.Win; ^
  -NU!DCU_PATH! ^
  -NO!DCU_PATH! ^
  -O"c:\program files (x86)\embarcadero\studio\37.0\lib\!LIBPATH!\release";%USERPROFILE%\Documents\Embarcadero\Studio\37.0\Imports;"c:\program files (x86)\embarcadero\studio\37.0\Imports";!DCP_PATH!;"c:\program files (x86)\embarcadero\studio\37.0\include" ^
  -R"c:\program files (x86)\embarcadero\studio\37.0\lib\!LIBPATH!\release";%USERPROFILE%\Documents\Embarcadero\Studio\37.0\Imports;"c:\program files (x86)\embarcadero\studio\37.0\Imports";!DCP_PATH!;"c:\program files (x86)\embarcadero\studio\37.0\include" ^
  -U"c:\program files (x86)\embarcadero\studio\37.0\lib\!LIBPATH!\release";%USERPROFILE%\Documents\Embarcadero\Studio\37.0\Imports;"c:\program files (x86)\embarcadero\studio\37.0\Imports";!DCP_PATH!;"c:\program files (x86)\embarcadero\studio\37.0\include" ^
  %DPR_FILE%

if %ERRORLEVEL% EQU 0 (
    echo.
    if not exist "!OUT_BASE!\NetUsePanel.ini" copy /Y "NetUsePanel.ini" "!OUT_BASE!\" >nul
    echo Build successful
    exit /b 0
) else (
    echo.
    echo Build failed with error code %ERRORLEVEL%
    exit /b %ERRORLEVEL%
)

endlocal
