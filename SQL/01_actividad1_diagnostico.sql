USE NovaMarket;
GO


--  ACTIVIDAD 1
-- DIAGNOSTICO DE LA BASE DE DATOS 


-- 1. TABLAS EXISTENTES
SELECT 
    name AS Tabla
FROM sys.tables
ORDER BY name;
GO

-- 2. OBJETOS PROGRAMABLES EXISTENTES
SELECT
    name AS NombreObjeto,
    type_desc AS TipoObjeto
FROM sys.objects
WHERE is_ms_shipped = 0
  AND type IN ('P','V','TR','FN','IF','TF')
ORDER BY type_desc, name;
GO