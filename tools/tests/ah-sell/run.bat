@echo off
cd /d "%~dp0..\..\.."
call "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat" >nul
if not exist tmp\ah-sell mkdir tmp\ah-sell
cl /nologo /std:c++17 /EHsc /Isrc\map tools\tests\ah-sell\ah_listing_rules_test.cpp /Fotmp\ah-sell\ /Fetmp\ah-sell\t.exe >tmp\ah-sell\build.log || (type tmp\ah-sell\build.log ^& exit /b 1)
tmp\ah-sell\t.exe
