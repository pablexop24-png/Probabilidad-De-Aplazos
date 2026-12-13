# =====================================================================
# mod_estadisticas.R  -  Módulo 4: ESTADÍSTICAS
# Frecuencias absolutas, relativas, porcentajes, acumulados y moda.
# Diseño editorial estilo carta/menú con barras de progreso ámbar.
# =====================================================================

mod_estadisticas_ui <- function(id) {
  ns <- NS(id)
  tags$div(class = "section-container",
    section_header(
      kicker = "ESTADÍSTICA DESCRIPTIVA",
      titulo_normal = "Frecuencias y",
      titulo_italica = "Tendencias",
      subtitulo = "Cálculo automático de frecuencias absolutas, relativas, porcentajes, acumulados y moda para cada variable del estudio."
    ),

    tags$div(class = "kpi-grid-4 reveal", style = "margin-bottom:28px;",
      uiOutput(ns("vb1")),
      uiOutput(ns("vb2")),
      uiOutput(ns("vb3")),
      uiOutput(ns("vb4"))
    ),

    fluidRow(
      column(7,
        ember_panel(
          kicker = "DISTRIBUCIÓN POR VARIABLE",
          title = "Tabla de frecuencias",
          selectInput(ns("variable"), "Seleccione una variable", CHOICES_VAR, width = "100%"),
          scroll_hint(),
          tableOutput(ns("tablaFrec")),
          uiOutput(ns("modaVar"))
        )
      ),
      column(5,
        ember_panel(
          kicker = "RANKING DE ASIGNATURAS",
          title = "Porcentaje por materia reprobada",
          uiOutput(ns("tablaMaterias")),
          tags$span(class = "ember-note",
                    "Cada estudiante marcó la materia de mayor dificultad; los porcentajes se calculan sobre el total de encuestados.")
        )
      )
    ),

    tags$details(class = "ember-details reveal",
      tags$summary("Ver resumen estadístico completo (todas las variables)"),
      verbatimTextOutput(ns("resultado"))
    ),

    section_next_cue("sec-graficos", "Continuar a Gráficos")
  )
}

mod_estadisticas_server <- function(id, datos) {
  moduleServer(id, function(input, output, session) {

    output$vb1 <- renderUI({
      kpi_card(nrow(datos()), "Estudiantes registrados", icono = "users", tono = "amber")
    })
    output$vb2 <- renderUI({
      kpi_card(tags$span(class = "kpi-sm-text", materia_top(datos())),
               "Materia con más aplazos", icono = "book", tono = "crimson")
    })
    output$vb3 <- renderUI({
      d <- datos()
      texto <- if (nrow(d) == 0) "Sin datos" else
        paste0(round(100 * mean(d$NumReprobadas != "Ninguna"), 1), " %")
      kpi_card(texto, "Con al menos una reprobada", icono = "user-times", tono = "amber")
    })
    output$vb4 <- renderUI({
      d <- datos()
      texto <- if (nrow(d) == 0) "Sin datos" else moda(frec(d, "HorasEstudio"))
      kpi_card(tags$span(class = "kpi-sm-text", texto),
               "Horas de estudio (moda)", icono = "clock", tono = "sage")
    })

    output$tablaFrec <- renderTable({
      req(nrow(datos()) > 0)
      tabla_frecuencias(datos(), input$variable)
    }, striped = TRUE, hover = TRUE, na = "", digits = 4)

    output$modaVar <- renderUI({
      d <- datos()
      if (nrow(d) == 0) return(tags$p(class = "ember-note", "No existen registros en la base."))
      tab <- frec(d, input$variable)
      tags$div(class = "moda-banner",
        tags$strong("Moda: "), moda(tab),
        sprintf(" — %d estudiantes (%s %%)", max(tab), round(100 * max(tab) / sum(tab), 1))
      )
    })

    # Ranking estilizado con barras ámbar (mantiene el mismo outputId tablaMaterias)
    output$tablaMaterias <- renderUI({
      d <- datos()
      if (nrow(d) == 0) return(tags$p(class = "ember-note", "Sin datos para mostrar."))
      tp <- frec(d, "MateriaReprobada")
      tp <- tp[names(tp) != "Ninguna"]
      res <- data.frame(
        Materia = names(tp),
        Estudiantes = as.integer(tp),
        Pct = round(100 * as.integer(tp) / nrow(d), 1),
        stringsAsFactors = FALSE
      )
      res <- res[order(-res$Estudiantes), ]
      max_pct <- max(res$Pct, 1)

      tagList(lapply(seq_len(nrow(res)), function(i) {
        ancho <- round(100 * res$Pct[i] / max_pct, 1)
        tags$div(class = "subject-row",
          tags$div(class = "subject-row-top",
            tags$span(class = "subject-name", res$Materia[i]),
            tags$span(class = "subject-meta",
              tags$span(paste0(res$Estudiantes[i], " est.")),
              paste0(res$Pct[i], " %")
            )
          ),
          tags$div(class = "subject-bar-track",
            tags$div(class = "subject-bar-fill", style = paste0("width:", ancho, "%;"))
          )
        )
      }))
    })

    output$resultado <- renderPrint({
      d <- datos()
      if (nrow(d) == 0) { cat("No existen registros."); return(invisible()) }
      cat(strrep("=", 45), "\n            RESUMEN DEL ESTUDIO\n", strrep("=", 45), "\n\n")
      cat("Total de estudiantes encuestados:", nrow(d), "\n\n")
      for (v in names(OPC)) {
        tab <- frec(d, v)
        cat(strrep("=", 45), "\n", NOMBRES[[v]], "\n", strrep("=", 45), "\n\n", sep = "")
        cat("Frecuencias\n"); print(tab)
        cat("\nPorcentajes (%)\n"); print(round(prop.table(tab) * 100, 2))
        cat("\nModa:", moda(tab), "\n\n")
      }
    })
  })
}
