# =====================================================================
# mod_inicio.R  -  Módulo 1: INICIO
# Hero editorial oscuro con toques ámbar, métricas clave en vivo
# y presentación del estudio con foto atmosférica.
# =====================================================================

mod_inicio_ui <- function(id) {
  ns <- NS(id)
  tagList(
    # ----- HERO FULL-VIEWPORT -----
    tags$div(class = "hero-stage",
      tags$div(class = "section-container",
        tags$div(class = "hero-content",
          tags$span(class = "kicker", "UAGRM · FICCT · PROBABILIDAD Y ESTADÍSTICA I"),
          tags$h1(class = "hero-title",
            "Análisis de", tags$br(),
            tags$em("Aplazos"), " Académicos"
          ),
          tags$p(class = "hero-sub",
            "Sistema interactivo de registro y análisis estadístico sobre las materias con mayor ",
            "frecuencia de reprobación en el primer semestre de la FICCT y los factores asociados ",
            "al rendimiento estudiantil."
          ),
          tags$div(class = "hero-actions",
            tags$a(href = "#sec-registro", class = "btn-ember-primary",
                   icon("pen-nib"), " Responder encuesta"),
            tags$a(href = "#sec-estadisticas", class = "btn-ember-ghost",
                   "Explorar resultados ", icon("arrow-down"))
          )
        ),

        # Franja de 4 KPIs en vivo sobre el cierre del Hero
        tags$div(class = "kpi-grid-4",
          uiOutput(ns("total")),
          uiOutput(ns("materia")),
          uiOutput(ns("reprobados")),
          uiOutput(ns("riesgo"))
        ),

        tags$a(href = "#sec-filosofia", class = "hero-scroll-cue",
          tags$span("Desliza para explorar"),
          tags$span(class = "hero-scroll-line")
        )
      )
    ),

    # ----- BANDA EDITORIAL: SOBRE EL ESTUDIO -----
    tags$div(id = "sec-filosofia", class = "philosophy-band",
      tags$div(class = "section-container",
        tags$div(class = "philosophy-grid",
          tags$div(class = "reveal",
            tags$span(class = "kicker", "MARCO DE LA INVESTIGACIÓN"),
            tags$h2(class = "sec-title", "Sobre el", tags$em("Estudio")),
            tags$p(class = "sec-sub",
              "El ingreso universitario marca una transición decisiva. Esta plataforma reúne ",
              "respuestas anónimas en una base de datos en Excel para medir con rigor descriptivo ",
              "qué asignaturas concentran mayores aplazos y cómo se relacionan con los hábitos ",
              "de estudio, la asistencia y la preparación previa."
            ),
            tags$ul(class = "var-editorial-list",
              lapply(seq_along(NOMBRES), function(i) {
                tags$li(
                  tags$span(class = "var-num", sprintf("0%d.", i)),
                  tags$span(unname(NOMBRES[[i]]))
                )
              })
            ),
            uiOutput(ns("estadoBD"))
          ),
          tags$div(class = "photo-frame reveal",
            tags$img(src = "img/estudiantes.jpg", alt = "Estudiantes universitarios estudiando"),
            tags$div(class = "photo-caption",
                     "Primer Semestre · Ingeniería en Ciencias de la Computación y Telecomunicaciones")
          )
        )
      )
    )
  )
}

mod_inicio_server <- function(id, datos) {
  moduleServer(id, function(input, output, session) {

    output$total <- renderUI({
      kpi_card(nrow(datos()), "Total de encuestados", icono = "users", tono = "amber",
               sub = "Registros activos en base")
    })

    output$materia <- renderUI({
      m <- materia_top(datos())
      kpi_card(tags$span(class = "kpi-sm-text", m), "Materia con más aplazos",
               icono = "book", tono = "crimson", sub = "Mayor frecuencia de reprobación")
    })

    output$reprobados <- renderUI({
      d <- datos()
      texto <- if (nrow(d) == 0) "Sin datos" else
        paste0(round(100 * mean(d$NumReprobadas != "Ninguna"), 1), " %")
      kpi_card(texto, "Al menos un aplazo", icono = "user-times", tono = "amber",
               sub = "Estudiantes con ≥ 1 materia")
    })

    output$riesgo <- renderUI({
      r <- calcular_riesgo(datos())
      texto <- if (is.null(r)) "Sin datos" else sum(r$Nivel == "Alto")
      kpi_card(texto, "Riesgo académico alto", icono = "exclamation-triangle",
               tono = "crimson", sub = "Semáforo orientativo (3-4 pts)")
    })

    output$estadoBD <- renderUI({
      d <- datos()
      tags$div(class = "db-pill-bar",
        tags$span(icon("database", style = "color:#e09341;margin-right:6px;"),
                  tags$strong("Base activa: "), tags$code(RUTA_BD)),
        tags$span(tags$strong("Registros: "), nrow(d)),
        tags$span(tags$strong("Muestra base: "), tags$code(RUTA_MUESTRA))
      )
    })
  })
}
