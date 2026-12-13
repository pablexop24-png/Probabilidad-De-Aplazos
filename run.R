# =====================================================================
# run.R - Lanza la aplicación y la abre en el navegador.
# Uso (desde la carpeta del proyecto):   Rscript run.R
# =====================================================================
args <- commandArgs(trailingOnly = FALSE)
script <- sub("^--file=", "", args[grep("^--file=", args)])
if (length(script) == 1) setwd(dirname(normalizePath(script)))

shiny::runApp(".", launch.browser = TRUE, port = 3838)
