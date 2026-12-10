@echo off
setlocal

set "PREMAKE=%~dp0premake5.exe"
if not exist "%PREMAKE%" (
	echo Could not find Premake at "%PREMAKE%".
	pause
	exit /b 1
)

pushd "%~dp0.." || (
	echo Could not open the project directory.
	pause
	exit /b 1
)
set "EXIT_CODE=0"
set "RESULT=Project files generated successfully."

:menu
set "ACTION="
echo.
echo Press Ctrl+C at a prompt to cancel.
echo Select a Windows project generator:
echo   1. Visual Studio 2026
echo   2. Visual Studio 2022
echo   3. Visual Studio 2019
echo   4. Visual Studio 2017
echo   5. Visual Studio 2015
echo   6. Visual Studio 2013
echo   7. Visual Studio 2012
echo   8. Visual Studio 2010
echo   9. Visual Studio 2008
echo   A. Visual Studio 2005
echo   B. GNU Make
echo   C. GNU Make (legacy)
echo   D. Ninja
echo   E. CodeLite
echo   0. Exit
choice /C 123456789ABCDE0 /N /M "Select a generator: "
set "selection=%errorlevel%"

if "%selection%"=="15" goto canceled
if "%selection%"=="1" set "ACTION=vs2026"
if "%selection%"=="2" set "ACTION=vs2022"
if "%selection%"=="3" set "ACTION=vs2019"
if "%selection%"=="4" set "ACTION=vs2017"
if "%selection%"=="5" set "ACTION=vs2015"
if "%selection%"=="6" set "ACTION=vs2013"
if "%selection%"=="7" set "ACTION=vs2012"
if "%selection%"=="8" set "ACTION=vs2010"
if "%selection%"=="9" set "ACTION=vs2008"
if "%selection%"=="10" set "ACTION=vs2005"
if "%selection%"=="11" set "ACTION=gmake"
if "%selection%"=="12" set "ACTION=gmakelegacy"
if "%selection%"=="13" set "ACTION=ninja"
if "%selection%"=="14" set "ACTION=codelite"
if not defined ACTION goto canceled

choice /C YN /N /M "Include the sandbox game project? [Y/N] "
set "selection=%errorlevel%"
if "%selection%"=="0" goto canceled
if "%selection%"=="1" (
	call "%PREMAKE%" --build-game %ACTION%
) else (
	call "%PREMAKE%" %ACTION%
)
if errorlevel 1 goto generation_failed

:generated
echo.
echo Project files generated with %ACTION%.

choice /C YBN /N /M "Generate compile_commands.json? [Y] Here, [B] In build, [N] No "
set "selection=%errorlevel%"
if "%selection%"=="0" goto finish
if "%selection%"=="3" goto finish
if "%selection%"=="2" goto ecc_build
if "%selection%"=="1" goto ecc_here
goto finish

:ecc_here
call "%PREMAKE%" ecc
if errorlevel 1 goto ecc_failed
goto finish

:ecc_build
call "%PREMAKE%" ecc
if errorlevel 1 goto ecc_failed
if not exist "build" mkdir "build"
move /Y "compile_commands.json" "build\compile_commands.json"
if errorlevel 1 goto ecc_failed
goto finish

:generation_failed
echo Premake project generation failed.
set "EXIT_CODE=1"
set "RESULT=Premake project generation failed."
goto finish

:ecc_failed
echo Failed to generate or move compile_commands.json.
set "EXIT_CODE=1"
set "RESULT=Project generation succeeded, but compile_commands.json generation failed."
goto finish

:canceled
set "RESULT=Project generation canceled."

:finish
echo.
echo %RESULT%
pause
popd
exit /b %EXIT_CODE%