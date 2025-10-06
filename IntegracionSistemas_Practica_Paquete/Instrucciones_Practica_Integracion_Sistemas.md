# Prueba Práctica — Asignatura: Integración de Sistemas
**Duración sugerida:** 150 minutos  
**Modalidad:** Individual o parejas (indicar en el acta)  
**Entorno recomendado:** Windows 10/11, SQL Server + SSIS (o alternativa en Python/ETL), Postman/HTTPie, Git

## Objetivo general
Diseñar y ejecutar un flujo de **integración extremo a extremo** que combine ingesta de datos (CSV + JSON), transformaciones/validaciones, persistencia en BD y exposición/consumo de servicios, con manejo de errores y evidencias.

---
## PARTE A — ETL de archivos CSV → Staging/DW (60 pts)
**Situación:** La empresa ficticia *TecnoParts* provee CSV de productos, clientes y órdenes. Debes cargarlos a *staging*, aplicar reglas de calidad y poblar un pequeño **Data Mart** (dimensiones + hecho).

**Requisitos mínimos:**
1. Ejecuta `sql/schema_integracion.sql` para crear tablas *stg_*, *dw_* y *stg_row_errors*.
2. Carga `products.csv`, `customers.csv`, `orders.csv` (hay filas inválidas a propósito).
3. Reglas de transformación:
   - `line_total = quantity * unit_price * (1 - discount)`
   - `order_month = YYYY-MM` derivado de `order_date`
   - Normalizar `customers.city` a MAYÚSCULAS
4. Lookups obligatorios: `orders.product_id` y `orders.customer_id`.  
   - **No encontrados** → redireccionar a `stg_row_errors` con motivo.
5. Población de `dw_dim_product`, `dw_dim_customer` y `dw_fact_sales` sin duplicados.
6. Métricas: filas leídas/escritas, errores y throughput.

**Evidencias:** capturas del *Control Flow* y *Data Flow*, logs/métricas, y consultas de verificación (TOP productos por monto/cantidad, errores por regla).

---
## PARTE B — Consumo de “API” (JSON) y fusión de datos (25 pts)
**Situación:** El área de apps expone datos en JSON. Proveemos **payloads de muestra** en `datasets/api/`. Debes **consumir y transformar** para enriquecer tu DW.

**Requisitos mínimos:**
1. Leer `users.json` y `orders.json` (mock) y preparar una tabla de staging `stg_api_orders` con las columnas:  
   `api_order_id, user_external_id, status, items_count, items_total, created_at`.
2. Mapear `user_external_id` con `dw_dim_customer.customer_id` (si coincide) y marcar `is_known_user` (0/1).
3. Insertar registros válidos en una tabla nueva `dw_fact_api_orders` (puedes crearla por analogía a `dw_fact_sales`).
4. Registrar inconsistencias en `stg_row_errors` (p. ej., `user_external_id` no mapeado, `created_at` inválida).

**Evidencias:** script/proceso de transformación (SSIS/Script Task/Python), consulta de conteos por `status` y porcentaje de `is_known_user`=1.

---
## PARTE C — Mensajería / Orquestación conceptual (15 pts)
**Situación:** Debes proponer cómo orquestarías el flujo con colas/eventos.

**Requisitos mínimos (documentar en tu informe):**
1. Dibuja un **diagrama simple** con productores/consumidores (p. ej., `DropZoneCSV` → `ETL.Ingest` → `DW.Loader` → `API.Enricher`).
2. Indica **patrones** aplicables: *Event Notification*, *Competing Consumers*, *Retry/Dead Letter*, *Outbox*.
3. Define **3 políticas** (ej.: reintentos exponenciales, idempotencia por `order_id`, trazabilidad con `correlation_id`).

**Evidencias:** ½ página de propuesta + diagrama (puede ser dibujo sencillo).

---
## Entregables (sube un ZIP final)
- `/evidencias/`: capturas de A y B, logs/métricas
- `/scripts/`: SQL y/o scripts usados (ETL o Python)
- `/informe.pdf` (máx. 2 págs.) con: decisiones, resultados, conclusiones (3) y recomendaciones (2)
- `/diagramas/`: diagramas de A y C

---
## Ponderación/Rúbrica
Ver `Rubrica_Practica_Integracion_Sistemas.csv` incluida en el paquete.

> **Tip:** Si no dispones de SSIS, puedes resolver A y B con **Python (pandas)** y cargar a SQL Server o SQLite, manteniendo las mismas reglas.

— © 2025 Integración de Sistemas
