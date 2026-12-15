@echo off
rem AH-TXN-1C focused offline tests (x64). Fake driver + fake inventory adapter only: no database, no server.
setlocal
cd /d "%~dp0..\..\.."
call "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat" >nul
set OUT=tmp\ah-cancel-consumer\
if not exist %OUT% mkdir %OUT%
set FLAGS=/nologo /std:c++17 /EHsc /MD /W3 /DWIN32 /DNOMINMAX /DFMT_HEADER_ONLY /DFMT_USE_WINDOWS_H=0 /D_CRT_SECURE_NO_WARNINGS /Isrc\common /Iwin32\external /Iwin32\external\mysql
cl %FLAGS% tools\tests\ah-cancel-consumer\ah_cancel_consumer_test.cpp src\map\utils\ah_cancel_consumer.cpp src\common\sql.cpp src\common\taskmgr.cpp /Fo%OUT% /Fe%OUT%ah_cancel_consumer_test.exe >%OUT%consumer_build.log || (type %OUT%consumer_build.log & exit /b 1)
%OUT%ah_cancel_consumer_test.exe || exit /b 1
cl %FLAGS% tools\tests\ah-cancel-consumer\ah_cancel_inventory_adapter_test.cpp /Fo%OUT%ad_ /Fe%OUT%ah_cancel_inventory_adapter_test.exe >%OUT%adapter_build.log || (type %OUT%adapter_build.log & exit /b 1)
%OUT%ah_cancel_inventory_adapter_test.exe || exit /b 1
rem the consumer must stay free of gameplay, inventory, delivery and native-driver references
findstr /i /c:"AddItem" /c:"charutils" /c:"pushPacket" /c:"CCharEntity" /c:"mysql_" /c:"char_inventory" /c:"delivery_box" /c:"char_vars" /c:"auction_house" src\map\utils\ah_cancel_consumer.cpp src\map\utils\ah_cancel_consumer.h >nul && (echo FORBIDDEN REFERENCE FOUND & exit /b 1) || echo scope-scan: no gameplay/native references
