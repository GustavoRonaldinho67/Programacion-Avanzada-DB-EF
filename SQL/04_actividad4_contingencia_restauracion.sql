-- ========================================================================================
-- ARCHIVO: SQL/04_actividad4_contingencia_restauracion.sql
-- EVALUACION: Evaluacion Integral / Evaluacion Final (EF - Sesion 16)
-- AUTOR: Mauricio Rojas Arias (@chunchope)
-- OBJETIVO: Actividad 4 - Contingencia simulada controlada (UPDATE/DELETE erroneos),
--           restauracion encadenada (FULL + DIFERENCIAL + LOG) y verificacion integral.
-- ========================================================================================

-- ========================================================================================
-- FASE 1: PREPARACION DE RESPALDOS Y ESTADO SALUDABLE ANTES DE LA CONTINGENCIA
-- ========================================================================================
USE NovaMarket;
GO

PRINT '===============================================================================';
PRINT ' FASE 1: ESTADO SALUDABLE ANTES DE LA CONTINGENCIA                             ';
PRINT '===============================================================================';

-- 1.1 Registramos una operacion comercial valida posterior al Backup Completo
-- para demostrar que el Backup Diferencial y el Backup de Log tambien se recuperan.
IF NOT EXISTS (SELECT 1 FROM dbo.Cliente WHERE Documento = '79999999')
BEGIN
    INSERT INTO dbo.Cliente (Documento, Nombre, Ciudad, Activo)
    VALUES ('79999999', 'Cliente Contingencia EF', 'Lima', 1);
END
GO

-- 1.2 Consultas de verificacion ANTES de la contingencia (Linea Base)
SELECT 'ANTES - Cliente'        AS Metrica, COUNT(*) AS Total FROM dbo.Cliente
UNION ALL
SELECT 'ANTES - Producto',                  COUNT(*) FROM dbo.Producto
UNION ALL
SELECT 'ANTES - Pedido',                    COUNT(*) FROM dbo.Pedido
UNION ALL
SELECT 'ANTES - DetallePedido',             COUNT(*) FROM dbo.DetallePedido;

SELECT TOP 5 ProductoID, Nombre, PrecioLista, Stock
FROM dbo.Producto
ORDER BY ProductoID;
GO

-- 1.3 Ejecutamos la cadena de respaldos limpia antes del incidente (FULL -> DIFF -> LOG)
USE master;
GO

DECLARE @RutaBackup  NVARCHAR(260) = CAST(SERVERPROPERTY('InstanceDefaultBackupPath') AS NVARCHAR(260));
DECLARE @ArchivoFull NVARCHAR(400);
DECLARE @ArchivoDiff NVARCHAR(400);
DECLARE @ArchivoLog  NVARCHAR(400);

IF RIGHT(@RutaBackup, 1) <> '\'
    SET @RutaBackup = @RutaBackup + '\';

SET @ArchivoFull = @RutaBackup + 'NovaMarket_Full_EF.bak';
SET @ArchivoDiff = @RutaBackup + 'NovaMarket_Diferencial_EF.bak';
SET @ArchivoLog  = @RutaBackup + 'NovaMarket_Log_EF.trn';

-- Backup Completo base
BACKUP DATABASE NovaMarket
TO DISK = @ArchivoFull
WITH FORMAT, INIT, NAME = N'NovaMarket - Full Pre-Contingencia', STATS = 10;

-- Backup Diferencial (incluye al cliente de control '79999999')
BACKUP DATABASE NovaMarket
TO DISK = @ArchivoDiff
WITH DIFFERENTIAL, INIT, NAME = N'NovaMarket - Diferencial Pre-Contingencia', STATS = 10;

-- Backup de Log de Transacciones
BACKUP LOG NovaMarket
TO DISK = @ArchivoLog
WITH INIT, NAME = N'NovaMarket - Log Pre-Contingencia', STATS = 10;
GO


-- ========================================================================================
-- FASE 2: SIMULACION CONTROLADA DE CONTINGENCIA (RIESGO: DELETE / UPDATE INCORRECTOS)
-- Escenario: Un operador ejecuta por error un DELETE masivo sobre DetallePedido y un
-- UPDATE sin clausula WHERE sobre Producto, corrompiendo precios y dejando stock en 0.
-- ========================================================================================
USE NovaMarket;
GO

PRINT '===============================================================================';
PRINT ' FASE 2: SIMULACION DE INCIDENTE (DELETE / UPDATE SIN WHERE)                   ';
PRINT '===============================================================================';

-- Incidente 1: Eliminacion accidental de todos los detalles de pedido
DELETE FROM dbo.DetallePedido;

-- Incidente 2: Actualizacion masiva erronea de precios y stock
UPDATE dbo.Producto
SET PrecioLista = 1.00,
    Stock = 0;

-- Evidencia del dano causado en la base de datos
SELECT 'CONTINGENCIA - Cliente'       AS Metrica, COUNT(*) AS Total FROM dbo.Cliente
UNION ALL
SELECT 'CONTINGENCIA - Producto',                 COUNT(*) FROM dbo.Producto
UNION ALL
SELECT 'CONTINGENCIA - Pedido',                   COUNT(*) FROM dbo.Pedido
UNION ALL
SELECT 'CONTINGENCIA - DetallePedido',            COUNT(*) FROM dbo.DetallePedido;

SELECT TOP 5 ProductoID, Nombre, PrecioLista, Stock
FROM dbo.Producto
ORDER BY ProductoID;
GO


-- ========================================================================================
-- FASE 3: PROCEDIMIENTO DE RESTAURACION ENCADENADA (FULL -> DIFERENCIAL -> LOG)
-- ========================================================================================
USE master;
GO

PRINT '===============================================================================';
PRINT ' FASE 3: EJECUTANDO RESTAURACION COMPLETA DE NOVAMARKET                        ';
PRINT '===============================================================================';

-- Pasamos la BD a SINGLE_USER para cerrar conexiones activas y evitar bloqueos
ALTER DATABASE NovaMarket
SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO

DECLARE @RutaBackup  NVARCHAR(260) = CAST(SERVERPROPERTY('InstanceDefaultBackupPath') AS NVARCHAR(260));
DECLARE @ArchivoFull NVARCHAR(400);
DECLARE @ArchivoDiff NVARCHAR(400);
DECLARE @ArchivoLog  NVARCHAR(400);

IF RIGHT(@RutaBackup, 1) <> '\'
    SET @RutaBackup = @RutaBackup + '\';

SET @ArchivoFull = @RutaBackup + 'NovaMarket_Full_EF.bak';
SET @ArchivoDiff = @RutaBackup + 'NovaMarket_Diferencial_EF.bak';
SET @ArchivoLog  = @RutaBackup + 'NovaMarket_Log_EF.trn';

-- Paso 1: Restaurar Backup Completo dejando la BD en estado de recuperacion (NORECOVERY)
RESTORE DATABASE NovaMarket
FROM DISK = @ArchivoFull
WITH NORECOVERY, REPLACE, STATS = 10;

-- Paso 2: Aplicar Backup Diferencial manteniendo estado NORECOVERY para aplicar el Log
RESTORE DATABASE NovaMarket
FROM DISK = @ArchivoDiff
WITH NORECOVERY, STATS = 10;

-- Paso 3: Aplicar Backup de Log y poner la base de datos en linea (RECOVERY)
RESTORE LOG NovaMarket
FROM DISK = @ArchivoLog
WITH RECOVERY, STATS = 10;
GO

-- Devolvemos la base de datos a modo multiusuario para reanudar el servicio
ALTER DATABASE NovaMarket
SET MULTI_USER;
GO


-- ========================================================================================
-- FASE 4: VERIFICACION INTEGRAL DESPUES DE LA RESTAURACION
-- ========================================================================================
USE NovaMarket;
GO

PRINT '===============================================================================';
PRINT ' FASE 4: VALIDACION INTEGRAL POST-RESTAURACION                                 ';
PRINT '===============================================================================';

-- 4.1 Validacion de conteos recuperados (deben coincidir al 100% con la Fase 1)
SELECT 'DESPUES - Cliente'        AS Metrica, COUNT(*) AS Total FROM dbo.Cliente
UNION ALL
SELECT 'DESPUES - Producto',                  COUNT(*) FROM dbo.Producto
UNION ALL
SELECT 'DESPUES - Pedido',                    COUNT(*) FROM dbo.Pedido
UNION ALL
SELECT 'DESPUES - DetallePedido',             COUNT(*) FROM dbo.DetallePedido;

-- 4.2 Validacion de precios y stocks originales restaurados
SELECT TOP 5 ProductoID, Nombre, PrecioLista, Stock
FROM dbo.Producto
ORDER BY ProductoID;

-- 4.3 Validacion del cliente de control insertado antes de la contingencia
SELECT ClienteID, Documento, Nombre, Ciudad
FROM dbo.Cliente
WHERE Documento = '79999999';

-- 4.4 Validacion de integridad de objetos programables (funciones y trigger activos)
SELECT
    name AS NombreObjeto,
    type_desc AS TipoObjeto
FROM sys.objects
WHERE is_ms_shipped = 0
  AND type IN ('TR', 'FN', 'IF', 'TF')
ORDER BY type_desc, name;
GO