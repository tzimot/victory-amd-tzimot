@echo off
rem Compares your last game sessions: the frame rate of the game's own frames and the switches that differed.
rem Keep it beside Compare-Runs.ps1 and VIctory Launcher.cmd. Extra arguments go to the script, e.g. -Runs 6 -LastSeconds 120
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Compare-Runs.ps1" %*
pause
