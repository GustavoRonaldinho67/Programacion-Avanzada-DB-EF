-- ========================================================================================
-- ARCHIVO: SQL/02_actividad2_backups.sql
-- EVALUACION: Evaluacion Integral / Evaluacion Final (EF - Sesion 16)
-- AUTORES: Gustavo Muñoz Izquierdo | Revision QA: Mauricio Rojas Arias
-- OBJETIVO: Actividad 2 - Implementacion de la estrategia de copias de seguridad
--           (Backup Completo + Backup Diferencial) con verificacion de integridad.
-- ========================================================================================

USE master;
GO

-- Detecta automaticamente la carpeta predeterminada de backups de la instancia SQL Server
-- (evita errores de ruta fija al ejecutarse en distintos equipos).
DECLARE @RutaBackup  NVARCHAR(260) = CAST(SERVERPROPERTY('InstanceDefaultBackupPath') AS NVARCHAR(260));
DECLARE @ArchivoFull NVARCHAR(400);
DECLARE @ArchivoDiff NVARCHAR(400);

IF RIGHT(@RutaBackup, 1) <> '\'
    SET @RutaBackup = @RutaBackup + '\';

SET @ArchivoFull = @RutaBackup + 'NovaMarket_Full_EF.bak';
SET @ArchivoDiff = @RutaBackup + 'NovaMarket_Diferencial_EF.bak';

PRINT 'Ruta de respaldo detectada: ' + @RutaBackup;

-- 1. BACKUP COMPLETO DE NOVAMARKET (Frecuencia estrategica: Semanal)
BACKUP DATABASE NovaMarket
TO DISK = @ArchivoFull
WITH FORMAT,
     INIT,
     NAME = N'NovaMarket - Backup Completo Semanal (EF)',
     STATS = 10;

-- Verificacion de integridad del archivo de respaldo completo
RESTORE VERIFYONLY FROM DISK = @ArchivoFull;

-- 2. BACKUP DIFERENCIAL DE NOVAMARKET (Frecuencia estrategica: Diario)
BACKUP DATABASE NovaMarket
TO DISK = @ArchivoDiff
WITH DIFFERENTIAL,
     INIT,
     NAME = N'NovaMarket - Backup Diferencial Diario (EF)',
     STATS = 10;

-- Verificacion de integridad del archivo de respaldo diferencial
RESTORE VERIFYONLY FROM DISK = @ArchivoDiff;
GO

-- 3. CONSULTA DE AUDITORIA EN MSDB: HISTORIAL DE BACKUPS GENERADOS
SELECT TOP 5
    bs.database_name      AS BaseDeDatos,
    CASE bs.type
        WHEN 'D' THEN 'FULL (Completo)'
        WHEN 'I' THEN 'DIFFERENTIAL (Diferencial)'
        WHEN 'L' THEN 'LOG (Registro de Transacciones)'
    END                   AS TipoBackup,
    bs.backup_start_date  AS InicioBackup,
    bs.backup_finish_date AS FinBackup,
    CAST(bs.backup_size / 1024.0 / 1024.0 AS DECIMAL(10,2)) AS TamanoMB,
    bmf.physical_device_name AS ArchivoFisico
FROM msdb.dbo.backupset bs
INNER JOIN msdb.dbo.backupmediafamily bmf
    ON bs.media_set_id = bmf.media_set_id
WHERE bs.database_name = 'NovaMarket'
ORDER BY bs.backup_finish_date DESC;
GO