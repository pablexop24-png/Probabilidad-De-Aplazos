# =====================================================================
# tests/prueba_logica.R - Verifica la lógica sin abrir la interfaz.
# Uso (desde la carpeta del proyecto):   Rscript tests/prueba_logica.R
# Trabaja sobre una copia temporal: NO modifica data/base_datos.xlsx.
# =====================================================================
suppressPackageStartupMessages({ library(shiny); library(readxl); library(writexl) })
for (f in c("catalogos.R", "utils_estadistica.R", "leer_excel.R", "riesgo.R", "base_datos.R"))
  source(file.path("R", f), encoding = "UTF-8")

RUTA_BD <- tempfile(fileext = ".xlsx")   # base temporal para la prueba
ok <- function(cond, msg) cat(if (cond) "[OK]   " else "[FALLA]", msg, "\n")

d <- bd_leer()
ok(nrow(d) == 100, "La base se crea desde la muestra con 100 registros")
ok(materia_top(d) == "Introducción a la Informática", "Materia con más aplazos = Introducción a la Informática")
ok(round(100 * mean(d$NumReprobadas != "Ninguna")) == 68, "68 % reprobó al menos una materia")
ok(moda(frec(d, "HorasEstudio")) == "6 a 10", "Moda de horas de estudio = 6 a 10")

t <- table(d$Asistencia, d$NumReprobadas)
ok(abs(suppressWarnings(chisq.test(t))$statistic - 36.734) < 0.01, "Chi-cuadrado asistencia vs reprobadas = 36.734")

nuevo <- data.frame(Codigo = NA, as.list(sapply(OPC, `[`, 1)), stringsAsFactors = FALSE)
bd_escribir(rbind(d, transform(nuevo, Codigo = siguiente_codigo(d))))
ok(nrow(bd_leer()) == 101 && tail(bd_leer()$Codigo, 1) == "E101", "Agregar encuesta -> 101 registros (E101)")

bd_escribir(vacio())
ok(nrow(bd_leer()) == 0, "Quitar todos los datos -> base vacía")

r <- leer_excel_robusto(RUTA_MUESTRA)
bd_escribir(r$datos)
ok(nrow(bd_leer()) == 100, "Importar encuesta100.xlsx -> 100 registros")

r <- calcular_riesgo(bd_leer())
print(table(r$Nivel))
print(tabla_frecuencias(bd_leer(), "MateriaReprobada"))
unlink(RUTA_BD)
