REM
REM Smallworld Product Windows Environment
REM Windows version of environment
REM
REM This file should not normally need to be edited by hand.
REM In any case, do not add anything other than simple SET, REM and
REM CALL lines, as it is read by the 'gis' command, not just by cmd.exe.
REM Note that the CALL statement can be used to call other batch files.
REM However these have the same restrictions on their contents. Also
REM the gis launcher program limits the CALL stack to be a maximum of 32
REM levels deep.
REM

set SW_MESSAGE_DB_DIR=\\gis-dev\GNM5361\smallworld_registry
set ENV_PATH=%SMALLWORLD_GIS%\config\environment.bat
CALL %ENV_PATH%

set JAVA_HOME=\\gis-dev\Development\GED_Product\jdk-17
set GED_GIS_PRODUCT=\\gis-dev\Development\GED_Product