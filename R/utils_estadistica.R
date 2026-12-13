# =====================================================================
# utils_estadistica.R
# Funciones auxiliares de estadística descriptiva y de formato.
# =====================================================================

# Data frame vacío con la estructura del sistema
vacio <- function() {
  df <- data.frame(Codigo = character(), stringsAsFactors = FALSE)
  for (v in names(OPC)) df[[v]] <- character()
  df
}

# Tabla de frecuencias respetando el orden de las opciones
# (incluye categorías con frecuencia 0)
frec <- function(datos, v) table(factor(datos[[v]], levels = OPC[[v]]))

# Moda (si hay empate devuelve todas las categorías empatadas)
moda <- function(tab) {
  if (sum(tab) == 0) return("Sin datos")
  paste(names(tab)[tab == max(tab)], collapse = " / ")
}

# Tabla de frecuencias completa: f, fr, %, F acumulada y % acumulado
tabla_frecuencias <- function(datos, v) {
  tab <- frec(datos, v)
  n <- sum(tab)
  fr <- if (n == 0) rep(0, length(tab)) else as.numeric(tab) / n
  res <- data.frame(
    Categoria       = names(tab),
    f               = as.integer(tab),
    fr              = round(fr, 4),
    Porcentaje      = paste0(round(100 * fr, 1), " %"),
    F_acumulada     = cumsum(as.integer(tab)),
    Pct_acumulado   = paste0(round(100 * cumsum(fr), 1), " %"),
    stringsAsFactors = FALSE
  )
  total <- data.frame(Categoria = "Total", f = n, fr = if (n == 0) 0 else 1,
                      Porcentaje = if (n == 0) "0 %" else "100 %",
                      F_acumulada = NA, Pct_acumulado = "",
                      stringsAsFactors = FALSE)
  res <- rbind(res, total)
  colnames(res) <- c("Categoría", "Frecuencia (f)", "Frec. relativa (fr)",
                     "Porcentaje", "F. acumulada", "% acumulado")
  res
}

# Materia con más aplazos (excluye "Ninguna")
materia_top <- function(d) {
  if (nrow(d) == 0) return("Sin datos")
  tp <- frec(d, "MateriaReprobada")
  tp <- tp[names(tp) != "Ninguna"]
  if (sum(tp) == 0) "Sin aplazos" else names(which.max(tp))
}

# Normaliza un texto para comparar: minúsculas, sin tildes, sin espacios
# ni símbolos. Así "Matemática", " matematica " y "MATEMATICA" coinciden.
normalizar <- function(x) {
  x <- tolower(trimws(as.character(x)))
  x <- chartr("áéíóúüñàèìòù", "aeiouunaeiou", x)
  gsub("[^a-z0-9]", "", x)
}

# Idioma español para las tablas DT
DT_ESPANOL <- list(
  search = "Buscar:",
  lengthMenu = "Mostrar _MENU_ registros",
  info = "Mostrando _START_ a _END_ de _TOTAL_ registros",
  infoEmpty = "Sin registros",
  infoFiltered = "(filtrado de _MAX_ registros)",
  zeroRecords = "Sin registros",
  emptyTable = "No hay datos en la base",
  paginate = list(previous = "Anterior", `next` = "Siguiente")
)

# Paleta cálida ámbar/naranja/cobre luminosa para gráficos en tema oscuro
paleta <- function(n) {
  base <- c("#f5b056", "#e48c38", "#cb6d24", "#ae531d", "#91411b", "#783518")
  if (n <= length(base)) base[seq_len(n)] else grDevices::colorRampPalette(base)(n)
}
