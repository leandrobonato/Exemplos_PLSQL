@ECHO OFF
CHCP 65001 > NUL
SETLOCAL

:: ============================================================================
:: atualiza_timezone.bat
:: Copia os arquivos de fuso horario (DSTv40) para o ORACLE_HOME e dispara o
:: script SQL de atualizacao do Time Zone do banco (DBMS_DST).
::
:: Antes de executar, ajuste a variavel ORACLE_HOME para o seu ambiente.
:: Os arquivos .dat de timezone devem estar na pasta "dados" ao lado deste .bat.
:: ============================================================================

:: Pasta onde este script e os arquivos de timezone estao (raiz deste .bat)
SET "TIMEZONE=%~dp0"

:: Diretorio da instalacao do Oracle (ORACLE_HOME)
SET "ORACLE_HOME=D:\Databases\Setup"

CLS
ECHO.
ECHO +++++++++++++++++++++++++++++++++++++++++++++++++++
ECHO + COPIANDO ARQUIVOS DE TIMEZONE
ECHO +++++++++++++++++++++++++++++++++++++++++++++++++++
COPY /Y "%TIMEZONE%dados\*" "%ORACLE_HOME%\oracore\zoneinfo"

CLS
ECHO.
ECHO +++++++++++++++++++++++++++++++++++++++++++++++++++
ECHO + ARQUIVOS DE TIMEZONE COPIADOS
ECHO +++++++++++++++++++++++++++++++++++++++++++++++++++
TIMEOUT /T 3 > NUL

ECHO.
ECHO +++++++++++++++++++++++++++++++++++++++++++++++++++
ECHO + PRESSIONE ENTER PARA PROSSEGUIR COM A ATUALIZACAO
ECHO +++++++++++++++++++++++++++++++++++++++++++++++++++
ECHO.
PAUSE

SQLPLUS /NOLOG @"%TIMEZONE%atualiza_timezone.sql"

ENDLOCAL
