@echo off
rem AH-TXN-1B live runtime qualification (x64). Default = plan only. The disposable-DB campaign
rem runs only with the 3rd argument --execute-authorized (owner authorization required first).
rem   run_ah_cancel_live.bat build            -> compile the live client only (no database)
rem   run_ah_cancel_live.bat plan             -> print the plan
rem   run_ah_cancel_live.bat run <out_dir> --execute-authorized
setlocal
cd /d "%~dp0..\..\.."
call "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat" >nul
set OUT=tmp\ah-cancel-txn\
if not exist %OUT% mkdir %OUT%
if "%1"=="plan" (py -3 tools\tests\ah-cancel-txn\ah_cancel_live.py x y & exit /b 0)
set FLAGS=/nologo /std:c++17 /EHsc /MD /W3 /DWIN32 /DNOMINMAX /DFMT_HEADER_ONLY /DFMT_USE_WINDOWS_H=0 /D_CRT_SECURE_NO_WARNINGS /Isrc\common /Iwin32\external /Iwin32\external\mysql
cl %FLAGS% tools\tests\ah-cancel-txn\ah_cancel_live_test.cpp src\map\utils\ah_cancel_repository.cpp src\common\sql.cpp src\common\taskmgr.cpp /Fo%OUT% /Fe%OUT%ah_cancel_live.exe lib64\libmariadb64.lib ws2_32.lib >%OUT%live_build.log || (type %OUT%live_build.log & exit /b 1)
set PATH=%CD%;%PATH%
echo live client built: %OUT%ah_cancel_live.exe
if "%1"=="build" exit /b 0
py -3 tools\tests\ah-cancel-txn\ah_cancel_live.py %OUT%ah_cancel_live.exe %2 %3
