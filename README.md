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

### Diagramas para draw.io (`diagramas/`)
- [diagrama_er.drawio.xml](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/diagramas/diagrama_er.drawio.xml) — Diagrama Entidad-Relación (notación ER con entidades, rombos, atributos y cardinalidades).
- [modelo_relacional.drawio.xml](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/diagramas/modelo_relacional.drawio.xml) — Modelo Relacional (10 tablas, tipos de dato, PK, FK, UK y conectores Crow's Foot).

### Documentación Técnica (`docs/`)
- [01_documento_analisis.md](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/docs/01_documento_analisis.md) — Problema, actores, 12 requerimientos funcionales y reglas de negocio.
- [02_modelo_relacional.md](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/docs/02_modelo_relacional.md) — Diccionario completo de tablas, claves, restricciones y políticas `ON DELETE`/`ON UPDATE`.
- [03_normalizacion_3fn.md](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/docs/03_normalizacion_3fn.md) — Justificación formal hasta 3FN y anomalías evitadas.
- [04_indices_y_optimizacion.md](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/docs/04_indices_y_optimizacion.md) — Justificación de los 5 índices adicionales y análisis de `EXPLAIN`.
- [05_guia_evidencias_y_presentacion.md](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/docs/05_guia_evidencias_y_presentacion.md) — Estructura de la presentación, lista de evidencias y checklist de rúbrica.
- [06_preguntas_defensa_oral.md](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/docs/06_preguntas_defensa_oral.md) — Respuestas a las 12 preguntas sugeridas de defensa oral.

---

## Cómo Alojar, Ejecutar y Visualizar la Base de Datos en MySQL Workbench 8.0

Tu equipo cuenta con **MySQL Server 8.0** (donde se aloja/almacena realmente la base de datos) y **MySQL Workbench 8.0** (la interfaz visual para administrarla, ejecutar los scripts y ver diagramas).

### Paso 1: Verificar que MySQL Server esté encendido
1. Abre **MySQL Workbench 8.0**.
2. En la pantalla inicial, haz clic en tu conexión local (normalmente **Local instance MySQL80**, usuario `root`, puerto `3306`) e ingresa tu contraseña de MySQL.
3. Si indica que el servidor está detenido, presiona `Win + R`, escribe `services.msc`, busca **MySQL80** y haz clic en **Iniciar**.

### Paso 2: Ejecutar los scripts en orden estricto
En MySQL Workbench, abre cada archivo con **File -> Open SQL Script...** y ejecútalo completo con el icono del rayo (**Execute**, `Ctrl + Shift + Enter`):
1. Primero ejecuta `sql/01_ddl_sistema_transporte.sql` *(crea la BD `gestion_transporte`, sus 10 tablas, índices y triggers)*.
2. Luego ejecuta `sql/02_dml_datos_prueba.sql` *(inserta todos los datos de prueba)*.
3. Después abre `sql/03_consultas_obligatorias.sql` y ejecuta las consultas (puedes ejecutar todo el archivo o seleccionar cada consulta una por una con el rayo con cursor `Ctrl + Enter` para ver cada tabla de resultados).
4. Ejecuta `sql/04_indices_explain_optimizacion.sql` para revisar los planes `EXPLAIN`.
5. Para tu exposición en vivo, utiliza `sql/05_demostracion_funcional.sql`.

### Paso 3: Visualizar el diagrama EER automáticamente en MySQL Workbench
Una vez ejecutado el script DDL:
1. En el menú superior de MySQL Workbench ve a **Database -> Reverse Engineer...** (`Ctrl + R`).
2. Selecciona tu conexión local (`Local instance MySQL80`) y haz clic en **Next**.
3. Ingresa tu contraseña si la solicita -> **Next**.
4. Marca la base de datos **`gestion_transporte`** -> **Next** -> **Next** -> **Execute** -> **Next** -> **Finish**.
5. ¡Listo! Workbench dibujará automáticamente todas las tablas y relaciones reales conectadas en un diagrama visual interactivo.

### Paso 4: Abrir y exportar los diagramas en draw.io
1. Entra a [https://app.diagrams.net/](https://app.diagrams.net/) (o usa la app de escritorio Draw.io).
2. Selecciona **Abrir un diagrama existente** (o **Archivo -> Abrir desde -> Dispositivo**).
3. Elige `diagramas/diagrama_er.drawio.xml` o `diagramas/modelo_relacional.drawio.xml`.
4. Puedes ajustar colores o posiciones y exportarlo como imagen/PDF desde **Archivo -> Exportar como -> PNG / PDF** para tu reporte y diapositivas.
