@echo off
cd /d "%~dp0"
where py >nul 2>&1
if errorlevel 1 (
  python build.py
) else (
  py -3 build.py
)
if errorlevel 1 (
  echo Build failed. Check the message above and your Python 3 installation.
  pause
  exit /b 1
)
echo Open the new place in dist using Roblox Studio.
pause
