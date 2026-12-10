@echo off
rem ============================================================
rem  SahyogCare launcher for Windows
rem  Keep this file in the SahyogCare project folder (the folder
rem  that contains server, client and database), then double-click it.
rem ============================================================
setlocal
title SahyogCare
cd /d "%~dp0"

if not exist "server\package.json" goto notproject
if not exist "client\package.json" goto notproject
if not exist "database\schema.sql" goto notproject

:menu
cls
echo ============================================================
echo   SahyogCare - Age Care Home Platform
echo ============================================================
echo.
echo   1. First-time setup   install packages, enter the PostgreSQL
echo                         password, create the database, build the website
echo   2. Start SahyogCare   build the website, start the server, open browser
echo   3. Rebuild website    only needed after changing React code
echo   4. Reset database     ERASES all data and loads the demo data again
echo   5. Exit
echo.
set "choice="
set /p "choice=Type a number from 1 to 5 and press Enter: "
if "%choice%"=="1" goto setup
if "%choice%"=="2" goto start
if "%choice%"=="3" goto build
if "%choice%"=="4" goto reset
if "%choice%"=="5" goto end
echo.
echo Please type 1, 2, 3, 4 or 5.
pause
goto menu

rem ------------------------------------------------------------
:notproject
echo.
echo [ERROR] This file must be in the SahyogCare project folder,
echo         the folder that contains server, client and database.
echo         Current folder: %cd%
pause
goto end

rem ------------------------------------------------------------
:checknode
where node >nul 2>nul
if errorlevel 1 goto nonode
node -e "process.exit(Number(process.versions.node.split('.')[0]) >= 18 ? 0 : 1)"
if errorlevel 1 goto oldnode
exit /b 0

:nonode
echo.
echo [ERROR] Node.js is not installed.
echo         Install Node.js version 18 or newer from https://nodejs.org
echo         then run this launcher again.
exit /b 1

:oldnode
echo.
echo [ERROR] Node.js is too old. Install version 18 or newer from https://nodejs.org
exit /b 1

rem ------------------------------------------------------------
:setup
call :checknode
if errorlevel 1 goto menu_pause

echo.
echo [1/5] PostgreSQL password
echo       Type the password you chose for the PostgreSQL user "postgres"
echo       when you installed PostgreSQL. The text is visible while you type.
:askpw
set "PG_PW="
set /p "PG_PW=PostgreSQL password: "
if "%PG_PW%"=="" goto askpw

echo.
echo [2/5] Writing server\.env ...
node server\writeEnv.js
if errorlevel 1 goto failed

echo.
echo [3/5] Installing packages (the first time this can take a few minutes) ...
call npm install --prefix server --no-audit --no-fund
if errorlevel 1 goto failed
call npm install --prefix client --no-audit --no-fund
if errorlevel 1 goto failed

echo.
echo [4/5] Creating the database and tables ...
node server\setupDb.js
if errorlevel 1 goto failed

echo.
echo [5/5] Building the website ...
call npm run build
if errorlevel 1 goto failed

echo.
echo ============================================================
echo   Setup complete. Choose 2 in the menu to start SahyogCare.
echo ============================================================
echo.
echo   Demo logins:
echo     Admin    admin@sahyogcare.np          password admin123
echo     Nurse    nurse.ramesh@sahyogcare.np   password nurse123
echo     Patient  patient.bishnu@example.np    password patient123
echo.
pause
goto menu

rem ------------------------------------------------------------
:start
call :checknode
if errorlevel 1 goto menu_pause
if not exist "server\.env" goto notsetup
if not exist "server\node_modules" goto notsetup
if not exist "client\node_modules" goto notsetup

netstat -ano | findstr /R /C:":4000 .*LISTENING" >nul 2>nul
if not errorlevel 1 goto alreadyrunning

echo.
echo Building the website from the current code (a few seconds) ...
call npm run build
if errorlevel 1 goto failed

echo.
echo Starting the server in a new window named "SahyogCare server".
echo Keep that window open while you use SahyogCare.
echo To stop SahyogCare, close that window.
start "SahyogCare server" /D "%~dp0server" cmd /k npm start
call :waitforserver
start "" "http://localhost:4000"
pause
goto menu

:alreadyrunning
echo.
echo SahyogCare is already running on port 4000. Opening the website.
echo To restart it, close the "SahyogCare server" window first.
start "" "http://localhost:4000"
pause
goto menu

:waitforserver
rem Wait up to about 30 seconds for the server to answer (curl ships with Windows 10 and 11).
set /a tries=0
:waitloop
set /a tries+=1
curl.exe -s -o nul http://localhost:4000/health >nul 2>nul
if not errorlevel 1 exit /b 0
if %tries% GEQ 30 exit /b 0
timeout /t 1 /nobreak >nul
goto waitloop

rem ------------------------------------------------------------
:build
call :checknode
if errorlevel 1 goto menu_pause
if not exist "client\node_modules" goto notsetup
echo.
call npm run build
if errorlevel 1 goto failed
echo.
echo Website rebuilt. If SahyogCare is running, refresh the browser page (Ctrl+F5).
pause
goto menu

rem ------------------------------------------------------------
:reset
call :checknode
if errorlevel 1 goto menu_pause
if not exist "server\.env" goto notsetup
echo.
echo WARNING: this ERASES all SahyogCare data (residents, shifts,
echo          service requests, payments, notes) and loads the demo data again.
echo.
set "confirm="
set /p "confirm=Type YES in capital letters to continue, or press Enter to cancel: "
if not "%confirm%"=="YES" goto cancelled
node server\setupDb.js --reset
if errorlevel 1 goto failed
echo.
echo Database erased and demo data loaded again.
pause
goto menu

:cancelled
echo.
echo Cancelled. Nothing was changed.
pause
goto menu

rem ------------------------------------------------------------
:notsetup
echo.
echo [ERROR] SahyogCare is not set up yet. Choose 1 in the menu first.
pause
goto menu

:failed
echo.
echo [ERROR] A step failed. The message above explains why.
echo         Fix the problem and then try the same menu option again.
pause
goto menu

:menu_pause
pause
goto menu

:end
endlocal
exit /b 0
