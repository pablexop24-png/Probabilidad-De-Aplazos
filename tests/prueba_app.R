# =====================================================================
# tests/prueba_app.R - Prueba los módulos Shiny sin abrir el navegador.
# Uso (desde la carpeta del proyecto):   Rscript tests/prueba_app.R
# Trabaja sobre una copia temporal: NO modifica data/base_datos.xlsx.
# =====================================================================
suppressPackageStartupMessages(source("app.R", encoding = "UTF-8"))  # ui, server y módulos
RUTA_BD <- tempfile(fileext = ".xlsx")          # base temporal
ok <- function(cond, msg) cat(if (cond) "[OK]   " else "[FALLA]", msg, "\n")

# La interfaz se construye sin errores
html <- as.character(ui)
ok(nchar(html) > 1000 && grepl("registro-guardar", html), "Interfaz construida")

# Servidor completo
srv <- function(input, output, session) {
  bd <- crear_bd(session)
  session$userData$bd <- bd
  mod_registro_server("registro", bd)
  mod_estadisticas_server("estadisticas", bd$datos)
  mod_apoyo_server("apoyo", bd$datos)
  mod_relacion_server("relacion", bd$datos)
  mod_graficos_server("graficos", bd$datos)
  mod_datos_server("datos", bd$datos)
  mod_inicio_server("inicio", bd$datos)
}

testServer(srv, {
  bd <- session$userData$bd
  ok(nrow(bd$datos()) == 100, "Arranca con 100 datos de muestra")

  # Responder la encuesta
  args <- setNames(lapply(OPC, `[`, 2), paste0("registro-", names(OPC)))
  do.call(session$setInputs, args)
  session$setInputs(`registro-guardar` = 1)
  ok(nrow(bd$datos()) == 101, "Enviar respuesta -> 101 registros")

  # Encuesta incompleta no se guarda
  session$setInputs(`registro-MateriaReprobada` = character(0), `registro-guardar` = 2)
  ok(nrow(bd$datos()) == 101, "Encuesta incompleta no se guarda")

  session$setInputs(`registro-eliminarUltimo` = 1)
  ok(nrow(bd$datos()) == 100, "Eliminar último -> 100")

  session$setInputs(`registro-confirmarVaciar` = 1)
  ok(nrow(bd$datos()) == 0, "Quitar todos los datos -> 0")

  # Importar (agregar) dos veces el Excel de muestra
  session$setInputs(`registro-modoImport` = "agregar",
                    `registro-archivoExcel` = list(datapath = RUTA_MUESTRA, name = "encuesta100.xlsx"))
  ok(nrow(bd$datos()) == 100, "Importar Excel (agregar) -> 100")
  session$setInputs(`registro-archivoExcel` = list(datapath = normalizePath(RUTA_MUESTRA), name = "copia.xlsx"))
  ok(nrow(bd$datos()) == 200 && !anyDuplicated(bd$datos()$Codigo), "Importar de nuevo (agregar) -> 200 con códigos únicos")

  session$setInputs(`registro-confirmarRestaurar` = 1)
  ok(nrow(bd$datos()) == 100, "Restaurar muestra -> 100")

  # Salidas de los demás módulos
  session$setInputs(`estadisticas-variable` = "HorasEstudio", `apoyo-umbral` = 30,
                    `relacion-fila` = "Asistencia", `relacion-col` = "NumReprobadas",
                    `graficos-variable` = "MateriaReprobada", `graficos-tipo` = "Barras",
                    `graficos-porcentaje` = FALSE, `datos-buscar` = "E01")
  for (o in c("estadisticas-tablaFrec", "estadisticas-tablaMaterias", "estadisticas-resultado",
              "apoyo-recomendaciones", "apoyo-tablaRiesgo", "apoyo-alto",
              "relacion-absolutas", "relacion-porcentajes", "relacion-chi", "relacion-grafico",
              "graficos-grafico", "datos-tabla", "inicio-total", "inicio-materia")) {
    r <- tryCatch({ output[[o]]; TRUE }, error = function(e) { cat("   ", conditionMessage(e), "\n"); FALSE })
    ok(r, paste("Salida", o))
  }
  session$setInputs(`graficos-tipo` = "Pastel")
  ok(!is.null(output[["graficos-grafico"]]), "Gráfico de pastel")
})
unlink(RUTA_BD)
