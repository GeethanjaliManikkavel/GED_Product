@echo off
setlocal EnableDelayedExpansion
echo ==================== Job Server Session ====================

set SMALLWORLD_GIS=\\gis-dev\GNM5361\core
set ALIAS_PATH=\\gis-dev\Development\GED_Product\config\gis_aliases
set ENVI_PATH=\\gis-dev\Development\GED_Product\config\environment.bat
call %ENVI_PATH%

set ALIAS_NAME=ged_job_open
set LOGIN_NAME=GED_JOB
set APPLICATION_NAME=sweo_wm_dm_user

:: ---- Closing time (24-hour HH:MM). The session is closed at this time (after live jobs
:: ---- reach 0) and the bat ends. A new session is started ONLY by Task Scheduler at the
:: ---- scheduled start time. If the bat starts after this time of day, the closing time
:: ---- is the NEXT day (e.g. start 08:00, close 07:50 = next morning). ----
set STOP_TIME=09:55

:: ---- Stop-request file watched by the Magik session (path must match the Magik code) ----
set JOB_STOP_FILE=\\gis-dev\Development\GED_Product\launch\GED_JOB\batch\job_server.stop

:: ---- Safety cap: after the stop request, wait at most this many minutes for the Magik
:: ---- side to see live_job_count = 0 and exit, then force kill. ----
set MAX_WAIT_MIN=180

:: ---- After the Magik side removes the stop file (live jobs = 0), the session gets this
:: ---- many seconds to exit by itself, then it is force killed. ----
set EXIT_GRACE_SEC=15


:: ---- Start the session ----
call :KILL_SLEEPER
call :SET_LOG
del "!JOB_STOP_FILE!" 2>nul
echo [%date% %time%] Starting job server session (alias !ALIAS_NAME!), closing time !STOP_TIME! >> "!BAT_LOG!"
call :START_SESSION

:: ---- Wait until the next STOP_TIME (today if still ahead, otherwise tomorrow) ----
powershell -NoProfile -Command "$t=[datetime]'!STOP_TIME!'; if($t -le (Get-Date)){$t=$t.AddDays(1)}; Start-Sleep -Seconds ([int][math]::Ceiling(($t-(Get-Date)).TotalSeconds)+5)"

echo [%date% %time%] Closing time reached >> "!BAT_LOG!"

:: ---- Session is not running -> nothing to close, just finish ----
call :CHECK_RUNNING
if !errorlevel! EQU 0 goto NOT_RUNNING

:: ---- Session is running -> ask Magik to close it once live_job_count is 0 ----
echo [%date% %time%] Session is running, requesting graceful stop (Magik checks live jobs) >> "!BAT_LOG!"
echo stop > "!JOB_STOP_FILE!"

:: If the stop file could not be created, do not use the "file removed" shortcut below
set GRACE_ENABLED=1
if not exist "!JOB_STOP_FILE!" (
    set GRACE_ENABLED=0
    echo [%date% %time%] WARNING: could not create the stop file, waiting for the session to exit by itself >> "!BAT_LOG!"
)

set /a tries=0
set /a max_tries=!MAX_WAIT_MIN!*2

:WAITEXIT
powershell -NoProfile -Command "Start-Sleep -Seconds 30"
call :CHECK_RUNNING
if !errorlevel! EQU 0 goto CLOSED
:: The Magik side removes the stop file once live_job_count is 0
if !GRACE_ENABLED! EQU 1 if not exist "!JOB_STOP_FILE!" goto GRACE
set /a tries+=1
if !tries! LSS !max_tries! goto WAITEXIT

echo [%date% %time%] Session still running after !MAX_WAIT_MIN! minutes, force killing >> "!BAT_LOG!"
call :FORCE_KILL
goto CLOSED

:GRACE
echo [%date% %time%] Live jobs are 0 (stop file removed), allowing !EXIT_GRACE_SEC! seconds to exit >> "!BAT_LOG!"
powershell -NoProfile -Command "Start-Sleep -Seconds !EXIT_GRACE_SEC!"
call :CHECK_RUNNING
if !errorlevel! EQU 0 goto CLOSED
echo [%date% %time%] Session did not exit, force killing >> "!BAT_LOG!"
call :FORCE_KILL

:CLOSED
call :KILL_SLEEPER
del "!JOB_STOP_FILE!" 2>nul
echo [%date% %time%] Session closed. Bat finished, next start is by Task Scheduler >> "!BAT_LOG!"
endlocal
exit /b 0

:NOT_RUNNING
call :KILL_SLEEPER
echo [%date% %time%] Session was not running, nothing to close. Bat finished, next start is by Task Scheduler >> "!BAT_LOG!"
endlocal
exit /b 0


:: ---------------------------------------------------------------
:: Builds log file names for this session (one session log and one bat log per session).
:: The bat uses its own log because the running session keeps the session log file open.
:SET_LOG
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMddHHmmss"') do set ldt=%%i
set YYYY=!ldt:~0,4!
set MM=!ldt:~4,2!
set DD=!ldt:~6,2!
set hh=!ldt:~8,2!
set MIN=!ldt:~10,2!
set SS=!ldt:~12,2!
set DATESTAMP=!DD!_!MM!_!YYYY!
set TIMESTAMP=!hh!_!MIN!_!SS!
set load_file_name=JOB_SESSION_!DATESTAMP!_!TIMESTAMP!.log
set SW_LOG_DIR=\\gis-dev\Development\GED_Logs\Job_Server_Logs\!DATESTAMP!
set SW_LOG=!SW_LOG_DIR!\!load_file_name!
set BAT_LOG=!SW_LOG_DIR!\BAT_!load_file_name!
if not exist "!SW_LOG_DIR!" mkdir "!SW_LOG_DIR!"
exit /b 0

:: ---------------------------------------------------------------
:: Starts the job server in its own window. The PowerShell sleeper keeps stdin open.
:START_SESSION
start "Job Server" cmd /c "powershell -NoProfile -Command Start-Sleep -Seconds 90000 | runalias -a !ALIAS_PATH! !ALIAS_NAME! -cli -login !LOGIN_NAME! >> !SW_LOG! 2>&1"
exit /b 0

:: ---------------------------------------------------------------
:: Sets errorlevel 1 if the session is running, 0 if it is not.
:CHECK_RUNNING
powershell -NoProfile -Command "if (Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like '*!ALIAS_NAME!*' -and $_.ProcessId -ne $PID }) { exit 1 } else { exit 0 }"
exit /b %errorlevel%

:: ---------------------------------------------------------------
:: Force closes the Smallworld session and its launcher window.
:FORCE_KILL
powershell -NoProfile -Command "Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like '*!ALIAS_NAME!*' -and $_.ProcessId -ne $PID } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }"
exit /b 0

:: ---------------------------------------------------------------
:: Closes the stdin keep-alive sleeper.
:KILL_SLEEPER
powershell -NoProfile -Command "Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like '*Start-Sleep -Seconds 90000*' -and $_.ProcessId -ne $PID } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }"
exit /b 0