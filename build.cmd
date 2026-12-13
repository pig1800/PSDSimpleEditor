@echo off
rem build.cmd [debug|release]   (default: release) -> build\x64-<config>\PSDSimpleEditor.exe
setlocal
set "CFG=%~1"
if "%CFG%"=="" set "CFG=release"
cd /d "%~dp0"

if not defined VCPKG_ROOT (
    for /f "delims=" %%I in ('where vcpkg.exe 2^>nul') do if not defined VCPKG_ROOT set "VCPKG_ROOT=%%~dpI"
)
if defined VCPKG_ROOT if "%VCPKG_ROOT:~-1%"=="\" set "VCPKG_ROOT=%VCPKG_ROOT:~0,-1%"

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

set "VCPKG_ARGS="
if defined VCPKG_MANIFEST_MODE goto run_cmake
if exist "%VCPKG_ROOT%\installed\x64-windows-static\share\Qt6\Qt6Config.cmake" if exist "%VCPKG_ROOT%\installed\x64-windows-static\include\zlib.h" set "VCPKG_ARGS=-DVCPKG_MANIFEST_MODE=OFF"
:run_cmake

cmake --preset x64-%CFG% %VCPKG_ARGS% || exit /b 1
cmake --build --preset x64-%CFG% || exit /b 1
