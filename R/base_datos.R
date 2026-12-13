# =====================================================================
# base_datos.R
# "Base de datos" del sistema en un archivo Excel.
#
#   data/encuesta100.xlsx -> DATOS DE MUESTRA (100 encuestas). Nunca se
#                            modifica; sirve para restaurar la base.
#   data/base_datos.xlsx  -> BASE DE DATOS DE TRABAJO. Aquí se guarda
#                            cada encuesta respondida en la app, lo que
#                            se importa y lo que se elimina.
#
# Si base_datos.xlsx no existe (primera ejecución o fue borrado), se
# crea automáticamente a partir de los datos de muestra.
#
# La base es compartida: si varias personas responden la encuesta a la
# vez (cada una en su navegador), todas escriben en el mismo archivo y
# las pantallas se actualizan solas (se revisa el archivo cada 1.5 s).
# =====================================================================

RUTA_MUESTRA <- file.path("data", "encuesta100.xlsx")
RUTA_BD      <- file.path("data", "base_datos.xlsx")

# Hoja "Opciones": lista las respuestas válidas de cada pregunta
# (sirve como guía para quien edite el Excel a mano)
opciones_df <- function() {
  n <- max(lengths(OPC))
  as.data.frame(lapply(OPC, function(x) c(x, rep(NA, n - length(x)))),
                stringsAsFactors = FALSE)
}

# Lee los datos de muestra (encuesta100.xlsx)
bd_leer_muestra <- function() {
  if (!file.exists(RUTA_MUESTRA)) return(vacio())
  r <- leer_excel_robusto(RUTA_MUESTRA)
  if (is.null(r$datos)) vacio() else r$datos
}

# Escribe la base de datos completa en el Excel
bd_escribir <- function(d) {
  dir.create(dirname(RUTA_BD), showWarnings = FALSE, recursive = TRUE)
  d <- d[, COLUMNAS, drop = FALSE]
  rownames(d) <- NULL
  writexl::write_xlsx(list(Respuestas = d, Opciones = opciones_df()), RUTA_BD)
  invisible(d)
}

# Lee la base de datos (la crea desde la muestra si no existe)
bd_leer <- function() {
  if (!file.exists(RUTA_BD)) bd_escribir(bd_leer_muestra())
  r <- leer_excel_robusto(RUTA_BD, permitir_vacio = TRUE)
  if (is.null(r$datos)) vacio() else r$datos
}

# "Firma" del archivo: cambia cada vez que el Excel se modifica
bd_firma <- function() {
  if (!file.exists(RUTA_BD)) return("")
  i <- file.info(RUTA_BD)
  paste(as.numeric(i$mtime), i$size)
}

# Siguiente código correlativo libre: E001, E002, ...
siguiente_codigo <- function(datos) {
  n <- nrow(datos) + 1
  repeat {
    cod <- sprintf("E%03d", n)
    if (!(cod %in% datos$Codigo)) break
    n <- n + 1
  }
  cod
}

# ---------------------------------------------------------------------
# crear_bd(): objeto que usan los módulos de Shiny.
#   bd$datos()            -> reactive con la base actual
#   bd$agregar(fila)      -> guarda una encuesta nueva, devuelve su código
#   bd$eliminar_ultimo()  -> borra el último registro
#   bd$vaciar()           -> quita TODOS los datos (base vacía)
#   bd$restaurar()        -> vuelve a cargar los 100 datos de muestra
#   bd$importar(d, modo)  -> modo "reemplazar" o "agregar"
# ---------------------------------------------------------------------
crear_bd <- function(session) {
  cambio <- reactiveVal(0)
  firma  <- reactivePoll(1500, session, checkFunc = bd_firma, valueFunc = bd_firma)
  datos  <- reactive({ firma(); cambio(); bd_leer() })

  escribir <- function(d) {
    bd_escribir(d)
    cambio(isolate(cambio()) + 1)
    invisible(nrow(d))
  }

  list(
    datos = datos,

    agregar = function(nuevo) {
      d <- bd_leer()                     # se relee para no pisar a otros usuarios
      nuevo$Codigo <- siguiente_codigo(d)
      escribir(rbind(d, nuevo[, COLUMNAS, drop = FALSE]))
      nuevo$Codigo
    },

    eliminar_ultimo = function() {
      d <- bd_leer()
      if (nrow(d) == 0) return(NULL)
      cod <- d$Codigo[nrow(d)]
      escribir(d[-nrow(d), , drop = FALSE])
      cod
    },

    vaciar = function() escribir(vacio()),

    restaurar = function() escribir(bd_leer_muestra()),

    importar = function(nuevos, modo = c("reemplazar", "agregar")) {
      modo <- match.arg(modo)
      if (modo == "reemplazar") return(escribir(nuevos))
      d <- bd_leer()
      # códigos repetidos con la base actual -> se les asigna uno nuevo
      for (i in seq_len(nrow(nuevos))) {
        if (nuevos$Codigo[i] %in% d$Codigo) nuevos$Codigo[i] <- siguiente_codigo(d)
        d <- rbind(d, nuevos[i, COLUMNAS, drop = FALSE])
      }
      escribir(d)
    }
  )
}
