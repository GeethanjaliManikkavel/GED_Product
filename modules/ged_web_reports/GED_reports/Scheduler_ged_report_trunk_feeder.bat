
setlocal EnableDelayedExpansion
echo ==================== GED Report Session ====================

set SMALLWORLD_GIS=\\gis-dev\GNM5361\core
set ALIAS_PATH=\\gis-dev\Development\GED_Product\config\gis_aliases
set ENVI_PATH=\\gis-dev\Development\GED_Product\config\environment.bat
call %ENVI_PATH%
@echo off

set ALIAS_NAME=ged_eo_open
set LOGIN_NAME=root/goa_rapdrp
set APPLICATION_NAME=sweo_wm_dm_user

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

:: --- Build final date/time strings ---
REM set DATESTAMP=%DD%_%MM%_%YYYY%
REM set TIMESTAMP=%hh%_%MIN%_%SS%

set DATESTAMP=!DD!_!MM!_!YYYY!
set TIMESTAMP=!hh!_!MIN!_!SS!

:: --- Build log file name and directory ---
set load_file_name=GED_Report_Trunk_Feeder_%DATESTAMP%_%TIMESTAMP%.log
set SW_LOG_DIR=\\gis-dev\Development\GED_Logs\Web_Report_Logs\GED_Reports\%DATESTAMP%
set SW_LOG=%SW_LOG_DIR%\%load_file_name%
mkdir "%SW_LOG_DIR%"
SET SW_MSF_STARTUP_MAGIK=\\gis-dev\Development\GED_Product\modules\ged_web_reports\GED_reports\magik_scheduler_code_trunk_feeder.magik

rem set SYNC_LOG=\\cp-gisapp-prd\Development\cpdl_gis\launch\logs\job_server\%load_file_name%
rem echo Sync Log Path --> %SYNC_LOG%

rem %SMALLWORLD_GIS%\bin\x86\gis.exe -a %ALIAS_PATH% -e %ENVI_PATH% %ALIAS_NAME% -login %LOGIN_NAME% >> %SYNC_LOG%
rem runalias -a %ALIAS_PATH% %ALIAS_NAME% -cli -login %LOGIN_NAME% -application %APPLICATION_NAME% >> %SYNC_LOG%

rem %SMALLWORLD_GIS%\bin\x86\gis.exe -a %ALIAS_PATH% -e %ENVI_PATH% %ALIAS_NAME% -login %LOGIN_NAME%
runalias -a %ALIAS_PATH% %ALIAS_NAME% -cli -login %LOGIN_NAME% >> %SW_LOG%