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
          plotOutput(ns("grafico"), height = 490)
        )
      )
    ),

    section_next_cue("sec-relacion", "Continuar a Relación de variables")
  )
}

# Dibuja el gráfico en tema oscuro elegante (pantalla y descarga PNG)
dibujar_grafico <- function(datos, v, tipo, porcentaje = FALSE, fondo = NA) {
  tab <- frec(datos, v)
  titulo <- paste0(NOMBRES[[v]], "  (n = ", sum(tab), ")")

  op <- par(no.readonly = TRUE)
  on.exit(par(op), add = TRUE)
  par(bg = fondo, fg = "#a89d91", col.axis = "#b6aba0",
      col.lab = "#e2d8cc", col.main = "#f3ede4", family = "sans")

  if (tipo == "Barras") {
    etiquetas <- vapply(names(tab), function(x) paste(strwrap(x, 13), collapse = "\n"), "")
    valores <- if (porcentaje) round(100 * prop.table(tab), 1) else as.numeric(tab)
    ymax <- max(valores, 1) * 1.24 + 1
    par(mar = c(6.8, 5, 4.2, 2))
    bp <- barplot(valores, axisnames = FALSE, main = titulo, las = 1,
                  cex.main = 1.22, cex.lab = 0.95,
                  ylab = if (porcentaje) "Porcentaje (%)" else "Frecuencia",
                  ylim = c(0, ymax), col = paleta(length(tab)),
                  border = "#17120e")
    abline(h = axTicks(2), col = "#2a221b", lty = "dotted")
    barplot(valores, axisnames = FALSE, col = paleta(length(tab)), border = "#17120e",
            add = TRUE, axes = FALSE)
    text(x = bp, y = -ymax * 0.04, labels = etiquetas, xpd = TRUE,
         adj = c(0.5, 1), col = "#d4cabf", cex = 0.84)
    text(bp, valores, labels = if (porcentaje) paste0(valores, " %") else valores,
         pos = 3, col = "#f5b056", font = 2, cex = 0.95)
  } else {
    tab2 <- tab[tab > 0]
    pct <- round(prop.table(tab2) * 100, 1)
    colores <- paleta(length(tab2))
    par(mar = c(1.5, 1, 4, 1))
    pie(tab2, labels = paste0(pct, " %"), main = titulo, col = colores,
        border = "#17120e", cex = 0.95, cex.main = 1.25, col.main = "#f3ede4")
    legend("topright", legend = names(tab2), fill = colores, border = "#17120e",
           cex = 0.9, bty = "n", text.col = "#e2d8cc")
  }
}

mod_graficos_server <- function(id, datos) {
  moduleServer(id, function(input, output, session) {
    output$grafico <- renderPlot({
      validate(need(nrow(datos()) > 0, "No existen registros para graficar."))
      dibujar_grafico(datos(), input$variable, input$tipo, input$porcentaje, fondo = "transparent")
    }, bg = "transparent", res = 104)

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
