@echo off
rem Run one command inside the Visual Studio x64 C++ environment.
rem   msvc.bat cmake --build <dir>
rem Finds the newest Visual Studio (Build Tools count) that has the x64 C++
rem toolset through vswhere, which every Visual Studio installer ships, so no
rem machine's path is written here.
set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" (echo msvc.bat: vswhere.exe not found; install Visual Studio 2022 Build Tools with "Desktop development with C++" & exit /b 1)
set "VSROOT="
for /f "usebackq delims=" %%i in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VSROOT=%%i"
if not defined VSROOT (echo msvc.bat: no Visual Studio with the x64 C++ toolset found & exit /b 1)
call "%VSROOT%\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
%*
