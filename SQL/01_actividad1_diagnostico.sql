-- ========================================================================================
-- ARCHIVO: SQL/01_actividad1_diagnostico.sql
-- EVALUACION: Evaluacion Integral / Evaluacion Final (EF - Sesion 16)
-- AUTORES: Gustavo Muñoz Izquierdo | Revision QA: Mauricio Rojas Arias
-- OBJETIVO: Actividad 1 - Diagnostico integral de tablas, objetos programables, volumen
--           de registros y configuracion actual de NovaMarket.
-- ========================================================================================

USE NovaMarket;
GO

-- 1. TABLAS EXISTENTES EN NOVAMARKET
SELECT
    name AS Tabla,
    create_date AS FechaCreacion
FROM sys.tables
ORDER BY name;
GO

-- 2. OBJETOS PROGRAMABLES EXISTENTES (Funciones, Triggers, Vistas, Procedimientos)
SELECT
    name AS NombreObjeto,
    type_desc AS TipoObjeto
FROM sys.objects
WHERE is_ms_shipped = 0
  AND type IN ('P', 'V', 'TR', 'FN', 'IF', 'TF')
ORDER BY type_desc, name;
GO

-- 3. VOLUMEN ACTUAL DE REGISTROS CRITICOS A PROTEGER
SELECT 'Categoria'               AS Entidad, COUNT(*) AS TotalRegistros FROM dbo.Categoria
UNION ALL
SELECT 'Cliente',                COUNT(*) FROM dbo.Cliente
UNION ALL
SELECT 'Producto',               COUNT(*) FROM dbo.Producto
UNION ALL
SELECT 'Pedido',                 COUNT(*) FROM dbo.Pedido
UNION ALL
SELECT 'DetallePedido',          COUNT(*) FROM dbo.DetallePedido
UNION ALL
SELECT 'HistorialPrecioProducto',COUNT(*) FROM dbo.HistorialPrecioProducto;
GO

-- 4. ESTADO Y MODELO DE RECUPERACION ACTUAL DE LA BASE DE DATOS
SELECT
    name                AS BaseDeDatos,
    state_desc          AS Estado,
    recovery_model_desc AS ModoRecuperacionActual,
    compatibility_level AS NivelCompatibilidad
FROM sys.databases
WHERE name = 'NovaMarket';
GO