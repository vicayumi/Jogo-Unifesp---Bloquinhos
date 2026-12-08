@echo off
setlocal
pushd "%~dp0" || exit /b 1
if not defined FPGRARS_EXE if exist "fpgrars.exe" set "FPGRARS_EXE=%~dp0fpgrars.exe"
if not defined FPGRARS_EXE if exist "..\AOC\jogo-unifesp\fpgrars.exe" set "FPGRARS_EXE=%~dp0..\AOC\jogo-unifesp\fpgrars.exe"
if not defined FPGRARS_EXE goto :nao_encontrado
if not exist "%FPGRARS_EXE%" goto :nao_encontrado
"%FPGRARS_EXE%" "src\main.s"
set "RESULTADO=%ERRORLEVEL%"
popd
exit /b %RESULTADO%

:nao_encontrado
if defined FPGRARS_EXE echo Caminho informado: "%FPGRARS_EXE%".
echo FPGRARS nao encontrado. Coloque fpgrars.exe na pasta do jogo ou defina FPGRARS_EXE com o caminho completo.
popd
exit /b 1
