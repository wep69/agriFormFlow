@echo off
setlocal
pushd "%~dp0.." || exit /b 1
where Rscript.exe >nul 2>nul
if errorlevel 1 (
  echo Rscript.exe not found. Open a terminal with R on PATH, or run the R scripts directly.
  popd
  exit /b 1
)
Rscript.exe --vanilla tools\validate_release_11C.R %*
set "RC=%ERRORLEVEL%"
popd
exit /b %RC%
