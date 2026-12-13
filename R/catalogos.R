# =====================================================================
# catalogos.R
# Variables, preguntas y opciones de respuesta de la encuesta.
# El ID de cada pregunta en la interfaz es igual al nombre de la
# variable, de modo que todo el sistema se alimenta de estos objetos.
# Si se quiere cambiar una opción, basta con modificarla aquí.
# =====================================================================

OPC <- list(
  MateriaReprobada = c("Ninguna", "Matemática", "Programación", "Física",
                       "Introducción a la Informática", "Otra"),
  NumReprobadas    = c("Ninguna", "1", "2", "3 o más"),
  HorasEstudio     = c("Menos de 3", "3 a 5", "6 a 10", "Más de 10"),
  Asistencia       = c("Menos de 60 %", "60 % a 79 %", "80 % a 89 %", "90 % o más"),
  Preparacion      = c("Muy buena", "Buena", "Regular", "Mala"),
  NotaFinal        = c("Menos de 51", "51 a 70", "71 a 85", "86 a 100"),
  Dificultad       = c("Falta de base previa", "Poco tiempo de estudio",
                       "Complejidad de los contenidos", "Metodología de enseñanza",
                       "Otra")
)

NOMBRES <- c(
  MateriaReprobada = "Materia reprobada",
  NumReprobadas    = "Número de materias reprobadas",
  HorasEstudio     = "Horas de estudio por semana",
  Asistencia       = "Asistencia a clases",
  Preparacion      = "Preparación previa",
  NotaFinal        = "Nota final promedio",
  Dificultad       = "Principal dificultad"
)

PREGUNTAS <- c(
  MateriaReprobada = "1. ¿En qué materia de primer semestre reprobó? (si reprobó más de una, marque la que más dificultad le causó)",
  NumReprobadas    = "2. ¿Cuántas materias reprobó en el primer semestre?",
  HorasEstudio     = "3. ¿Cuántas horas a la semana dedica al estudio fuera de clases?",
  Asistencia       = "4. ¿Qué porcentaje de asistencia tuvo a clases?",
  Preparacion      = "5. ¿Cómo considera su preparación previa (colegio) para las materias del primer semestre?",
  NotaFinal        = "6. ¿En qué rango se ubicó su nota final promedio?",
  Dificultad       = "7. ¿Cuál considera que fue su principal dificultad durante el semestre?"
)

# Columnas de la base de datos (en este orden)
COLUMNAS <- c("Codigo", names(OPC))

# Opciones para los selectInput (etiqueta amigable -> nombre de variable)
CHOICES_VAR <- setNames(names(OPC), unname(NOMBRES[names(OPC)]))
