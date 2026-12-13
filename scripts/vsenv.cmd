@echo off
rem Runs the given command inside a Visual Studio (2022+) developer environment (with Ninja on PATH).
rem Target architecture is controlled by PSE_ARCH (x64 or arm64; default: x64).
set "_PSE_ARCH=%PSE_ARCH%"
if "%_PSE_ARCH%"=="" set "_PSE_ARCH=x64"
if /i "%VSCMD_ARG_TGT_ARCH%"=="%_PSE_ARCH%" goto run
rem A stray quote in PATH breaks vcvars; an inherited environment for another arch would mix libraries.
set "PATH=%PATH:"=%"
set "__VSCMD_PREINIT_PATH="
set "VSCMD_VER="
set "VSCMD_ARG_TGT_ARCH="
set "VSCMD_ARG_HOST_ARCH="
set "INCLUDE="
set "LIB="
set "LIBPATH="

set "_PSE_VC_COMP=Microsoft.VisualStudio.Component.VC.Tools.x86.x64"
set "_PSE_VCVARS_ARG=x64"
if /i "%_PSE_ARCH%"=="arm64" (
    set "_PSE_VC_COMP=Microsoft.VisualStudio.Component.VC.Tools.ARM64"
    if /i "%PROCESSOR_ARCHITECTURE%"=="ARM64" (
        set "_PSE_VCVARS_ARG=arm64"
    ) else if /i "%PROCESSOR_ARCHITEW6432%"=="ARM64" (
        set "_PSE_VCVARS_ARG=arm64"
    ) else (
        set "_PSE_VCVARS_ARG=x64_arm64"
    )
)

set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" set "VSWHERE=%ProgramFiles%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" (
    echo vswhere.exe not found. Install Visual Studio 2022 or newer with C++ %_PSE_ARCH% build tools. 1>&2
    exit /b 1
)

set "VSDIR="
for /f "usebackq delims=" %%I in (`call "%%VSWHERE%%" -latest -prerelease -products * -version "[17.0,)" -requires %_PSE_VC_COMP% -property installationPath`) do (
    if not defined VSDIR if exist "%%I\VC\Auxiliary\Build\vcvarsall.bat" set "VSDIR=%%I"
)
if defined VSDIR goto have_vs
for /f "usebackq delims=" %%I in (`call "%%VSWHERE%%" -all -sort -prerelease -products * -version "[17.0,)" -property installationPath`) do (
    if not defined VSDIR if exist "%%I\VC\Auxiliary\Build\vcvarsall.bat" set "VSDIR=%%I"
)
:have_vs
if not defined VSDIR (
    echo Visual Studio 2022 or newer with C++ %_PSE_ARCH% build tools not found. 1>&2
    exit /b 1
)

set "_PSE_VCPKG_ROOT=%VCPKG_ROOT%"
call "%VSDIR%\VC\Auxiliary\Build\vcvarsall.bat" %_PSE_VCVARS_ARG% >nul || (
    if /i "%_PSE_VCVARS_ARG%"=="arm64" (
        call "%VSDIR%\VC\Auxiliary\Build\vcvarsall.bat" x64_arm64 >nul || exit /b 1
    ) else (
        exit /b 1
    )
)
if defined _PSE_VCPKG_ROOT set "VCPKG_ROOT=%_PSE_VCPKG_ROOT%"
set "_PSE_VCPKG_ROOT="
set "_PSE_VC_COMP="
set "_PSE_VCVARS_ARG="
if exist "%VSDIR%\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja\ninja.exe" set "PATH=%VSDIR%\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja;%PATH%"
if exist "%VSDIR%\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe" set "PATH=%VSDIR%\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin;%PATH%"
:run
set "_PSE_ARCH="
%*
