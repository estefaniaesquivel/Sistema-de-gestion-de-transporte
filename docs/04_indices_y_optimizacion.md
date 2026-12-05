# 4. Documento de Índices y Optimización — Sistema de Gestión de Transporte (Equipo 7)

Además de los índices creados automáticamente por MySQL para claves primarias (`PRIMARY`), claves únicas (`UNIQUE`) y claves foráneas (`FK`), el diseño físico incorpora **5 índices secundarios compuestos** orientados a la carga de consultas operativas, analíticas y validaciones de triggers.

El script ejecutable de pruebas se encuentra en [04_indices_explain_optimizacion.sql](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/sql/04_indices_explain_optimizacion.sql).

---

## 4.1 Índices Adicionales Implementados y su Justificación

| # | Nombre del Índice | Tabla y Columnas | Justificación técnica |
| :---: | :--- | :--- | :--- |
| **1** | `idx_viaje_fecha_estado` | `viaje (fecha_hora_salida, estado_viaje)` | Acelera los filtros por rango temporal y estado en las Consultas 3 (viajes por fecha), 7 (conductores por periodo) y 10 (reporte de ingresos por periodo), evitando escaneos completos (`type = ALL`). |
| **2** | `idx_viaje_vehiculo_horario` | `viaje (id_vehiculo, estado_viaje, fecha_hora_salida, fecha_hora_llegada_estimada)` | Funciona como índice cubriente (*covering index*) para los triggers `trg_viaje_before_insert` y `trg_viaje_before_update`, permitiendo validar traslapes de horario por vehículo leyendo únicamente el árbol B+ del índice sin ir al disco de la tabla. |
| **3** | `idx_viaje_conductor_horario` | `viaje (id_conductor, estado_viaje, fecha_hora_salida, fecha_hora_llegada_estimada)` | Índice cubriente para validar traslapes de horario por conductor en los triggers y acelerar la Consulta 7 (conductores con más viajes). |
| **4** | `idx_reservacion_viaje_estado` | `reservacion (id_viaje, estado_reservacion, numero_asiento)` | Índice cubriente para los triggers de capacidad/asiento único y para las Consultas 5 (pasajeros por viaje), 6 (viajes sin reservaciones) y 9 (ocupación promedio por ruta). |
| **5** | `idx_pasajero_apellidos_nombre` | `pasajero (apellido_paterno, apellido_materno, nombre)` | Optimiza búsquedas alfabéticas en taquilla por apellidos del pasajero sin requerir `filesort`. |

---

## 4.2 Principio de Optimización Aplicado: Consultas SARGables

Una consulta es **SARGable** (*Search ARGument-able*) cuando el motor puede aprovechar un índice B-Tree para acotar el rango de búsqueda.

### Comparativa práctica (Caso A en `04_indices_explain_optimizacion.sql`):

- **Versión NO optimizada (No SARGable):**
  ```sql
  SELECT v.id_viaje, v.id_ruta, v.fecha_hora_salida, v.estado_viaje
  FROM viaje v
  WHERE DATE(v.fecha_hora_salida) = '2026-12-10';
  ```
  - **Problema:** Al envolver la columna indexada `fecha_hora_salida` dentro de la función `DATE(...)`, MySQL no puede buscar directamente en el árbol B+ de `idx_viaje_fecha_estado` y se ve obligado a evaluar fila por fila (`type = ALL` o `type = index` completo).

- **Versión optimizada (SARGable):**
  ```sql
  SELECT v.id_viaje, v.id_ruta, v.fecha_hora_salida, v.estado_viaje
  FROM viaje v
  WHERE v.fecha_hora_salida >= '2026-12-10 00:00:00'
    AND v.fecha_hora_salida <  '2026-12-11 00:00:00';
  ```
  - **Ventaja:** Permite realizar una búsqueda por rango (`type = range`) usando `idx_viaje_fecha_estado` como índice cubriente (`Extra: Using where; Using index`).

---

## 4.3 Guía de Lectura del Plan de Ejecución (`EXPLAIN`)

Al ejecutar `04_indices_explain_optimizacion.sql` en MySQL Workbench, se deben revisar las siguientes columnas del resultado de `EXPLAIN`:

| Columna de `EXPLAIN` | Qué observar en nuestras consultas optimizadas | Interpretación |
| :--- | :--- | :--- |
| **`type`** | `ref`, `eq_ref` o `range` (evitar `ALL`) | Indica que MySQL accede directamente por índice o rango acotado en lugar de recorrer toda la tabla. *(Nota: en tablas con muy pocas filas de prueba —ej. 10 registros—, el optimizador de MySQL puede elegir `ALL` o `index` porque toda la tabla cabe en una sola página de 16 KB; al escalar a miles de viajes, `idx_viaje_fecha_estado` marca la diferencia entre `range` y `ALL`).* |
| **`possible_keys`** | Lista el índice candidato (ej. `idx_viaje_fecha_estado`) | Confirma que el optimizador consideró el índice diseñado. |
| **`key`** | Muestra el índice efectivamente elegido | Confirma que el índice fue usado en el plan de ejecución. |
| **`Extra`** | `Using index` / `Using where; Using index` | Señala un **índice cubriente**: todas las columnas requeridas se obtuvieron directamente del índice sin lecturas adicionales al clustered index. |

> **Nota para la entrega de evidencias:** Ejecuta `04_indices_explain_optimizacion.sql` en tu servidor MySQL Workbench 8.0, captura las salidas de `EXPLAIN` de los Casos A, B, C y D, e intégralas en tu reporte para respaldar con evidencia real de tu instancia local los valores observados de `type`, `key`, `rows` y `Extra`.
