# 🛒 Proyecto NovaMarket — Evaluación Integral / Final (EF)

![SQL Server](https://img.shields.io/badge/SQL_Server-CC2927?style=for-the-badge&logo=microsoft-sql-server&logoColor=white)
![T-SQL](https://img.shields.io/badge/T--SQL-0078D4?style=for-the-badge&logo=microsoft&logoColor=white)
![ISIL](https://img.shields.io/badge/ISIL-Curso_4606-00529B?style=for-the-badge)

- **Evaluación:** Evaluación Integral — Sesión 16 (40%)
- **Curso:** 4606 - Programación Avanzada de Base de Datos
- **Institución:** ISIL - Educación Superior
- **Caso aplicado:** NovaMarket (Administración de clientes, productos y pedidos en SQL Server)
- **Docente:** Wilder Julio Espinoza Bravo
- **Repositorio GitHub:** [Programacion-Avanzada-DB-EF](https://github.com/GustavoRonaldinho67/Programacion-Avanzada-DB-EF)

---

## 👥 Integrantes y Roles del Equipo

| Integrante                          | Usuario GitHub                                                 | Rol y Participación en EF                                                                                                                                                                                                                                                                                                   |
| :---------------------------------- | :------------------------------------------------------------- | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Gustavo Ronaldo Muñoz Izquierdo** | [@GustavoRonaldinho67](https://github.com/GustavoRonaldinho67) | **Actividades 1 y 2:** Diagnóstico de tablas y objetos de `NovaMarket`, identificación de riesgos, diseño de estrategia de backups, ejecución mediante asistente gráfico SSMS y T-SQL (Full y Diferencial) y evidencias 1–4.                                                                                                |
| **Mauricio Rojas Arias**            | [@chunchope](https://github.com/chunchope)                     | **Actividades 3 y 4 + QA & Integración:** Comparativa y configuración del modo de recuperación `FULL` con respaldo de Log, simulación de contingencia (`DELETE`/`UPDATE`), restauración encadenada (`FULL + DIFF + LOG`), consultas de verificación integral, estandarización QA de scripts y consolidación de `README.md`. |

---

## 📂 Estructura del Repositorio

```text
/
├── README.md
├── SQL/
│   ├── 00_esquema_y_datos_base.sql
│   ├── 01_actividad1_diagnostico.sql
│   ├── 02_actividad2_backups.sql
│   ├── 03_actividad3_modo_recuperacion.sql
│   └── 04_actividad4_contingencia_restauracion.sql
└── Evidencias/
    ├── Evidencia_01_Diagnostico_NovaMarket.png
    ├── Evidencia_02_Backup_Full_Asistente.png
    ├── Evidencia_03_Backup_Full_TSQL.png
    ├── Evidencia_04_Backup_Diferencial_TSQL.png
    ├── Evidencia_05_Modo_Recuperacion_Full.png
    ├── Evidencia_06_Contingencia_Simulada.png
    └── Evidencia_07_Restauracion_y_Verificacion.png
```

---

## 🏢 Descripción del Problema Organizacional

La organización **NovaMarket** depende de su base de datos en Microsoft SQL Server para administrar su catálogo de productos, stock, clientes y pedidos comerciales. Aunque el sistema cuenta con restricciones de integridad, funciones reutilizables, un desencadenante de auditoría y controles de acceso implementados en sesiones previas, la operación sigue expuesta a incidentes críticos (fallos de hardware/software, comandos `DELETE`/`UPDATE` mal ejecutados, malware o desastres) que pueden ocasionar pérdida parcial o total de datos e interrupción del servicio.

---

## 🎯 Objetivo

Diseñar, implementar y comprobar una solución integral de **administración, respaldo, selección de modo de recuperación y restauración verificable** en Microsoft SQL Server (priorizando las sesiones 14 y 15 e integrando los componentes clave de las sesiones 1 a 13) que garantice la continuidad operativa e integridad de `NovaMarket` frente a una contingencia simulada.

---

## 🛠️ Desarrollo y Estrategia del Equipo

El equipo articuló la Evaluación Final en cuatro fases progresivas y reproducibles:

1. **Diagnóstico y mapeo de riesgos (Sesión 14 + S01–S13):** inventario de tablas, volumen de datos y objetos programables existentes, identificando qué información requiere protección y cómo los controles previos complementan (pero no reemplazan) a los respaldos.
2. **Estrategia de copias de seguridad (Sesión 14):** definición de una política combinada **Completo (semanal) + Diferencial (diario) + Log de transacciones (periódico)**, implementada tanto mediante el asistente gráfico de SSMS como por scripts T-SQL portables con verificación `RESTORE VERIFYONLY`.
3. **Selección del modo de recuperación (Sesión 15):** evaluación comparativa de los modos **Completo (`FULL`)**, **Registro Masivo (`BULK_LOGGED`)** y **Sencillo (`SIMPLE`)**, migrando la base de datos de `SIMPLE` a `FULL` para habilitar la recuperación a un punto en el tiempo.
4. **Simulación de contingencia y restauración (Sesión 15):** ejecución controlada de un incidente (`DELETE` masivo en `DetallePedido` y `UPDATE` sin `WHERE` en `Producto`), restauración encadenada (`NORECOVERY` → `NORECOVERY` → `RECOVERY`) y validación integral del estado recuperado.

---

## 💻 Solución Propuesta (Detalle Técnico por Actividad)

### 📌 Actividad 1 — Diagnóstico Integral y Riesgos Organizacionales (`SQL/01_actividad1_diagnostico.sql`)

#### Mapa de componentes SQL Server integrados

| Componente                               | Objetos en `NovaMarket`                                                                                           | Aporte a la solución integral                                                                           |
| :--------------------------------------- | :---------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------ |
| **Modelo físico e integridad (S01–S04)** | `Cliente`, `Categoria`, `Producto`, `Pedido`, `DetallePedido`, `HistorialPrecioProducto` (PK, FK, UNIQUE, CHECK). | Evita datos huérfanos, precios negativos, stocks negativos y estados de pedido inválidos.               |
| **Automatización (S11)**                 | `trg_HistorialPrecioProducto` (`AFTER UPDATE`).                                                                   | Audita automáticamente cada modificación de `PrecioLista` usando `deleted` e `inserted`.                |
| **Reutilización (S12)**                  | `fn_PrecioActualProducto` (escalar) y `fn_ProductosPorCategoria` (tabla).                                         | Centraliza el cálculo del precio vigente y consultas filtradas por categoría en el servidor.            |
| **Seguridad y acceso (S13)**             | Roles bajo privilegios mínimos y segregación de deberes.                                                          | Reduce el riesgo de modificaciones no autorizadas o eliminaciones accidentales por perfiles operativos. |

#### Matriz de riesgos identificados (Sesión 14) y mitigación

| Riesgo                                                    | Impacto en `NovaMarket`                                       | Respuesta de la estrategia                                                        |
| :-------------------------------------------------------- | :------------------------------------------------------------ | :-------------------------------------------------------------------------------- |
| **Fallos de hardware** (disco dañado, falla del servidor) | Pérdida de archivos `.mdf` / `.ldf` e indisponibilidad total. | Respaldos externos (Full + Diferencial + Log) fuera del disco principal.          |
| **Fallos de software / SO**                               | Corrupción de páginas de datos o caídas del motor SQL Server. | Restauración verificada mediante `RESTORE VERIFYONLY` y cadena de respaldos.      |
| **`DELETE` / `UPDATE` incorrectos**                       | Pérdida masiva de pedidos o alteración de precios y stock.    | Modo `FULL` + restauración encadenada al estado previo al error.                  |
| **Virus / Ransomware**                                    | Cifrado o destrucción de la base de datos local.              | Copias de seguridad almacenadas en ubicación separada con acceso restringido.     |
| **Desastres físicos** (incendio, corte eléctrico severo)  | Pérdida del servidor local completo.                          | Política de retención y resguardo externo para reconstrucción total del servicio. |

---

### 📌 Actividad 2 — Estrategia de Copias de Seguridad (`SQL/02_actividad2_backups.sql`)

- **Qué se respalda:** base de datos completa `NovaMarket` (esquema, datos de clientes, productos, stock, pedidos, detalles, historial de precios y objetos programables).
- **Métodos implementados:**
  1. **Asistente gráfico de SSMS** (_Tareas → Realizar copia de seguridad_): generación del respaldo completo inicial.
  2. **Scripts T-SQL portables:** uso de `SERVERPROPERTY('InstanceDefaultBackupPath')` para generar `NovaMarket_Full_EF.bak` (`WITH FORMAT, INIT`) y `NovaMarket_Diferencial_EF.bak` (`WITH DIFFERENTIAL, INIT`), validando ambos archivos con `RESTORE VERIFYONLY` y auditando su registro en `msdb.dbo.backupset`.

| Tipo de Backup                        | Frecuencia                      | Archivo generado                | Justificación técnica                                                                            |
| :------------------------------------ | :------------------------------ | :------------------------------ | :----------------------------------------------------------------------------------------------- |
| **Completo (`FULL`)**                 | Semanal (domingos)              | `NovaMarket_Full_EF.bak`        | Línea base íntegra de toda la base de datos para reconstrucción total.                           |
| **Diferencial (`DIFFERENTIAL`)**      | Diario (al cierre)              | `NovaMarket_Diferencial_EF.bak` | Guarda solo los cambios desde el último Full, reduciendo tiempo de backup y espacio en disco.    |
| **Registro de Transacciones (`LOG`)** | Cada 1–2 horas (en modo `FULL`) | `NovaMarket_Log_EF.trn`         | Protege las ventas confirmadas entre diferenciales y controla el crecimiento del archivo `.ldf`. |

---

### 📌 Actividad 3 — Selección del Modo de Recuperación (`SQL/03_actividad3_modo_recuperacion.sql`)

#### Cuadro comparativo de los modos de recuperación (Sesión 15)

| Criterio                                 | Sencillo (`SIMPLE`)                                     | Registro Masivo (`BULK_LOGGED`)                                 | Completo (`FULL`) — **Elegido**                                                                |
| :--------------------------------------- | :------------------------------------------------------ | :-------------------------------------------------------------- | :--------------------------------------------------------------------------------------------- |
| **Backup de Log (`BACKUP LOG`)**         | No permitido (el log se trunca automáticamente).        | Permitido, pero con registro mínimo en operaciones masivas.     | Sí, registro completo de todas las transacciones.                                              |
| **Recuperación a un punto en el tiempo** | No disponible.                                          | Limitada (no es posible si hubo operaciones masivas en el log). | **Sí (Point-in-Time Recovery)**.                                                               |
| **Exposición a pérdida de datos**        | Alta (se pierde todo desde el último Full/Diferencial). | Media (riesgo ante fallos en operaciones masivas).              | **Mínima / Nula** si se respalda el log periódicamente.                                        |
| **Implicancia operativa**                | Menor administración y menor uso de disco en el log.    | Útil solo temporalmente para cargas masivas (`BULK INSERT`).    | Requiere ejecutar `BACKUP LOG` periódicamente para truncar el log y evitar que llene el disco. |

#### Decisión técnica justificada

En el diagnóstico inicial (y en la evidencia del asistente), `NovaMarket` operaba en modo **`SIMPLE`**. Se decidió cambiarla explícitamente a **`FULL`** (`ALTER DATABASE NovaMarket SET RECOVERY FULL`) porque una organización comercial que registra pedidos, actualiza stock y audita precios **no puede permitirse perder las ventas del día** ante un fallo o un `DELETE`/`UPDATE` erróneo. Tras el cambio, se ejecutó un Backup Completo base y un `BACKUP LOG` verificado para iniciar correctamente la cadena de recuperación.

---

### 📌 Actividad 4 — Contingencia Simulada, Restauración y Verificación (`SQL/04_actividad4_contingencia_restauracion.sql`)

#### Procedimiento ejecutado

1. **Estado ANTES (Línea base):** se registró un cliente de control (`Documento = '79999999'`), se consultaron los conteos de tablas y los precios/stocks reales de `Producto`, y se ejecutó la cadena `FULL → DIFFERENTIAL → LOG`.
2. **Incidente controlado:** se simuló un error humano grave ejecutando `DELETE FROM dbo.DetallePedido` (0 registros restantes) y `UPDATE dbo.Producto SET PrecioLista = 1.00, Stock = 0` sin cláusula `WHERE`.
3. **Restauración encadenada:**
   - `ALTER DATABASE NovaMarket SET SINGLE_USER WITH ROLLBACK IMMEDIATE;`
   - `RESTORE DATABASE NovaMarket FROM DISK = ...Full... WITH NORECOVERY, REPLACE;`
   - `RESTORE DATABASE NovaMarket FROM DISK = ...Diferencial... WITH NORECOVERY;`
   - `RESTORE LOG NovaMarket FROM DISK = ...Log... WITH RECOVERY;`
   - `ALTER DATABASE NovaMarket SET MULTI_USER;`
4. **Verificación DESPUÉS:** se comprobó la recuperación al 100% de las tablas, el cliente de control, los precios/stocks originales y los objetos programables.

#### Matriz comparativa de validación (Antes vs. Contingencia vs. Después)

| Indicador verificado         |          Estado ANTES           |        Estado en CONTINGENCIA        |    Estado DESPUÉS (Restaurado)     |   Resultado   |
| :--------------------------- | :-----------------------------: | :----------------------------------: | :--------------------------------: | :-----------: |
| **Total en `Cliente`**       | 16 (incluye control `79999999`) |                  16                  |  16 (cliente de control intacto)   | ✅ Recuperado |
| **Total en `Producto`**      |               12                | 12 (precios en `1.00`, stock en `0`) |  12 (precios y stocks originales)  | ✅ Recuperado |
| **Total en `Pedido`**        |               40                |                  40                  |                 40                 | ✅ Recuperado |
| **Total en `DetallePedido`** |               80                |          **0 (eliminados)**          |               **80**               | ✅ Recuperado |
| **Objetos programables**     |     2 funciones + 1 trigger     |     Activos sobre datos dañados      | 2 funciones + 1 trigger operativos |  ✅ Íntegros  |

---

## ⚙️ Cómo Ejecutar y Revisar el Proyecto

### Requisitos previos

- Microsoft SQL Server (2019 o 2022 recomendado) y SQL Server Management Studio (SSMS).
- Permisos administrativos (`sysadmin` o `db_owner` + `db_backupoperator`) para crear respaldos, cambiar el modo de recuperación y restaurar la base de datos.

### Orden estricto de ejecución

1. `SQL/00_esquema_y_datos_base.sql` _(solo si la instancia no tiene creada `NovaMarket` aún)_.
2. `SQL/01_actividad1_diagnostico.sql` — Verifica tablas, objetos, conteos y modo de recuperación inicial.
3. `SQL/02_actividad2_backups.sql` — Ejecuta Backup Full + Diferencial, `RESTORE VERIFYONLY` y consulta `msdb`.
4. `SQL/03_actividad3_modo_recuperacion.sql` — Cambia el modo a `FULL`, valida en `sys.databases` y ejecuta Full + Log.
5. `SQL/04_actividad4_contingencia_restauracion.sql` — Simula el incidente, restaura la base y valida el estado recuperado.

---

## 📸 Evidencias de Ejecución

### Actividad 1 — Diagnóstico de `NovaMarket`

![Diagnóstico NovaMarket](Evidencias/Evidencia_01_Diagnostico_NovaMarket.png)

### Actividad 2 — Copias de Seguridad (Asistente SSMS y T-SQL)

![Backup Full Asistente](Evidencias/Evidencia_02_Backup_Full_Asistente.png)

![Backup Full T-SQL](Evidencias/Evidencia_03_Backup_Full_TSQL.png)

![Backup Diferencial T-SQL](Evidencias/Evidencia_04_Backup_Diferencial_TSQL.png)

### Actividad 3 — Configuración del Modo de Recuperación `FULL` y Backup de Log

![Modo Recuperacion Full](Evidencias/Evidencia_05_Modo_Recuperacion_Full.png)

### Actividad 4 — Contingencia Simulada, Restauración y Verificación Integral

![Contingencia Simulada](Evidencias/Evidencia_06_Contingencia_Simulada.png)

![Restauracion y Verificacion](Evidencias/Evidencia_07_Restauracion_y_Verificacion.png)

---

## 📌 Conclusiones

1. **Articulación integral:** las restricciones DDL, funciones, triggers y roles protegen la integridad operativa diaria, pero solo una estrategia formal de respaldos y recuperación garantiza la continuidad del negocio ante fallos graves o errores humanos masivos.
2. **Estrategia balanceada de backups:** combinar copias completas semanales, diferenciales diarias y respaldos de log periódicos equilibra el uso de almacenamiento, el tiempo de respaldo y la rapidez de recuperación.
3. **Importancia del modo `FULL`:** migrar de `SIMPLE` a `FULL` habilita la cadena de respaldos de log y permite recuperar la base ante incidentes de `DELETE`/`UPDATE` erróneos con mínima pérdida de información.
4. **Restauración comprobada:** un backup no verificado no garantiza continuidad; la simulación controlada y las consultas de validación antes/después demostraron una recuperación exacta del 100% de los datos y objetos de `NovaMarket`.

---
