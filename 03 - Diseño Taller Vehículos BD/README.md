![SQL Server](https://img.shields.io/badge/SQL_Server-CC2927?logo=microsoftsqlserver&logoColor=white)
# Base de datos de un taller de vehículos

**Categoría:** Bases de datos (diseño)
**Contexto:** Bases de Datos I (INS377-01), Caso Práctico #3, INTEC. Grupal, 5 integrantes. El enunciado y los datos los proporcionó el docente.
**Herramientas:** modelado entidad-relación y diagramas relacionales

## Problema
Un taller necesitaba registrar clientes, vehículos, órdenes de servicio, mecánicos y repuestos, y emitir el total de cada orden (repuestos + mano de obra + ITBIS 18 %), además del historial de cada vehículo.

## Objetivo
Diseñar y normalizar la base de datos a partir de 19 reglas de negocio.

## Mi contribución
Fases de Normalización

## Solución técnica
Del modelo E-R inicial (5 entidades) a 3FN, con catálogos para estado, especialidad, marca, modelo y falla; luego desnormalización, opciones de mejora y modelo relacional.

## Evidencias
`diagramas/`: 7 diagramas (E-R, 1FN, 2FN, 3FN, desnormalizado, opciones de mejora y modelo relacional) y el documento del caso.

## Resultados
Modelo relacional completo y coherente con las reglas del negocio.

## Limitaciones
- Es solo diseño documental: no se implementó en un gestor de bases de datos.
- Las reglas 8, 16 y 19 (fechas, existencia no negativa y cálculo de totales) no se documentaron como restricciones.
- Mejoras como la facturación y los totales derivados son propuestas, no requisitos del caso.

## Aprendí
El precio y la tarifa aplicados son atributos requeridos por las reglas y no una redundancia. Hoy los incluiría desde el modelo normalizado.

## Cómo revisarlo
Abrir los diagramas de `diagramas/` en orden y compararlos con las reglas del negocio del documento.
