# EF - Programación Avanzada de Base de Datos

 Repositorio GitHub

https://github.com/GustavoRonaldinho67/Programacion-Avanzada-DB-EF

## Caso: NovaMarket

## Actividad 1 - Diagnóstico integral y riesgos organizacionales

La base de datos `NovaMarket` permite administrar información relacionada con clientes, categorías, productos, pedidos y detalles de pedidos.

Actualmente cuenta con las tablas principales:

- `Cliente`
- `Categoria`
- `Producto`
- `Pedido`
- `DetallePedido`
- `HistorialPrecioProducto`

También se identificaron los siguientes objetos programables:

- `fn_PrecioActualProducto`: función escalar utilizada para obtener el precio actual de un producto.
- `fn_ProductosPorCategoria`: función de tipo tabla utilizada para consultar productos según su categoría.
- `trg_HistorialPrecioProducto`: trigger que registra automáticamente los cambios realizados en los precios de los productos.

### Información que requiere protección

La información más importante que se debe proteger es:

- Datos de clientes.
- Información de productos y precios.
- Stock disponible.
- Pedidos realizados.
- Detalles de pedidos.
- Historial de cambios de precios.

### Riesgos identificados

Los principales riesgos considerados son:

- Fallos de hardware que puedan afectar los archivos de la base de datos.
- Fallos de software o del sistema operativo.
- Uso incorrecto de instrucciones `UPDATE` o `DELETE`.
- Virus o software malicioso.
- Daños físicos o desastres que afecten al servidor.

Los objetos existentes ayudan a mantener organizada y controlada la información. Por ejemplo, el trigger permite conservar un historial de modificaciones en los precios y las funciones permiten reutilizar consultas y cálculos.

Sin embargo, estos objetos no reemplazan una estrategia de copias de seguridad, por lo que resulta necesario implementar respaldos que permitan recuperar la base ante una contingencia.

### Evidencia

Se realizó una consulta sobre los objetos existentes en `NovaMarket`, verificando las tablas, funciones y trigger actualmente implementados.

### Archivo

`01_actividad1_diagnostico.sql`

---

## Actividad 2 - Estrategia de copias de seguridad

Para proteger la información de `NovaMarket` se propone una estrategia basada principalmente en copias de seguridad completas y diferenciales.

### Backup completo

El backup completo almacena toda la base de datos y sus objetos.

Se propone realizar:

**Un backup completo cada semana.**

Este backup funciona como la copia principal desde la cual puede recuperarse completamente la base de datos.

### Backup diferencial

El backup diferencial almacena los cambios realizados desde el último backup completo.

Se propone realizar:

**Un backup diferencial cada día.**

Esto permite reducir el tiempo y espacio utilizado en comparación con realizar un backup completo diariamente.

### Estrategia propuesta

| Tipo de backup | Frecuencia | Objetivo |

| Completo | Una vez por semana | Conservar una copia completa de NovaMarket |
| Diferencial | Una vez al día | Guardar los cambios realizados desde el último backup completo |

Los backups deben conservarse durante un periodo definido y mantenerse, de ser posible, en una ubicación diferente al servidor donde funciona SQL Server.

También se recomienda comprobar periódicamente que los archivos de respaldo puedan utilizarse correctamente para restaurar la base.

### Implementación realizada

El backup completo fue realizado mediante el asistente gráfico de SQL Server Management Studio.

También se realizaron mediante T-SQL

- Backup completo.
- Backup diferencial.


`NovaMarket_Full_EF.bak`

`NovaMarket_Diferencial_EF.bak`

### Archivo

`02_actividad2_backups.sql`

---

## Responsable

**Gustavo - Actividades 1 y 2**