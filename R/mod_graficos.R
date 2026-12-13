# =====================================================================
# mod_graficos.R  -  Módulo 5: GRÁFICOS
# Gráficos de barras y de pastel con estética oscura y paleta ámbar.
# =====================================================================

mod_graficos_ui <- function(id) {
  ns <- NS(id)
  tags$div(class = "section-container",
    section_header(
      kicker = "VISUALIZACIÓN INTERACTIVA",
      titulo_normal = "Distribución",
      titulo_italica = "Gráfica",
      subtitulo = "Explore cada variable mediante gráficos de barras o de pastel y descargue las visualizaciones en alta resolución."
    ),

    fluidRow(
      column(4,
        ember_panel(
          kicker = "CONFIGURACIÓN",
          title = "Opciones del gráfico",
          radioButtons(ns("tipo"), "Tipo de gráfico", c("Barras", "Pastel")),
          selectInput(ns("variable"), "Variable a graficar", CHOICES_VAR, width = "100%"),
          checkboxInput(ns("porcentaje"), "Mostrar porcentajes en las barras", FALSE),
          tags$div(style = "margin-top:20px;",
            downloadButton(ns("descargar"), "Descargar gráfico (PNG)", style = "width:100%;")
          )
        )
      ),
      column(8,
        ember_panel(
          kicker = "LIENZO ESTADÍSTICO",
          title = "Visualización de resultados",
          plotOutput(ns("grafico"), height = "auto")
        )
      )
    ),

    section_next_cue("sec-relacion", "Continuar a Relación de variables")
  )
}

# Dibuja el gráfico en tema oscuro elegante (pantalla y descarga PNG).
# 'ancho' = ancho real del gráfico en píxeles: en pantallas angostas
# (celular) se reducen textos y se ajustan las etiquetas.
dibujar_grafico <- function(datos, v, tipo, porcentaje = FALSE, fondo = NA, ancho = 800) {
  tab <- frec(datos, v)
  movil <- !is.null(ancho) && ancho < 560
  titulo <- if (movil) paste0(NOMBRES[[v]], "\n(n = ", sum(tab), ")")
            else paste0(NOMBRES[[v]], "  (n = ", sum(tab), ")")
  esc <- if (movil) 0.82 else 1

  op <- par(no.readonly = TRUE)
  on.exit({ layout(1); par(op) }, add = TRUE)
  par(bg = fondo, fg = "#a89d91", col.axis = "#b6aba0",
      col.lab = "#e2d8cc", col.main = "#f3ede4", family = "sans")

  if (tipo == "Barras" && movil) {
    # En celular: barras HORIZONTALES (las categorías largas se leen
    # completas a la izquierda sin pisarse entre sí).
    etiquetas <- vapply(names(tab), function(x) paste(strwrap(x, 13), collapse = "\n"), "")
    valores <- if (porcentaje) round(100 * prop.table(tab), 1) else as.numeric(tab)
    xmax <- max(valores, 1) * 1.28 + 1
    n <- length(tab)
    par(mar = c(4.6, 6.4, 4.6, 0.8), mgp = c(2.4, 0.7, 0))
    bp <- barplot(rev(valores), horiz = TRUE, axisnames = FALSE, main = titulo, las = 1,
                  cex.main = 1.22 * esc, cex.lab = 0.95 * esc, cex.axis = esc,
                  xlab = if (porcentaje) "Porcentaje (%)" else "Frecuencia",
                  xlim = c(0, xmax), col = rev(paleta(n)), border = "#17120e")
    abline(v = axTicks(1), col = "#2a221b", lty = "dotted")
    barplot(rev(valores), horiz = TRUE, axisnames = FALSE, col = rev(paleta(n)),
            border = "#17120e", add = TRUE, axes = FALSE)
    text(x = -xmax * 0.03, y = bp, labels = rev(etiquetas), xpd = TRUE,
         adj = c(1, 0.5), col = "#d4cabf", cex = 0.8 * esc)
    text(rev(valores), bp, labels = if (porcentaje) paste0(rev(valores), " %") else rev(valores),
         pos = 4, col = "#f5b056", font = 2, cex = 0.95 * esc)
  } else if (tipo == "Barras") {
    etiquetas <- vapply(names(tab), function(x)
      paste(strwrap(x, if (movil) 9 else 13), collapse = "\n"), "")
    valores <- if (porcentaje) round(100 * prop.table(tab), 1) else as.numeric(tab)
    ymax <- max(valores, 1) * 1.24 + 1
    par(mar = if (movil) c(7.2, 3.6, 4.6, 0.8) else c(6.8, 5, 4.2, 2))
    bp <- barplot(valores, axisnames = FALSE, main = titulo, las = 1,
                  cex.main = 1.22 * esc, cex.lab = 0.95 * esc, cex.axis = esc,
                  ylab = if (porcentaje) "Porcentaje (%)" else "Frecuencia",
                  ylim = c(0, ymax), col = paleta(length(tab)),
                  border = "#17120e")
    abline(h = axTicks(2), col = "#2a221b", lty = "dotted")
    barplot(valores, axisnames = FALSE, col = paleta(length(tab)), border = "#17120e",
            add = TRUE, axes = FALSE)
    text(x = bp, y = -ymax * 0.04, labels = etiquetas, xpd = TRUE,
         adj = c(0.5, 1), col = "#d4cabf", cex = 0.84 * esc)
    text(bp, valores, labels = if (porcentaje) paste0(valores, " %") else valores,
         pos = 3, col = "#f5b056", font = 2, cex = 0.95 * esc)
  } else {
    tab2 <- tab[tab > 0]
    pct <- round(prop.table(tab2) * 100, 1)
    colores <- paleta(length(tab2))
    # Dos paneles: arriba el pastel, abajo la leyenda. Así la leyenda
    # nunca se superpone a los porcentajes del gráfico.
    ncol_leg <- if (movil) 1 else 2
    filas_leg <- ceiling(length(tab2) / ncol_leg)
    alto_leg <- min(0.42, 0.06 + (if (movil) 0.05 else 0.055) * filas_leg)
    layout(matrix(1:2, nrow = 2), heights = c(1 - alto_leg, alto_leg))

    par(mar = c(0.5, 1, if (movil) 4.2 else 3.4, 1), col = "#e2d8cc")
    pie(tab2, labels = paste0(pct, " %"), main = titulo, col = colores,
        border = "#17120e", radius = if (movil) 0.9 else 0.86,
        cex = 0.95 * esc, cex.main = 1.22 * esc, col.main = "#f3ede4")

    par(mar = c(0.3, 0.2, 0, 0.2))
    plot.new()
    legend("top", legend = paste0(names(tab2), " (", pct, " %)"),
           fill = colores, border = "#17120e", ncol = ncol_leg, bty = "n",
           cex = 0.84 * esc, text.col = "#e2d8cc", x.intersp = 0.5)
  }
}

mod_graficos_server <- function(id, datos) {
  moduleServer(id, function(input, output, session) {
    # Ancho real del gráfico en el navegador (para adaptarlo al celular)
    ancho_grafico <- function() {
      w <- session$clientData[[paste0("output_", session$ns("grafico"), "_width")]]
      if (is.null(w) || w <= 0) 800 else w
    }

    output$grafico <- renderPlot({
      validate(need(nrow(datos()) > 0, "No existen registros para graficar."))
      dibujar_grafico(datos(), input$variable, input$tipo, input$porcentaje,
                      fondo = "transparent", ancho = ancho_grafico())
    }, bg = "transparent", res = 104,
       height = function() if (ancho_grafico() < 560) 470 else 490)

    output$descargar <- downloadHandler(
      filename = function() paste0("grafico_", input$variable, "_", tolower(input$tipo), ".png"),
      content = function(file) {
        png(file, width = 1100, height = 680, res = 120, bg = "#14100c")
        on.exit(dev.off())
        dibujar_grafico(datos(), input$variable, input$tipo, input$porcentaje, fondo = "#14100c")
      }
    )
  })
}
