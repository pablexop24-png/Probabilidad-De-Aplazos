# =====================================================================
# mod_relacion.R  -  Módulo 6: RELACIÓN DE VARIABLES
# Tabla de contingencia (cruce de 2 variables), porcentajes por fila,
# gráfico de barras apiladas en tema oscuro y prueba chi-cuadrado.
# =====================================================================

mod_relacion_ui <- function(id) {
  ns <- NS(id)
  tags$div(class = "section-container",
    section_header(
      kicker = "ANÁLISIS BIVARIADO",
      titulo_normal = "Relación entre",
      titulo_italica = "Variables",
      subtitulo = "Tablas de contingencia, porcentajes por fila, gráfico apilado y prueba de independencia chi-cuadrado (χ²)."
    ),

    ember_panel(
      kicker = "CRUCE DE VARIABLES",
      title = "Seleccione las dimensiones a comparar",
      fluidRow(
        column(6, selectInput(ns("fila"), "Variable en filas", CHOICES_VAR,
                              selected = "HorasEstudio", width = "100%")),
        column(6, selectInput(ns("col"), "Variable en columnas", CHOICES_VAR,
                              selected = "NumReprobadas", width = "100%"))
      ),
      tags$div(class = "preset-row",
        tags$span(class = "preset-label", "Cruces del estudio:"),
        actionButton(ns("pHoras"), "Horas vs Reprobadas", class = "btn-preset"),
        actionButton(ns("pAsist"), "Asistencia vs Reprobadas", class = "btn-preset"),
        actionButton(ns("pPrep"),  "Preparación vs Reprobadas", class = "btn-preset")
      )
    ),

    fluidRow(
      column(6,
        ember_panel(kicker = "CONTEO OBSERVADO", title = "Frecuencias absolutas",
                    scroll_hint(), tableOutput(ns("absolutas")))
      ),
      column(6,
        ember_panel(kicker = "DISTRIBUCIÓN CONDICIONAL", title = "Porcentajes por fila (%)",
                    scroll_hint(), tableOutput(ns("porcentajes")))
      )
    ),

    fluidRow(
      column(7,
        ember_panel(kicker = "COMPARACIÓN VISUAL", title = "Gráfico de barras apiladas (% por fila)",
                    plotOutput(ns("grafico"), height = "auto"))
      ),
      column(5,
        ember_panel(kicker = "INFERENCIA ESTADÍSTICA", title = "Prueba chi-cuadrado",
                    uiOutput(ns("chi")))
      )
    ),

    section_next_cue("sec-apoyo", "Continuar al Plan de apoyo")
  )
}

mod_relacion_server <- function(id, datos) {
  moduleServer(id, function(input, output, session) {

    # Accesos rápidos a los 3 cruces principales de la investigación
    observeEvent(input$pHoras, {
      updateSelectInput(session, "fila", selected = "HorasEstudio")
      updateSelectInput(session, "col",  selected = "NumReprobadas")
    })
    observeEvent(input$pAsist, {
      updateSelectInput(session, "fila", selected = "Asistencia")
      updateSelectInput(session, "col",  selected = "NumReprobadas")
    })
    observeEvent(input$pPrep, {
      updateSelectInput(session, "fila", selected = "Preparacion")
      updateSelectInput(session, "col",  selected = "NumReprobadas")
    })

    tabla_cruce <- reactive({
      d <- datos()
      validate(need(nrow(d) > 0, "No existen registros."),
               need(input$fila != input$col, "Seleccione dos variables distintas."))
      table(factor(d[[input$fila]], levels = OPC[[input$fila]]),
            factor(d[[input$col]], levels = OPC[[input$col]]),
            dnn = c(NOMBRES[[input$fila]], NOMBRES[[input$col]]))
    })

    a_df <- function(t, total = TRUE) {
      m <- as.data.frame.matrix(t)
      if (total) { m$Total <- rowSums(m); m <- rbind(m, Total = colSums(m)) }
      res <- data.frame(Categoria = rownames(m), m, check.names = FALSE,
                        stringsAsFactors = FALSE)
      names(res)[1] <- names(dimnames(t))[1]
      rownames(res) <- NULL
      res
    }

    output$absolutas <- renderTable(a_df(tabla_cruce()), striped = TRUE, digits = 0)

    output$porcentajes <- renderTable({
      t <- tabla_cruce()
      rs <- rowSums(t)
      p <- round(100 * t / ifelse(rs == 0, 1, rs), 1)
      a_df(p, total = FALSE)
    }, striped = TRUE, digits = 1)

    # Ancho real del gráfico en el navegador (para adaptarlo al celular)
    ancho_grafico <- function() {
      w <- session$clientData[[paste0("output_", session$ns("grafico"), "_width")]]
      if (is.null(w) || w <= 0) 800 else w
    }

    output$grafico <- renderPlot({
      t <- tabla_cruce()
      rs <- rowSums(t)
      p <- 100 * t / ifelse(rs == 0, 1, rs)
      colores <- paleta(ncol(p))
      movil <- ancho_grafico() < 560
      esc <- if (movil) 0.82 else 1
      etiquetas <- vapply(rownames(p), function(x)
        paste(strwrap(x, if (movil) 8 else 12), collapse = "\n"), "")
      titulo <- paste(names(dimnames(t))[2], "según", tolower(names(dimnames(t))[1]))
      titulo_wrap <- paste(strwrap(titulo, if (movil) 30 else 46), collapse = "\n")

      op <- par(no.readonly = TRUE)
      on.exit({ layout(1); par(op) }, add = TRUE)

      n_col_leg <- min(ncol(p), if (movil) 2 else 4)
      h_top <- if (movil) 0.34 else if (ncol(p) > 4) 0.30 else 0.23
      layout(matrix(c(1, 2), nrow = 2), heights = c(h_top, 1 - h_top))

      # Panel superior: título + leyenda horizontal (nunca se superpone a las barras)
      par(bg = "transparent", mar = c(0, 0.5, 0.4, 0.5))
      plot.new()
      text(0.5, 0.84, titulo_wrap, col = "#f3ede4", font = 2, cex = 1.08 * esc, adj = c(0.5, 0.5))
      legend("bottom", legend = colnames(p), fill = colores, border = "#17120e",
             ncol = n_col_leg, bty = "n", cex = 0.86 * esc, text.col = "#e2d8cc",
             title = names(dimnames(t))[2], title.col = "#f5b056")

      # Panel inferior: barras apiladas al 100% con todas las etiquetas garantizadas
      par(bg = "transparent", fg = "#a89d91", col.axis = "#b6aba0",
          col.lab = "#e2d8cc", mar = if (movil) c(6.2, 3.6, 0.8, 0.6) else c(5.8, 4.8, 0.8, 1.5))
      bp <- barplot(t(p), col = colores, axisnames = FALSE, ylab = "% por fila",
                    ylim = c(0, 105), las = 1, border = "#17120e",
                    cex.axis = esc, cex.lab = esc)
      abline(h = seq(0, 100, 20), col = "#2a221b", lty = "dotted")
      barplot(t(p), col = colores, axisnames = FALSE, border = "#17120e",
              add = TRUE, axes = FALSE)
      text(x = bp, y = -5, labels = etiquetas, xpd = TRUE,
           adj = c(0.5, 1), col = "#d4cabf", cex = 0.84 * esc)
    }, bg = "transparent", res = 104,
       height = function() if (ancho_grafico() < 560) 470 else 430)

    output$chi <- renderUI({
      t <- tabla_cruce()
      t2 <- t[rowSums(t) > 0, colSums(t) > 0, drop = FALSE]
      if (nrow(t2) < 2 || ncol(t2) < 2)
        return(tags$p(class = "ember-note", "No hay suficientes categorías con datos para aplicar la prueba."))
      test <- suppressWarnings(chisq.test(t2))
      pval <- test$p.value
      asociado <- pval < 0.05
      tagList(
        tags$div(class = "chi-stat-grid",
          tags$div(class = "chi-stat-box",
            tags$span("Chi-cuadrado"),
            tags$strong(round(unname(test$statistic), 3))
          ),
          tags$div(class = "chi-stat-box",
            tags$span("Grados lib."),
            tags$strong(unname(test$parameter))
          ),
          tags$div(class = "chi-stat-box",
            tags$span("Valor p"),
            tags$strong(if (pval < 0.001) "< 0.001" else round(pval, 4))
          )
        ),
        tags$div(class = if (asociado) "ember-alert ember-alert-danger" else "ember-alert ember-alert-sage",
          if (asociado) "Valor p < 0.05: se sugiere ASOCIACIÓN estadística entre las variables en la muestra."
          else "Valor p ≥ 0.05: no hay evidencia suficiente de asociación en la muestra."
        ),
        if (any(test$expected < 5))
          tags$div(class = "ember-alert",
                   "Advertencia: existen frecuencias esperadas menores a 5; interprete el resultado de forma orientativa."),
        tags$span(class = "ember-note",
                  "Nota metodológica: una asociación estadística observada en la muestra no demuestra relación de causalidad.")
      )
    })
  })
}
