@echo off
setlocal
pushd "%~dp0" || exit /b 1
if not defined FPGRARS_EXE if exist "fpgrars.exe" set "FPGRARS_EXE=%~dp0fpgrars.exe"
if not defined FPGRARS_EXE set "FPGRARS_EXE=%USERPROFILE%\Downloads\pessoa3-bloquinhos\fpgrars.exe"
if not exist "%FPGRARS_EXE%" (
    echo FPGRARS nao encontrado em "%FPGRARS_EXE%".
    echo Coloque o fpgrars.exe nesta pasta, ajuste o caminho em jogar.bat ou defina FPGRARS_EXE.
    popd
    exit /b 1
)
"%FPGRARS_EXE%" "src\main.s"
set "RESULTADO=%ERRORLEVEL%"
popd
exit /b %RESULTADO%
