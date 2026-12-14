![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?logo=mysql&logoColor=white)
![MySQL Workbench](https://img.shields.io/badge/MySQL_Workbench-00758F?logo=mysql&logoColor=white)
# Base de datos de una ferretería

**Categoría:** Bases de datos (diseño e implementación)
**Contexto:** Bases de Datos I (INS377-01), proyecto final de ingeniería inversa, INTEC. Grupal, 5 integrantes. Caso del curso a partir de un libro de Excel 
**Herramientas:** MySQL, MySQL Workbench

## Problema
Un libro de Excel sin documentación ni validaciones duplicaba datos y no permitía responder preguntas básicas del negocio (ventas a crédito por mes, productos sin movimiento, margen real por artículo).

## Objetivo
Diseñar, normalizar e implementar una base de datos relacional en MySQL.

## Mi contribución
Fases de normalización.

## Solución técnica
- 28 problemas inventariados, 19 reglas de negocio y 9 supuestos.
- Normalización 1FN–3FN, desnormalizaciones justificadas y mejoras de diseño.
- Modelo relacional de tablas en MySQL y 10 consultas de negocio.

## Evidencias
- `diagramas/`: modelo E-R, etapas de normalización y modelo relacional
- `sql/`: esquema, triggers y datos [COMPLETAR: si no tienes el .sql, elimina esta línea]
- `consultas/`: las 10 consultas con sus resultados
- Diccionario de datos y documento del proyecto (versión pública)

## Resultados
El modelo responde lo que el Excel no podía. Por ejemplo, el margen con costo promedio difiere del último costo (RD$477.50 frente a RD$485.00 en el cemento gris), y la suma de ventas por vendedor (RD$316,250.92) coincide con la suma mensual.

## Limitaciones
- La nómina y el cumplimiento normativo (DGII, Ley 87-01) son mejoras, no requisitos del caso.
- El supuesto S2 (RNC y cédula en columnas separadas) no coincide con el modelo final (`numeroIdentificacion` + `tipoDocumento`).


## Cómo revisarlo
1. Instalar MySQL 8 y MySQL Workbench.
2. Ejecutar el script de `sql/`.
3. Correr las consultas de `consultas/` y comparar con los resultados documentados.
