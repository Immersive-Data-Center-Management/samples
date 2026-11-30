@echo off
rem Starts the demo backend (Keycloak, AAS, 3D models) in WSL. Keep the window open while you use it.
rem Started from PowerShell 7, cmd passes on its module path; Windows PowerShell then loads the wrong modules
set "PSModulePath="
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0shared\deploy\start_backend.ps1"
if errorlevel 1 (echo. & echo Start failed, see the error above. & pause)
