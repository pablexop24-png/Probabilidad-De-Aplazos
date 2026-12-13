# Sistema de Registro y Análisis de Aplazos – FICCT (UAGRM)

Aplicación web en **R + Shiny** para el proyecto *"Análisis Estadístico de las Materias con Mayor Frecuencia de Aplazo en Estudiantes de Primer Semestre de la FICCT-UAGRM"* (Probabilidad y Estadística I).

La app permite que las personas **respondan la encuesta de 7 preguntas**, guarda cada respuesta en una **base de datos en Excel** y calcula automáticamente frecuencias, porcentajes, moda, gráficos, tablas de contingencia con chi-cuadrado y un plan de apoyo con semáforo de riesgo.

---

## 1. Requisitos

- **R 4.1 o superior** (probado con R 4.6.2). Opcional: RStudio.
- Paquetes: `shiny`, `shinydashboard`, `DT`, `readxl`, `writexl`.

Para instalarlos, una sola vez, desde la carpeta del proyecto:

```bash
Rscript instalar_paquetes.R
```

## 2. Cómo ejecutar

**Opción A – Terminal** (abre el navegador en http://127.0.0.1:3838):

```bash
cd proyectoproba
Rscript run.R
```

**Opción B – RStudio:** abra `app.R` y presione el botón **Run App**.

**Opción C – Consola de R:**

```r
setwd("C:/Users/PC/Downloads/proyectoproba")
shiny::runApp()
```

> Para que otras personas de la misma red respondan desde su celular o PC:
> `shiny::runApp(host = "0.0.0.0", port = 3838)` y que entren a `http://<IP-de-su-PC>:3838`.

---

## 3. ¿Cómo funcionan los datos?

| Archivo | Rol |
|---|---|
| `data/encuesta100.xlsx` | **Datos de muestra** (100 encuestas del estudio). **Nunca se modifica.** Sirve para ver todas las funciones con datos reales y para restaurar la base. |
| `data/base_datos.xlsx` | **Base de datos de trabajo.** Se crea sola la primera vez (copiando la muestra). Aquí se guardan las respuestas nuevas, lo importado y lo eliminado. |

```
Primera ejecución:  encuesta100.xlsx ──copia──► base_datos.xlsx (100 registros)
Alguien responde:   formulario ──agrega──► base_datos.xlsx (101, 102, ...)
Quitar datos:       base_datos.xlsx queda vacía (la muestra sigue intacta)
Poner datos:        importar un .xlsx ──► reemplaza o se agrega a la base
Restaurar:          encuesta100.xlsx ──copia──► base_datos.xlsx
```

- Cada respuesta recibe un código anónimo correlativo (`E101`, `E102`, ...). No se pide nombre ni registro.
- La base es **compartida**: si varias personas responden al mismo tiempo, todas escriben en el mismo Excel y las pantallas se actualizan solas (cada 1,5 s).
- Puede abrir `data/base_datos.xlsx` con Excel para revisarlo, pero **ciérrelo** mientras la app guarda datos (Windows bloquea los archivos abiertos).
- Para reiniciar todo desde cero: cierre la app y borre `data/base_datos.xlsx`; se volverá a crear desde la muestra.

### Botón "Importar" (poner y sacar datos)
Está en **Registrar Datos → Gestión de la base de datos** y sirve para demostrar que los datos se pueden quitar y volver a poner:

1. Presione **"Quitar todos los datos"** → todas las pestañas quedan en "Sin datos".
2. En **"Poner datos (importar)"** elija `data/encuesta100.xlsx` → vuelven los 100 registros y todo se recalcula.
3. Modo **Reemplazar** = la base pasa a ser solo el Excel importado. Modo **Agregar** = se suma a lo que ya había (los códigos repetidos se renumeran).
4. **"Exportar a Excel/CSV"** descarga la base actual (el Excel exportado se puede volver a importar).

El importador es tolerante: no importa el orden de columnas, mayúsculas ni tildes; las columnas extra se ignoran, y las filas con respuestas no válidas se omiten y se informan. Columnas requeridas:

`Codigo` (opcional), `MateriaReprobada`, `NumReprobadas`, `HorasEstudio`, `Asistencia`, `Preparacion`, `NotaFinal`, `Dificultad`

Las respuestas válidas de cada columna están en la hoja **Opciones** de cualquiera de los Excel.

---

## 4. Módulos de la aplicación

| # | Pestaña | Qué hace |
|---|---|---|
| 1 | **Inicio** | Presentación y tarjetas: total de encuestados, materia con más aplazos, % con al menos un aplazo y estudiantes en riesgo alto. |
| 2 | **Registrar Datos** | Encuesta de 7 preguntas (se guarda en la base) + gestión de la base: importar, eliminar último, quitar todo, restaurar muestra, exportar Excel/CSV. |
| 3 | **Ver Datos** | Tabla interactiva con buscador por código, filtros por columna y paginación. |
| 4 | **Estadísticas** | Tabla de frecuencias (f, fr, %, acumulados) y moda por variable, % por materia reprobada y resumen completo. |
| 5 | **Gráficos** | Barras (frecuencia o %) y pastel por variable; descarga en PNG. |
| 6 | **Relación de variables** | Tabla de contingencia de 2 variables, % por fila, gráfico apilado y prueba chi-cuadrado. |
| 7 | **Plan de apoyo** | Recomendaciones automáticas según un umbral (%) y semáforo de riesgo por estudiante (Alto/Medio/Bajo). |

**Semáforo de riesgo:** +1 punto por cada factor: menos de 3 h de estudio, asistencia < 80 %, preparación previa regular/mala, "falta de base previa" como dificultad. **Bajo** 0–1, **Medio** 2, **Alto** 3–4. Es orientativo, no un diagnóstico.

---

## 5. Estructura del proyecto

```
proyectoproba/
├── app.R                    # Punto de entrada: arma la UI y el servidor con los módulos
├── run.R                    # Lanza la app y abre el navegador
├── instalar_paquetes.R      # Instala los paquetes necesarios
├── README.md
├── data/
│   ├── encuesta100.xlsx     # Datos de muestra (no se modifican)
│   └── base_datos.xlsx      # Base de datos de trabajo (se crea sola)
├── R/
│   ├── catalogos.R          # Variables, preguntas y opciones de respuesta
│   ├── utils_estadistica.R  # Frecuencias, moda, tabla de frecuencias, paleta cálida
│   ├── utils_ui.R           # Componentes visuales (tarjetas KPI, paneles, encabezados)
│   ├── leer_excel.R         # Lectura robusta/validación de archivos Excel
│   ├── base_datos.R         # Persistencia en Excel (agregar, quitar, importar, restaurar)
│   ├── riesgo.R             # Cálculo del semáforo de riesgo
│   ├── mod_inicio.R         # Módulo 1: Inicio (Hero + KPIs + Sobre el estudio)
│   ├── mod_registro.R       # Módulo 2: Registrar Datos (encuesta + gestión Excel)
│   ├── mod_datos.R          # Módulo 3: Ver Datos
│   ├── mod_estadisticas.R   # Módulo 4: Estadísticas
│   ├── mod_graficos.R       # Módulo 5: Gráficos
│   ├── mod_relacion.R       # Módulo 6: Relación de variables
│   └── mod_apoyo.R          # Módulo 7: Plan de apoyo
├── www/
│   ├── styles.css           # Tema editorial oscuro con acentos naranja/ámbar
│   ├── app.js               # Scroll suave, barra de progreso y navegación de una sola hoja
│   └── img/                 # Imágenes del hero y sección de contexto
└── tests/
    ├── prueba_logica.R      # Verifica cálculos y base de datos
    └── prueba_app.R         # Verifica los módulos Shiny (sin navegador)
```

Cada módulo Shiny tiene su par `mod_xxx_ui(id)` / `mod_xxx_server(id, datos)`. Todos reciben la misma base reactiva (`bd$datos`), así que cualquier cambio (una respuesta nueva, una importación, borrar todo) se refleja al instante en todas las pestañas.

**Para cambiar una pregunta u opción** basta con editar `R/catalogos.R`; el formulario, las tablas y los gráficos se adaptan solos.

## 6. Pruebas

```bash
Rscript tests/prueba_logica.R   # cálculos: 30 % Intro. a la Informática, 68 % con aplazo, χ² = 36.734, etc.
Rscript tests/prueba_app.R      # simula responder, eliminar, quitar todo, importar y restaurar
```

Las pruebas usan una base temporal y **no modifican** `data/base_datos.xlsx`.

## 7. Resultados esperados con los datos de muestra (n = 100)

- Materia con más aplazos: **Introducción a la Informática (30 %)**, seguida de Matemática (24 %).
- Estudiantes con al menos una materia reprobada: **68 %**.
- Horas de estudio predominantes: **6 a 10 h (52 %)**.
- Asistencia vs. materias reprobadas: χ² = 36.734, gl = 9, p < 0.001 (asociación en la muestra).
- Semáforo: 11 en riesgo alto, 29 medio, 60 bajo.
