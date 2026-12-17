-- ========================================================================================
-- ARCHIVO: SQL/03_actividad3_modo_recuperacion.sql
-- EVALUACION: Evaluacion Integral / Evaluacion Final (EF - Sesion 16)
-- AUTOR: Mauricio Rojas Arias (@chunchope)
-- OBJETIVO: Actividad 3 - Verificacion del modo de recuperacion inicial, cambio justificado
--           al modo COMPLETO (FULL), respaldo base y prueba de respaldo del Log.
-- ========================================================================================

USE master;
GO

-- 1. VERIFICACION DEL MODO DE RECUPERACION ANTES DEL CAMBIO
SELECT
    name                AS BaseDeDatos,
    recovery_model_desc AS ModoRecuperacion_ANTES,
    state_desc          AS Estado
FROM sys.databases
WHERE name = 'NovaMarket';
GO

-- 2. CONFIGURACION AL MODO DE RECUPERACION COMPLETO (FULL)
-- Justificacion: NovaMarket gestiona operaciones comerciales criticas (pedidos, stock y
-- precios). El modo FULL permite respaldar el registro de transacciones (BACKUP LOG) y
-- recuperar la base de datos hasta un punto especifico en el tiempo (point-in-time),
-- minimizando la perdida de ventas ante un fallo o un DELETE/UPDATE erroneo.
ALTER DATABASE NovaMarket
SET RECOVERY FULL;
GO

-- 3. VERIFICACION DEL MODO DE RECUPERACION DESPUES DEL CAMBIO
SELECT
    name                AS BaseDeDatos,
    recovery_model_desc AS ModoRecuperacion_DESPUES,
    state_desc          AS Estado
FROM sys.databases
WHERE name = 'NovaMarket';
GO

-- 4. INICIO DE CADENA DE RECUPERACION FULL (BACKUP FULL + BACKUP LOG)
-- Nota tecnica: Al cambiar de SIMPLE a FULL, SQL Server exige ejecutar primero un
-- Backup Completo para iniciar la cadena de registros antes de permitir BACKUP LOG.
DECLARE @RutaBackup  NVARCHAR(260) = CAST(SERVERPROPERTY('InstanceDefaultBackupPath') AS NVARCHAR(260));
DECLARE @ArchivoFull NVARCHAR(400);
DECLARE @ArchivoLog  NVARCHAR(400);

IF RIGHT(@RutaBackup, 1) <> '\'
    SET @RutaBackup = @RutaBackup + '\';

SET @ArchivoFull = @RutaBackup + 'NovaMarket_Full_EF.bak';
SET @ArchivoLog  = @RutaBackup + 'NovaMarket_Log_EF.trn';

BACKUP DATABASE NovaMarket
TO DISK = @ArchivoFull
WITH FORMAT,
     INIT,
     NAME = N'NovaMarket - Backup Full Base Modo FULL (EF)',
     STATS = 10;

BACKUP LOG NovaMarket
TO DISK = @ArchivoLog
WITH INIT,
     NAME = N'NovaMarket - Backup Log Transacciones (EF)',
     STATS = 10;

RESTORE VERIFYONLY FROM DISK = @ArchivoLog;
GO

-- 5. EVIDENCIA EN MSDB DE LA CADENA DE RESPALDOS (FULL + LOG)
SELECT TOP 5
    bs.database_name      AS BaseDeDatos,
    bs.recovery_model     AS ModoRecuperacion,
    CASE bs.type
        WHEN 'D' THEN 'FULL (Completo)'
        WHEN 'I' THEN 'DIFFERENTIAL (Diferencial)'
        WHEN 'L' THEN 'LOG (Transacciones)'
    END                   AS TipoBackup,
    bs.backup_finish_date AS FechaFinalizacion,
    bmf.physical_device_name AS ArchivoFisico
FROM msdb.dbo.backupset bs
INNER JOIN msdb.dbo.backupmediafamily bmf
    ON bs.media_set_id = bmf.media_set_id
WHERE bs.database_name = 'NovaMarket'
ORDER BY bs.backup_finish_date DESC;
GO