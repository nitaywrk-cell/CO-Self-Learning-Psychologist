@echo off
setlocal EnableDelayedExpansion
title Adaptive File-Based Learning System

set "APP_NAME=Adaptive File-Based Learning System"
set "VERSION=2.4.1"
set "DB=data_knowledge.csv"
set "CONFIG=config.ini"
set "STATS=data_stats.ini"
set "LOG=activity.log"
set "REPORT=learning_report.txt"
set "TMP=.tmp_runtime.txt"
set "BACKUP_DIR=backups"

if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"
call :bootstrap

:main
cls
call :banner
echo  [1] Interactive Question Mode
echo  [2] Teach New Knowledge
echo  [3] Search Knowledge Base
echo  [4] Training Simulation
echo  [5] Show Memory Database
echo  [6] Show Statistics
echo  [7] Export Learning Report
echo  [8] Create Backup
echo  [9] System Diagnostics
echo  [0] Exit
echo.
set /p "choice=Select module: "

if "%choice%"=="1" goto interactive
if "%choice%"=="2" goto teach
if "%choice%"=="3" goto search
if "%choice%"=="4" goto training
if "%choice%"=="5" goto database
if "%choice%"=="6" goto statistics
if "%choice%"=="7" goto report
if "%choice%"=="8" goto backup
if "%choice%"=="9" goto diagnostics
if "%choice%"=="0" goto exit_app
goto main

:banner
echo ============================================================
echo   %APP_NAME%
echo   Version: %VERSION%
echo   Storage: local flat-file memory engine
echo ============================================================
echo.
exit /b

:bootstrap
if not exist "%CONFIG%" (
    echo app_name=%APP_NAME%>"%CONFIG%"
    echo version=%VERSION%>>"%CONFIG%"
    echo confidence_threshold=65>>"%CONFIG%"
    echo auto_backup=true>>"%CONFIG%"
    echo learning_mode=adaptive>>"%CONFIG%"
    echo memory_decay=false>>"%CONFIG%"
)

if not exist "%DB%" (
    echo id,category,question,answer,confidence,uses,success,fail>>"%DB%"
    echo 1,greeting,hello,hello back,90,0,0,0>>"%DB%"
    echo 2,math,what is 2+2,4,95,0,0,0>>"%DB%"
    echo 3,identity,what are you,local batch learning demo,80,0,0,0>>"%DB%"
)

if not exist "%STATS%" (
    echo total_sessions=0>"%STATS%"
    echo total_questions=0>>"%STATS%"
    echo total_teach_events=0>>"%STATS%"
    echo total_searches=0>>"%STATS%"
    echo total_training_runs=0>>"%STATS%"
    echo total_backups=0>>"%STATS%"
    echo correct_predictions=0>>"%STATS%"
    echo wrong_predictions=0>>"%STATS%"
)

if not exist "%LOG%" (
    echo [%date% %time%] System log initialized>"%LOG%"
)

call :increment total_sessions
call :log "Boot sequence completed"
exit /b

:interactive
cls
call :banner
echo Interactive Question Mode
echo.
set /p "user_question=Question: "

if "%user_question%"=="" (
    echo Empty question ignored.
    pause
    goto main
)

call :increment total_questions
call :normalize "%user_question%"
set "normalized_question=%RETVAL%"
set "match_found=0"
set "best_id="
set "best_category="
set "best_question="
set "best_answer="
set "best_confidence=0"

for /f "skip=1 tokens=1,2,3,4,5,6,7,8 delims=," %%A in (%DB%) do (
    set "row_id=%%A"
    set "row_category=%%B"
    set "row_question=%%C"
    set "row_answer=%%D"
    set "row_confidence=%%E"

    call :normalize "%%C"
    set "candidate=!RETVAL!"

    if /i "!candidate!"=="!normalized_question!" (
        set "match_found=1"
        set "best_id=%%A"
        set "best_category=%%B"
        set "best_question=%%C"
        set "best_answer=%%D"
        set "best_confidence=%%E"
    )
)

echo.
if "%match_found%"=="1" (
    echo Match located in category: %best_category%
    echo Confidence score: %best_confidence%%%
    echo.
    echo Predicted answer:
    echo %best_answer%
    echo.
    set /p "feedback=Was this correct? yes/no: "

    if /i "%feedback%"=="yes" (
        call :increment correct_predictions
        call :adjust_record "%best_id%" success
        call :log "Correct prediction: %user_question%"
        echo Feedback saved as successful prediction.
    ) else (
        call :increment wrong_predictions
        call :adjust_record "%best_id%" fail
        echo.
        set /p "correct_answer=Correct answer: "
        call :add_knowledge "correction" "%user_question%" "%correct_answer%" "70"
        call :log "Correction learned for: %user_question%"
        echo Correction saved as new memory.
    )
) else (
    echo No exact memory found.
    echo The system will request supervision.
    echo.
    set /p "new_answer=Teach answer: "
    call :add_knowledge "user_taught" "%user_question%" "%new_answer%" "60"
    call :increment total_teach_events
    call :log "New supervised learning item: %user_question%"
    echo New knowledge saved.
)

pause
goto main

:teach
cls
call :banner
echo Manual Teaching Module
echo.
set /p "cat=Category: "
set /p "q=Question/key: "
set /p "a=Answer/value: "
set /p "conf=Initial confidence 1-100: "

if "%cat%"=="" set "cat=general"
if "%conf%"=="" set "conf=50"

call :add_knowledge "%cat%" "%q%" "%a%" "%conf%"
call :increment total_teach_events
call :log "Manual teaching event: %q%"
echo.
echo Knowledge inserted into memory store.
pause
goto main

:search
cls
call :banner
echo Knowledge Search Module
echo.
set /p "term=Search term: "
call :increment total_searches

echo.
echo Results:
echo ------------------------------------------------------------
set "count=0"

for /f "skip=1 tokens=1,2,3,4,5,6,7,8 delims=," %%A in (%DB%) do (
    echo %%B %%C %%D | find /i "%term%" >nul
    if not errorlevel 1 (
        set /a count+=1
        echo ID: %%A
        echo Category: %%B
        echo Question: %%C
        echo Answer: %%D
        echo Confidence: %%E%%
        echo Uses: %%F  Success: %%G  Fail: %%H
        echo ------------------------------------------------------------
    )
)

if "%count%"=="0" echo No matching records found.
call :log "Search performed: %term%"
pause
goto main

:training
cls
call :banner
echo Training Simulation
echo.
echo This module runs through known records and simulates reinforcement.
echo.
set /p "rounds=Number of training rounds: "
if "%rounds%"=="" set "rounds=1"

set /a r=0
:training_loop
set /a r+=1
echo.
echo Round %r% of %rounds%

for /f "skip=1 tokens=1,2,3,4,5,6,7,8 delims=," %%A in (%DB%) do (
    set /a simulated=!random! %% 100
    if !simulated! LSS %%E (
        echo [PASS] %%C
    ) else (
        echo [REVIEW] %%C
    )
)

if %r% LSS %rounds% goto training_loop

call :increment total_training_runs
call :log "Training simulation completed: %rounds% rounds"
echo.
echo Training simulation complete.
pause
goto main

:database
cls
call :banner
echo Memory Database
echo.
type "%DB%"
echo.
pause
goto main

:statistics
cls
call :banner
echo Runtime Statistics
echo.
type "%STATS%"
echo.
pause
goto main

:report
cls
call :banner
echo Exporting report...

echo ===========================================================>"%REPORT%"
echo Learning System Report>>"%REPORT%"
echo Generated: %date% %time%>>"%REPORT%"
echo ===========================================================>>"%REPORT%"
echo.>>"%REPORT%"
echo Configuration:>>"%REPORT%"
type "%CONFIG%">>"%REPORT%"
echo.>>"%REPORT%"
echo Statistics:>>"%REPORT%"
type "%STATS%">>"%REPORT%"
echo.>>"%REPORT%"
echo Knowledge Base:>>"%REPORT%"
type "%DB%">>"%REPORT%"
echo.>>"%REPORT%"
echo Recent Activity:>>"%REPORT%"
type "%LOG%">>"%REPORT%"

call :log "Report exported"
echo Report saved as %REPORT%
pause
goto main

:backup
cls
call :banner
set "stamp=%date:/=-%_%time::=-%"
set "stamp=%stamp: =_%"
copy "%DB%" "%BACKUP_DIR%\knowledge_%stamp%.csv" >nul
copy "%STATS%" "%BACKUP_DIR%\stats_%stamp%.ini" >nul
copy "%LOG%" "%BACKUP_DIR%\activity_%stamp%.log" >nul
call :increment total_backups
call :log "Backup created: %stamp%"
echo Backup completed in folder: %BACKUP_DIR%
pause
goto main

:diagnostics
cls
call :banner
echo System Diagnostics
echo.
echo Checking required files...
call :checkfile "%DB%"
call :checkfile "%CONFIG%"
call :checkfile "%STATS%"
call :checkfile "%LOG%"
echo.
echo Counting knowledge rows...
set "rows=0"
for /f "skip=1 delims=" %%A in (%DB%) do set /a rows+=1
echo Knowledge records: %rows%
echo.
echo Environment:
echo Computer: %COMPUTERNAME%
echo User: %USERNAME%
echo Date: %date%
echo Time: %time%
call :log "Diagnostics viewed"
pause
goto main

:checkfile
if exist "%~1" (
    echo [OK] %~1
) else (
    echo [MISSING] %~1
)
exit /b

:add_knowledge
set "new_cat=%~1"
set "new_q=%~2"
set "new_a=%~3"
set "new_conf=%~4"

call :next_id
set "new_id=%RETVAL%"

echo %new_id%,%new_cat%,%new_q%,%new_a%,%new_conf%,0,0,0>>"%DB%"
exit /b

:next_id
set "maxid=0"
for /f "skip=1 tokens=1 delims=," %%A in (%DB%) do (
    if %%A GTR !maxid! set "maxid=%%A"
)
set /a maxid+=1
set "RETVAL=%maxid%"
exit /b

:normalize
set "RETVAL=%~1"
set "RETVAL=%RETVAL:?=%"
set "RETVAL=%RETVAL:.=%"
set "RETVAL=%RETVAL:,=%"
set "RETVAL=%RETVAL:!=%"
exit /b

:adjust_record
set "target_id=%~1"
set "mode=%~2"

if exist "%TMP%" del "%TMP%"

for /f "tokens=1,2,3,4,5,6,7,8 delims=," %%A in (%DB%) do (
    if "%%A"=="id" (
        echo %%A,%%B,%%C,%%D,%%E,%%F,%%G,%%H>>"%TMP%"
    ) else (
        if "%%A"=="%target_id%" (
            set /a uses=%%F+1
            set /a success=%%G
            set /a fail=%%H
            set /a confidence=%%E

            if "%mode%"=="success" (
                set /a success+=1
                set /a confidence+=3
            )

            if "%mode%"=="fail" (
                set /a fail+=1
                set /a confidence-=8
            )

            if !confidence! GTR 100 set "confidence=100"
            if !confidence! LSS 1 set "confidence=1"

            echo %%A,%%B,%%C,%%D,!confidence!,!uses!,!success!,!fail!>>"%TMP%"
        ) else (
            echo %%A,%%B,%%C,%%D,%%E,%%F,%%G,%%H>>"%TMP%"
        )
    )
)

move /y "%TMP%" "%DB%" >nul
exit /b

:increment
set "inc_key=%~1"
set "tmpstats=.tmp_stats.ini"

if exist "%tmpstats%" del "%tmpstats%"

for /f "tokens=1,2 delims==" %%A in (%STATS%) do (
    if "%%A"=="%inc_key%" (
        set /a newval=%%B+1
        echo %%A=!newval!>>"%tmpstats%"
    ) else (
        echo %%A=%%B>>"%tmpstats%"
    )
)

move /y "%tmpstats%" "%STATS%" >nul
exit /b

:log
echo [%date% %time%] %~1>>"%LOG%"
exit /b

:exit_app
call :log "Application closed"
cls
echo Session ended.
endlocal
exit
