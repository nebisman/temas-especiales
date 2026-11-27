@echo off
rem Doble clic para instalar OpenPLC Runtime v3 (pide permisos de administrador).
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0instalar_openplc_v3.ps1" %*
