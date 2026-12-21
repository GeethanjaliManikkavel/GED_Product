@echo on
setlocal EnableDelayedExpansion
@echo on
echo ==================== GED Server Session ====================
set SMALLWORLD_GIS=\\gis-dev\GNM5361\core
set ALIAS_PATH=\\gis-dev\Development\GED_Product\config\gis_aliases
set ENVI_PATH=\\gis-dev\Development\GED_Product\config\environment.bat
call %ENVI_PATH% 
@echo on

set ALIAS_NAME=ged_eo_web_tm_dsst_server
set STOP_TIME=09:55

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
set SW_LOG_DIR=\\gis-dev\Development\GED_Logs\DSST_Server_Logs\%DATESTAMP%
set SW_LOG=%SW_LOG_DIR%\%load_file_name%
mkdir "%SW_LOG_DIR%"

start "" /min powershell -NoProfile -WindowStyle Hidden -Command "$null='WATCH_DSST'; $t=[datetime]'!STOP_TIME!'; if($t -le (Get-Date)){$t=$t.AddDays(1)}; Start-Sleep -Seconds ([int][math]::Ceiling(($t-(Get-Date)).TotalSeconds)+5); Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like '*!ALIAS_NAME!*' -and $_.ProcessId -ne $PID } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }"

runalias -a %ALIAS_PATH% %ALIAS_NAME% -cli -login root/goa_rapdrp >> %SW_LOG%