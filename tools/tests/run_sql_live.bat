@echo off
rem Live qualification against a DISPOSABLE MariaDB (see docs/slices/ah-txn-1a/qualification).
rem Usage: run_sql_live.bat <db_port> <proxy_port> <password_file>
setlocal
cd /d "%~dp0..\.."
call "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat" >nul
set OUT=tmp\ah-txn-1a\
set FLAGS=/nologo /std:c++17 /EHsc /MD /W3 /DWIN32 /DNOMINMAX /DFMT_HEADER_ONLY /DFMT_USE_WINDOWS_H=0 /D_CRT_SECURE_NO_WARNINGS /Isrc\common /Iwin32\external /Iwin32\external\mysql
cl %FLAGS% tools\tests\sql_live_qual_test.cpp src\common\sql.cpp src\common\taskmgr.cpp /Fo%OUT% /Fe%OUT%live_test.exe lib64\libmariadb64.lib ws2_32.lib >%OUT%live_build.log || (type %OUT%live_build.log & exit /b 1)
set PATH=%CD%;%PATH%
py -3 tools\tests\sql_live_qual.py %OUT%live_test.exe %1 %2 %3 docs\slices\ah-txn-1a\qualification
