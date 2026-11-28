@echo off
setlocal DisableDelayedExpansion
cd /d "%~dp0"
title Windows 11 Local AI Storage Auditor (v1.2)

:START
cls
echo ====================================================================
echo   WINDOWS 11 LOCAL AI STORAGE AUDITOR (v1.2)
echo   (Strictly Read-Only ^| Ollama, HuggingFace, Whisper, PyTorch, pip)
echo ====================================================================
echo.
set "outDir=%~dp0."
set "extraDir="
set /p "extraDir=Optional extra folder to scan (or press Enter to scan defaults only): "
if not defined extraDir goto :RUN_DEFAULT
set "extraDir=%extraDir:"=%"
if "%extraDir%"=="" goto :RUN_DEFAULT
if "%extraDir:~-1%"=="\" set "extraDir=%extraDir:~0,-1%"
if "%extraDir%"=="" goto :RUN_DEFAULT
echo.
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0Audit-AI-Storage.ps1" -OutputFolder "%outDir%" -ExtraPaths "%extraDir%"
goto :DONE

:RUN_DEFAULT
echo.
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0Audit-AI-Storage.ps1" -OutputFolder "%outDir%"

:DONE
echo.
pause
goto START