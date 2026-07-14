# Atualização de Time Zone (DST) — Oracle

Automatiza a atualização da versão de Time Zone do banco Oracle com o pacote
`DBMS_DST`, seguindo o fluxo oficial de *upgrade* (`BEGIN_PREPARE` →
`BEGIN_UPGRADE` → `UPGRADE_DATABASE` → `END_UPGRADE`).

## Arquivos

| Arquivo | Descrição |
|---|---|
| `atualiza_timezone.bat` | Copia os arquivos de fuso para o `ORACLE_HOME` e dispara o SQL (Windows). |
| `atualiza_timezone.sql` | Executa o *upgrade* do Time Zone via `DBMS_DST`. |
| `dados/` | Arquivos `.dat` de timezone distribuídos pela Oracle. **Não versionados** (ver abaixo). |

## Pré-requisitos: os arquivos de dados

Os arquivos `.dat` (`timezone_*.dat`, `timezlrg_*.dat`) **não ficam neste repositório**
por serem distribuídos pela Oracle e pesarem ~30 MB. Para obtê-los:

1. Baixe o *Time Zone File* correspondente à versão desejada (ex.: DSTv40) pelo
   patch da Oracle no [My Oracle Support](https://support.oracle.com) (nota Doc ID 412160.1)
   ou copie-os de um `ORACLE_HOME` que já os contenha (`$ORACLE_HOME/oracore/zoneinfo`).
2. Coloque todos os `.dat` dentro da pasta `dados/` (ao lado deste README).

## Como executar (Windows)

1. Edite `atualiza_timezone.bat` e ajuste a variável `ORACLE_HOME` para a sua instalação.
2. Garanta que os arquivos `.dat` estejam em `dados/`.
3. Execute o `.bat` como Administrador. Ele copia os arquivos para
   `%ORACLE_HOME%\oracore\zoneinfo` e, após confirmação, roda `atualiza_timezone.sql`.

## Ajustando a versão de DST

O script mira **DSTv40**. Para outra versão, altere o número em duas chamadas
dentro de `atualiza_timezone.sql`:

```sql
EXEC DBMS_DST.BEGIN_PREPARE(40);
...
EXEC DBMS_DST.BEGIN_UPGRADE(40);
```

## ⚠️ Atenção

O script executa `SHUTDOWN IMMEDIATE` e `STARTUP UPGRADE` — **o banco fica
indisponível durante o processo**. Execute apenas em **janela de manutenção** e
com **backup** válido. Confira as tabelas `SYS.DST$ERROR_TABLE` e
`SYS.DST$TRIGGER_TABLE` ao final para tratar eventuais falhas.
