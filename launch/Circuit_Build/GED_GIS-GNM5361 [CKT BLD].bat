@echo on
setlocal EnableDelayedExpansion
@echo on
echo ==================== GED Server Session ====================
set SMALLWORLD_GIS=\\gis-dev\GNM5361\core
set ALIAS_PATH=\\gis-dev\Development\GED_Product\config\gis_aliases
set ENVI_PATH=\\gis-dev\Development\GED_Product\config\environment.bat
call %ENVI_PATH% 
@echo on
SET SW_UNIQUE_SESSION_IDENTIFIER=Circuit_Build_Session

set ALIAS_NAME=ged_eo_open
set LOGIN_NAME=root/goa_rapdrp


REM :: --- Get datetime in consistent format (YYYYMMDDhhmmss) ---
REM for /f "skip=1 tokens=1" %%i in ('wmic os get localdatetime') do (
    REM set ldt=%%i
    REM goto :gotDate
REM )
REM :gotDate

:: --- Extract parts from WMIC output ---
REM set YYYY=%ldt:~0,4%
REM set MM=%ldt:~4,2%
REM set DD=%ldt:~6,2%
REM set hh=%ldt:~8,2%
REM set MIN=%ldt:~10,2%
REM set SS=%ldt:~12,2%

:: --- Get datetime in consistent format (YYYYMMDDhhmmss) using PowerShell ---
REM wmic feature is deprecated in latest windows version, so used powershell command for timestamp
for /f %%i in ('
    powershell -NoProfile -Command "Get-Date -Format yyyyMMddHHmmss"
') do set ldt=%%i

set YYYY=!ldt:~0,4!
set MM=!ldt:~4,2!
set DD=!ldt:~6,2!
set hh=!ldt:~8,2!
set MIN=!ldt:~10,2!
set SS=!ldt:~12,2!

set DATESTAMP=!DD!_!MM!_!YYYY!
set TIMESTAMP=!hh!_!MIN!_!SS!

set "USERNAME_SAFE=%USERNAME:.=_%"

:: --- Build log file name and directory ---
set load_file_name=SW_SESSION_%USERNAME_SAFE%_%DATESTAMP%_%TIMESTAMP%.log
set SW_LOG_DIR=\\gis-dev\Development\GED_Logs\Circuit_Build_Logs\%DATESTAMP%
set SW_LOG=%SW_LOG_DIR%\%load_file_name%
mkdir "%SW_LOG_DIR%"
SET SW_MSF_STARTUP_MAGIK=\\gis-dev\Development\GED_Product\modules\functional_modules\ged_circuit_build\source\circuit_build_startup.magik

rem START /HIGH %SMALLWORLD_GIS%\bin\x86\gis.exe -a %ALIAS_PATH% -e %ENVI_PATH% %ALIAS_NAME% >> %SW_LOG%

runalias -a %ALIAS_PATH% %ALIAS_NAME% -cli -login %LOGIN_NAME% >> %SW_LOG%
rem -login %LOGIN_NAME%

rem pause 