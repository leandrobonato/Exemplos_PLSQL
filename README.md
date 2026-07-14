# Exemplos PL/SQL — Scripts de Administração Oracle

[![Oracle](https://img.shields.io/badge/Oracle-19c-F80000?logo=oracle&logoColor=white)](https://www.oracle.com/database/)
[![PL/SQL](https://img.shields.io/badge/PL%2FSQL-DBA%20Scripts-336791)](https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

Coletânea de scripts **PL/SQL** e utilitários voltados à **administração e manutenção de bancos de dados Oracle** (DBA). Cada script é independente, documentado e resolve uma tarefa real de operação: auditoria de erros, recriação de objetos inválidos e atualização de fuso horário (Time Zone / DST).

> 🎯 Repositório mantido como parte do meu portfólio técnico. O objetivo é demonstrar boas práticas em PL/SQL, uso de pacotes nativos do Oracle (`DBMS_DST`, `DBMS_METADATA`) e automação de rotinas de DBA.

---

## 📁 Estrutura

```
Exemplos_PLSQL/
├── scripts/
│   ├── auditoria/
│   │   └── captura_erros_sql.sql          # Trigger AFTER SERVERERROR + log de erros
│   ├── administracao/
│   │   └── recria_objetos_invalidos.sql   # Gera DDL para recriar objetos inválidos
│   └── timezone/
│       ├── atualiza_timezone.bat          # Copia arquivos e dispara o SQL (Windows)
│       ├── atualiza_timezone.sql          # Atualiza o Time Zone do banco (DBMS_DST)
│       ├── README.md                      # Instruções específicas do processo de TZ
│       └── dados/                         # Arquivos .dat da Oracle (não versionados)
├── .gitignore
├── LICENSE
└── README.md
```

---

## 📜 Scripts

### 🔍 Auditoria — `scripts/auditoria/captura_erros_sql.sql`
Cria a tabela `ERROS_SQL` e uma trigger de banco `AFTER SERVERERROR`. Toda vez que
qualquer sessão dispara um erro Oracle, é registrado o usuário, a mensagem completa
(todos os níveis da pilha de erro) e o comando SQL que originou a falha.

**Uso:**
```sql
sqlplus / as sysdba @scripts/auditoria/captura_erros_sql.sql
```
**Consulta:**
```sql
SELECT datahora, usuario, msg_erro, stmt_erro
  FROM erros_sql
 ORDER BY datahora DESC;
```
Conceitos: `AFTER SERVERERROR`, `ORA_SERVER_ERROR_MSG`, `ORA_SQL_TXT`, `ORA_LOGIN_USER`.

---

### 🛠️ Administração — `scripts/administracao/recria_objetos_invalidos.sql`
Percorre `DBA_OBJECTS` procurando objetos com status `INVALID` e gera, via
`DBMS_METADATA.GET_DDL`, um script com os comandos `DROP` + DDL de recriação, já
ordenados por dependência (*package body* → *package* → *procedure* → *function* →
*view* → *trigger*). Ideal após migrações, patches ou upgrades.

**Uso:**
```sql
sqlplus system/senha @scripts/administracao/recria_objetos_invalidos.sql
-- Informe o schema alvo (ex.: HR) ou ALL para todos.
```
O script produz `recria_objetos_gerado.sql`. **Revise antes de executar**, pois ele contém comandos `DROP`.

Conceitos: `DBMS_METADATA.GET_DDL`, cursores, tratamento de exceção, `SPOOL`, variáveis de substituição.

---

### 🌍 Time Zone — `scripts/timezone/`
Automatiza a atualização da versão de Time Zone (DST) do banco Oracle usando o
pacote `DBMS_DST`, seguindo o fluxo oficial `PREPARE → UPGRADE → END`. Inclui um
`.bat` que copia os arquivos de fuso da Oracle para o `ORACLE_HOME` e dispara o SQL.

📖 Consulte [`scripts/timezone/README.md`](scripts/timezone/README.md) para o passo a passo completo.

> ⚠️ Este processo executa `SHUTDOWN` / `STARTUP UPGRADE` — **derruba o banco**. Rode apenas em janela de manutenção e com backup.

---

## ⚙️ Requisitos

- Oracle Database **11g ou superior** (scripts testados em **19c**)
- Cliente **SQL\*Plus** ou **SQLcl**
- Privilégios de DBA (`SYS` / `SYSTEM`) para os scripts de administração e time zone

---

## ⚠️ Aviso

Estes scripts executam operações sensíveis de banco (DDL, `DROP`, `SHUTDOWN`).
Teste sempre em ambiente de homologação antes de aplicar em produção e mantenha backups.
Fornecidos "como estão", sem garantias (ver [LICENSE](LICENSE)).

---

## 👤 Autor

**Leandro Miozzo Bonato**
[GitHub @leandrobonato](https://github.com/leandrobonato)

Licenciado sob os termos da [Licença MIT](LICENSE).
