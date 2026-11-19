@echo on
setlocal EnableDelayedExpansion
@echo on
echo ==================== GED Server Session ====================
set SMALLWORLD_GIS=\\gis-dev\GNM5361\core
set ALIAS_PATH=\\gis-dev\Development\GED_Product\config\gis_aliases
set ENVI_PATH=\\gis-dev\Development\GED_Product\config\environment.bat
call %ENVI_PATH% 
@echo on
SET SW_UNIQUE_SESSION_IDENTIFIER=Bulk_Consumer_Mapping_Session

set ALIAS_NAME=ged_eo_open
set LOGIN_NAME=root/goa_rapdrp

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

set load_file_name=SW_SESSION_%USERNAME_SAFE%_%DATESTAMP%_%TIMESTAMP%.log
set SW_LOG_DIR=\\gis-dev\Development\GED_Logs\Bulk_Consumer_Mapping_Logs\%DATESTAMP%
set SW_LOG=%SW_LOG_DIR%\%load_file_name%
mkdir "%SW_LOG_DIR%"

SET SW_MSF_STARTUP_MAGIK=\\gis-dev\Development\GED_Product\modules\functional_modules\ged_bulk_consumer_mapped_data\source\bulk_consumer_mapping_startup.magik

runalias -a %ALIAS_PATH% %ALIAS_NAME% -cli -login %LOGIN_NAME% >> %SW_LOG%
 