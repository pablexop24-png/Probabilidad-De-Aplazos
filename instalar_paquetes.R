# =====================================================================
# instalar_paquetes.R - Instala los paquetes que necesita el sistema.
# Ejecutar UNA sola vez:   Rscript instalar_paquetes.R
# =====================================================================
paquetes <- c("shiny", "shinydashboard", "DT", "readxl", "writexl")
faltan <- paquetes[!vapply(paquetes, requireNamespace, logical(1), quietly = TRUE)]

if (length(faltan) == 0) {
  message("Todos los paquetes ya están instalados.")
} else {
  message("Instalando: ", paste(faltan, collapse = ", "))
  lib <- Sys.getenv("R_LIBS_USER")
  dir.create(lib, recursive = TRUE, showWarnings = FALSE)
  install.packages(faltan, lib = lib, repos = "https://cloud.r-project.org")
}
