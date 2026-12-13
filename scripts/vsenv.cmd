@echo off
rem Runs the given command inside a Visual Studio (2022+) x64 developer environment (with Ninja on PATH).
if /i "%VSCMD_ARG_TGT_ARCH%"=="x64" goto run
rem A stray quote in PATH breaks vcvars; an inherited x86 environment would mix in x86 libraries.
set "PATH=%PATH:"=%"
set "__VSCMD_PREINIT_PATH="
set "VSCMD_VER="
set "INCLUDE="
set "LIB="
set "LIBPATH="

set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" set "VSWHERE=%ProgramFiles%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" (
    echo vswhere.exe not found. Install Visual Studio 2022 or newer with C++ x64 build tools. 1>&2
    exit /b 1
)

set "VSDIR="
for /f "usebackq delims=" %%I in (`call "%%VSWHERE%%" -latest -prerelease -products * -version "[17.0,)" -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do (
    if not defined VSDIR if exist "%%I\VC\Auxiliary\Build\vcvars64.bat" set "VSDIR=%%I"
)
if defined VSDIR goto have_vs
for /f "usebackq delims=" %%I in (`call "%%VSWHERE%%" -all -sort -prerelease -products * -version "[17.0,)" -property installationPath`) do (
    if not defined VSDIR if exist "%%I\VC\Auxiliary\Build\vcvars64.bat" set "VSDIR=%%I"
)
:have_vs
if not defined VSDIR (
    echo Visual Studio 2022 or newer with C++ x64 build tools not found. 1>&2
    exit /b 1
)

set "_PSE_VCPKG_ROOT=%VCPKG_ROOT%"
call "%VSDIR%\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
if defined _PSE_VCPKG_ROOT set "VCPKG_ROOT=%_PSE_VCPKG_ROOT%"
set "_PSE_VCPKG_ROOT="
if exist "%VSDIR%\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja\ninja.exe" set "PATH=%VSDIR%\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja;%PATH%"
if exist "%VSDIR%\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe" set "PATH=%VSDIR%\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin;%PATH%"
:run
%*
