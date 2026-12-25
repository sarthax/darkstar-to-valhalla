@echo off
rem Builds and runs the managed-SQL tests (x64). No database or server needed.
setlocal
cd /d "%~dp0..\.."
call "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat" >nul
if not exist tmp\ah-txn-1a mkdir tmp\ah-txn-1a
set OUT=tmp\ah-txn-1a\
set FLAGS=/nologo /std:c++17 /EHsc /MD /W3 /DWIN32 /DNOMINMAX /DFMT_HEADER_ONLY /DFMT_USE_WINDOWS_H=0 /D_CRT_SECURE_NO_WARNINGS /Isrc\common /Iwin32\external /Iwin32\external\mysql

cl %FLAGS% tools\tests\sql_transaction_test.cpp /Fo%OUT% /Fe%OUT%state_test.exe >%OUT%state_build.log || (type %OUT%state_build.log & exit /b 1)
cl %FLAGS% tools\tests\sql_managed_wrapper_test.cpp src\common\sql.cpp src\common\taskmgr.cpp /Fo%OUT% /Fe%OUT%wrapper_test.exe >%OUT%wrapper_build.log || (type %OUT%wrapper_build.log & exit /b 1)
%OUT%state_test.exe || exit /b 1
%OUT%wrapper_test.exe || exit /b 1
cl %FLAGS% tools\tests\sql_connector_probe.cpp /Fo%OUT% /Fe%OUT%probe.exe lib64\libmariadb64.lib ws2_32.lib >%OUT%probe_build.log || (type %OUT%probe_build.log & exit /b 1)
set PATH=%CD%;%PATH%
py -3 tools\tests\sql_connector_probe.py %OUT%probe.exe >%OUT%probe.log || (type %OUT%probe.log & exit /b 1)
findstr /b "PROBE ==" %OUT%probe.log
