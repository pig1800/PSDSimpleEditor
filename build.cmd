@echo off
rem build.cmd [x64|arm64] [release|debug]   (default: x64 release) -> build\<arch>-<config>\PSDSimpleEditor.exe
setlocal
set "ARCH=x64"
set "CFG=release"
:parse_args
if "%~1"=="" goto done_args
if /i "%~1"=="x64" (set "ARCH=x64" & shift & goto parse_args)
if /i "%~1"=="arm64" (set "ARCH=arm64" & shift & goto parse_args)
if /i "%~1"=="debug" (set "CFG=debug" & shift & goto parse_args)
if /i "%~1"=="release" (set "CFG=release" & shift & goto parse_args)
echo Unknown argument: %~1 1>&2
echo Usage: build.cmd [x64^|arm64] [release^|debug] 1>&2
exit /b 1
:done_args
cd /d "%~dp0"

if not defined VCPKG_ROOT (
    for /f "delims=" %%I in ('where vcpkg.exe 2^>nul') do if not defined VCPKG_ROOT set "VCPKG_ROOT=%%~dpI"
)
if defined VCPKG_ROOT if "%VCPKG_ROOT:~-1%"=="\" set "VCPKG_ROOT=%VCPKG_ROOT:~0,-1%"

set "PSE_ARCH=%ARCH%"
call scripts\vsenv.cmd || exit /b 1

if not defined VCPKG_ROOT (
    echo VCPKG_ROOT is not set and vcpkg.exe was not found on PATH. 1>&2
    echo Set VCPKG_ROOT to your vcpkg directory, e.g.: set VCPKG_ROOT=C:\vcpkg 1>&2
    exit /b 1
)
if exist "%VCPKG_ROOT%\scripts\buildsystems\vcpkg.cmake" goto have_toolchain
echo vcpkg toolchain not found under VCPKG_ROOT="%VCPKG_ROOT%". 1>&2
exit /b 1
:have_toolchain

set "TRIPLET=%ARCH%-windows-static"
set "PRESET=%ARCH%-%CFG%"
set "VCPKG_ARGS="
if defined VCPKG_MANIFEST_MODE goto run_cmake
if exist "%VCPKG_ROOT%\installed\%TRIPLET%\share\Qt6\Qt6Config.cmake" if exist "%VCPKG_ROOT%\installed\%TRIPLET%\include\zlib.h" set "VCPKG_ARGS=-DVCPKG_MANIFEST_MODE=OFF"
:run_cmake

cmake --preset %PRESET% %VCPKG_ARGS% || exit /b 1
cmake --build --preset %PRESET% || exit /b 1
