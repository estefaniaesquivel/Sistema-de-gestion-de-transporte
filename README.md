# Sistema de Gestión de Transporte — Proyecto Integrador (Equipo 7)

Base de datos relacional normalizada hasta **3FN** para la asignatura de **Diseño de Bases de Datos**, implementada para **MySQL 8.0+**.

---

## Estructura del Repositorio

### Scripts SQL (`sql/`)
1. [01_ddl_sistema_transporte.sql](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/sql/01_ddl_sistema_transporte.sql) — **Script DDL** (crea la base de datos, las 10 tablas, PK, FK, `UNIQUE`, `CHECK`, 5 índices adicionales y 4 triggers de reglas de negocio).
2. [02_dml_datos_prueba.sql](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/sql/02_dml_datos_prueba.sql) — **Script DML** (carga datos de prueba coherentes: 6 ciudades, 8 paradas, 4 rutas, 6 vehículos, 5 conductores, 10 viajes, 10 pasajeros, 27 reservaciones y 25 pagos).
3. [03_consultas_obligatorias.sql](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/sql/03_consultas_obligatorias.sql) — **10 consultas SQL obligatorias** comentadas y en progresión de dificultad.
4. [04_indices_explain_optimizacion.sql](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/sql/04_indices_explain_optimizacion.sql) — Consultas `SHOW INDEX`, `EXPLAIN` y `EXPLAIN FORMAT=TREE` para documentar optimización.
5. [05_demostracion_funcional.sql](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/sql/05_demostracion_funcional.sql) — Guion interactivo para la demostración en vivo (incluye pruebas negativas comentadas de capacidad y traslape).
