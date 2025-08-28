@ECHO OFF

::Diretório do bat onde está o arquivos TIMEZONE
set TIMEZONE=D:\Databases\ATUALIZA_TIMEZONE

::Diretório onde está a instalação do ORACLE_HOME
set ORACLE_HOME=D:\Databases\Setup


cls
@echo off
echo.
echo +++++++++++++++++++++++++++++++++++++++++++++++++++
echo + COPIANDO ARQUIVOS TIMEZONE
echo +++++++++++++++++++++++++++++++++++++++++++++++++++
copy /Y %TIMEZONE%\timezone\* %ORACLE_HOME%\oracore\zoneinfo
cls
@echo off
echo.
echo +++++++++++++++++++++++++++++++++++++++++++++++++++
echo + ARQUIVOS TIMEZONE COPIADOS
echo +++++++++++++++++++++++++++++++++++++++++++++++++++
TIMEOUT /T 3
echo.
echo +++++++++++++++++++++++++++++++++++++++++++++++++++
echo + ENTER PARA PROCEGUIR COM A ATUALIZAÇÃO
echo +++++++++++++++++++++++++++++++++++++++++++++++++++
echo.
pause
SQLPLUS /NOLOG @%TIMEZONE%\timezone.sql