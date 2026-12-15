@echo off
rem AH-TXN-1C live runtime qualification (x64). build = compile client only; run <out_dir> --execute-authorized.
setlocal
cd /d "%~dp0..\..\.."
call "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat" >nul
set OUT=tmp\ah-cancel-consumer\
if not exist %OUT% mkdir %OUT%
set FLAGS=/nologo /std:c++17 /EHsc /MD /W3 /DWIN32 /DNOMINMAX /DFMT_HEADER_ONLY /DFMT_USE_WINDOWS_H=0 /D_CRT_SECURE_NO_WARNINGS /Isrc\common /Iwin32\external /Iwin32\external\mysql
cl %FLAGS% tools\tests\ah-cancel-consumer\ah_cancel_consumer_live_test.cpp src\map\utils\ah_cancel_consumer.cpp src\common\sql.cpp src\common\taskmgr.cpp /Fo%OUT% /Fe%OUT%ah_cancel_consumer_live.exe lib64\libmariadb64.lib ws2_32.lib >%OUT%live_build.log || (type %OUT%live_build.log & exit /b 1)
set PATH=%CD%;%PATH%
echo live client built: %OUT%ah_cancel_consumer_live.exe
if "%1"=="build" exit /b 0
py -3 tools\tests\ah-cancel-consumer\ah_cancel_consumer_live.py %OUT%ah_cancel_consumer_live.exe %2 %3
