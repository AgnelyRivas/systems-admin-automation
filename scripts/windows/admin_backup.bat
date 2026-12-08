@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "origen=%SystemRoot%\System32\winevt\Logs\System.evtx"
set "destino=%SystemDrive%\Backup_Inteligente"
set "archivo=%destino%\System.evtx"
echo =======================================
echo COPIA DE SEGURIDAD DEL REGISTRO SYSTEM
echo =======================================
choice /C SN /M "Desea iniciar la copia de seguridad ahora?"
if errorlevel 3 goto ERROR_CHOICE
if errorlevel 2 goto CANCELAR
if errorlevel 1 goto COPIAR
goto ERROR_CHOICE
:COPIAR
if not exist "%origen%" (
    echo ERROR: No se encuentra el registro de origen.
    goto ERROR
)
if not exist "%destino%\." (
    echo Creando directorio de destino...
    md "%destino%"
    if errorlevel 1 goto ERROR
)
if exist "%archivo%" (
    echo ERROR: Ya existe una copia. No se sobrescribira.
    goto ERROR
)
copy /b /-y "%origen%" "%archivo%"
if errorlevel 1 goto ERROR
if not exist "%archivo%" goto ERROR
echo EXITO: El archivo se ha copiado.
pause
exit /b 0
:CANCELAR
echo Operacion cancelada por el administrador.
pause
exit /b 0
:ERROR_CHOICE
echo ERROR: No se pudo obtener una respuesta valida.
goto ERROR
:ERROR
echo ERROR: Copia no confirmada. Revise permisos, origen y destino.
pause
exit /b 1
