# 5. Guía de Evidencias (Entregable 1.9) y Presentación (Entregable 2)

## 5.1 Estructura de la Presentación (Entregable 2)
Se sugiere organizar las diapositivas en **6 bloques** siguiendo exactamente la rúbrica de la asignatura:

1. **Presentación del problema (1-2 diapositivas):**
   - Contexto de la empresa de transporte (flota, conductores, rutas con paradas ordenadas, viajes y reservaciones).
   - Problemas sin BD relacional: traslapes de horario, sobreventa de asientos, pérdida de historial de tarifas.
   - Resumen de actores y requerimientos funcionales clave (RF-01 a RF-12).
2. **Modelo Entidad-Relación (1-2 diapositivas):**
   - Exportar imagen PNG/SVG desde [diagrama_er.drawio.xml](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/diagramas/diagrama_er.drawio.xml).
   - Destacar las **2 relaciones N:M** (`RUTA — PARADA` y `PASAJERO — VIAJE`) y las **5 relaciones 1:N** (`CIUDAD — PARADA`, `RUTA — VIAJE`, `VEHÍCULO — VIAJE`, `CONDUCTOR — VIAJE`, `RESERVACIÓN — PAGO`).
3. **Modelo Relacional y Normalización hasta 3FN (2 diapositivas):**
   - Exportar imagen desde [modelo_relacional.drawio.xml](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/diagramas/modelo_relacional.drawio.xml) (o usar el diagrama EER generado en MySQL Workbench).
   - Explicar cómo se resolvieron las relaciones `N:M` con `ruta_parada` y `reservacion`.
   - Resumir la justificación de 1FN, 2FN y 3FN (ej. extracción de `ciudad`, atributos atómicos de nombre, PK compuesta en `ruta_parada`).
4. **Demostración en vivo en MySQL Workbench (Demo práctica):**
   - Mostrar las tablas cargadas con `02_dml_datos_prueba.sql`.
   - Ejecutar `05_demostracion_funcional.sql`:
     1. Crear la ruta `RUT-DEMO` con sus paradas ordenadas (`1 -> 2`).
     2. Programar un viaje en un vehículo de capacidad `2`.
     3. Insertar 2 reservaciones válidas (ocupación 100%).
     4. Descomentar **Prueba A** (3ra reservación) para mostrar que el trigger bloquea el exceso de capacidad (`Error Code 1644`).
     5. Descomentar **Prueba B** (viaje traslapado) para mostrar el bloqueo de traslape de horario.
5. **Consultas y Optimización (2 diapositivas):**
   - Mostrar resultados reales de al menos 1 consulta básica (Consulta 1 o 2), 1 intermedia (Consulta 5 o 6) y 1 avanzada (Consulta 9 o 10).
   - Mostrar la comparativa de `EXPLAIN` de `04_indices_explain_optimizacion.sql` (consulta SARGable vs no SARGable y uso de índices cubrientes).
6. **Preguntas y Defensa Individual:**
   - Repasar el documento [06_preguntas_defensa_oral.md](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/docs/06_preguntas_defensa_oral.md) entre todos los integrantes del equipo.

---

## 5.2 Lista de Capturas de Evidencia Recomendadas (Entregable 1.9)
Cuando ejecutes los scripts en **MySQL Workbench 8.0**, toma capturas de pantalla de los siguientes puntos para anexarlas al reporte técnico:

- [ ] **Evidencia 1:** Ejecución exitosa de `01_ddl_sistema_transporte.sql` (panel *Action Output* en verde) y listado de tablas (`SHOW TABLES;`).
- [ ] **Evidencia 2:** Diagrama EER generado en MySQL Workbench (`Database -> Reverse Engineer...`) o exportación del `.drawio.xml`.
- [ ] **Evidencia 3:** Ejecución exitosa de `02_dml_datos_prueba.sql` y conteo de filas por tabla.
- [ ] **Evidencia 4:** Ejecución de la demostración funcional (`05_demostracion_funcional.sql`), incluyendo la captura del mensaje de error controlado (`Error Code: 1644`) al intentar exceder la capacidad y al intentar traslapar un viaje.
- [ ] **Evidencia 5:** Resultados de las 10 consultas obligatorias (`03_consultas_obligatorias.sql`).
- [ ] **Evidencia 6:** Salidas de `EXPLAIN` y `SHOW INDEX` (`04_indices_explain_optimizacion.sql`).

---

## 5.3 Verificación contra la Rúbrica Docente (Sección 10)
- [x] Análisis con problema, actores, 12 requerimientos funcionales (>= 10) y 9 reglas claras.
- [x] Modelo con 10 entidades principales (>= 6) y 7 relaciones lógicas (>= 6).
- [x] 5 relaciones `1:N` (>= 3) y 2 relaciones `N:M` (>= 2) resueltas con tablas asociativas (`ruta_parada` y `reservacion`).
- [x] Todas las tablas con PK y todas las relaciones con FK apropiadas.
- [x] Normalización justificada formalmente hasta 3FN.
- [x] Restricciones (`CHECK`, `UNIQUE`, `ENUM`, `NOT NULL`, Triggers) alineadas a reglas de negocio.
- [x] Datos de prueba coherentes y suficientes para todas las consultas (incluyendo viajes sin reservaciones y cancelaciones).
- [x] 10 consultas obligatorias progresivas documentadas y comentadas.
- [x] 5 índices adicionales justificados (>= 3) y script/análisis de `EXPLAIN`.
