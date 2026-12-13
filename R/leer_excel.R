# =====================================================================
# leer_excel.R
# Lectura robusta de un archivo Excel con respuestas de la encuesta.
# Nunca lanza error: devuelve una lista con
#   $datos  : data.frame con la estructura del sistema (o NULL si falla)
#   $error  : mensaje de error (o NULL)
#   $avisos : vector de mensajes informativos (filas omitidas, etc.)
# Reglas:
#   - Busca los datos en la primera hoja que tenga las columnas
#     requeridas (la hoja "Opciones" se ignora).
#   - Los nombres de columna y las respuestas se comparan sin importar
#     mayúsculas, tildes ni espacios; el orden de columnas no importa.
#   - Columnas adicionales se ignoran. La columna Codigo es opcional.
#   - Las filas con respuestas vacías o fuera de las opciones válidas
#     (ver catalogos.R) se omiten y se informan.
#   - permitir_vacio = TRUE acepta un Excel solo con encabezados
#     (se usa para la base de datos cuando fue vaciada).
# =====================================================================

leer_excel_robusto <- function(ruta, permitir_vacio = FALSE) {
  res <- list(datos = NULL, error = NULL, avisos = character())
  hojas <- tryCatch(readxl::excel_sheets(ruta), error = function(e) NULL)
  if (is.null(hojas)) {
    res$error <- "No se pudo abrir el archivo. Verifique que sea un .xlsx válido."
    return(res)
  }
  hojas <- hojas[normalizar(hojas) != "opciones"]
  requeridas <- names(OPC)
  hoja_ok <- NULL; df <- NULL; faltantes <- requeridas
  for (h in hojas) {
    tmp <- tryCatch(as.data.frame(readxl::read_excel(ruta, sheet = h, col_types = "text")),
                    error = function(e) NULL)
    if (is.null(tmp) || ncol(tmp) == 0) next
    nn <- normalizar(names(tmp))
    falta <- requeridas[!(normalizar(requeridas) %in% nn)]
    if (length(falta) < length(faltantes)) { faltantes <- falta; df <- tmp; hoja_ok <- h }
    if (length(falta) == 0) break
  }
  if (is.null(df) || length(faltantes) > 0) {
    res$error <- paste0("Faltan columnas en el Excel: ",
                        paste(faltantes, collapse = ", "),
                        ". Columnas esperadas: ", paste(COLUMNAS, collapse = ", "), ".")
    return(res)
  }
  if (nrow(df) == 0) {
    if (permitir_vacio) { res$datos <- vacio(); return(res) }
    res$error <- "El Excel no contiene filas de datos."
    return(res)
  }
  nn <- normalizar(names(df))
  out <- data.frame(row.names = seq_len(nrow(df)))
  out$Codigo <- if ("codigo" %in% nn) trimws(as.character(df[[which(nn == "codigo")[1]]]))
                else rep(NA_character_, nrow(df))
  valido <- rep(TRUE, nrow(df))
  for (v in requeridas) {
    crudo <- df[[which(nn == normalizar(v))[1]]]
    pos <- match(normalizar(crudo), normalizar(OPC[[v]]))
    # números como "2.0" provenientes de Excel: intentar convertir a entero
    num <- suppressWarnings(as.numeric(as.character(crudo)))
    pos2 <- match(as.character(num), normalizar(OPC[[v]]))
    pos[is.na(pos) & !is.na(pos2)] <- pos2[is.na(pos) & !is.na(pos2)]
    out[[v]] <- OPC[[v]][pos]
    valido <- valido & !is.na(pos)
  }
  n_inval <- sum(!valido)
  if (n_inval > 0) {
    filas <- which(!valido) + 1  # +1 por la fila de encabezado en Excel
    res$avisos <- c(res$avisos, sprintf(
      "Se omitieron %d fila(s) con respuestas vacías o no válidas (filas de Excel: %s%s).",
      n_inval, paste(head(filas, 10), collapse = ", "), if (length(filas) > 10) ", ..." else ""))
  }
  out <- out[valido, , drop = FALSE]
  if (nrow(out) == 0) {
    res$error <- "Ninguna fila tiene respuestas válidas según las opciones de la encuesta."
    return(res)
  }
  # códigos: completar vacíos y asegurar que sean únicos
  vacios <- is.na(out$Codigo) | out$Codigo == ""
  out$Codigo[vacios] <- sprintf("X%03d", seq_len(sum(vacios)))
  out$Codigo <- make.unique(out$Codigo, sep = "_")
  out <- out[, COLUMNAS, drop = FALSE]
  rownames(out) <- NULL
  res$datos <- out
  res$avisos <- c(res$avisos, sprintf("Hoja leída: «%s».", hoja_ok))
  res
}
