# =====================================================================
# mod_apoyo.R  -  Módulo 7: PLAN DE APOYO
# Recomendaciones automáticas para la facultad según un umbral (%) y
# semáforo de riesgo por estudiante (Alto / Medio / Bajo).
# =====================================================================

mod_apoyo_ui <- function(id) {
  ns <- NS(id)
  tags$div(class = "section-container",
    section_header(
      kicker = "INTERVENCIÓN ACADÉMICA",
      titulo_normal = "Plan de",
      titulo_italica = "Apoyo",
      subtitulo = "Ajuste el umbral prioritario para generar acciones recomendadas para la facultad y consultar el semáforo de riesgo por estudiante."
    ),

    ember_panel(
      kicker = "CRITERIO DE DECISIÓN",
      title = "Umbral de prioridad (%)",
      sliderInput(ns("umbral"), "Un factor se considera prioritario a partir del:",
                  min = 10, max = 70, value = 30, step = 5, post = " %", width = "100%"),
      tags$span(class = "ember-note",
                "Las recomendaciones de prioridad alta se destacan con borde carmesí y las de prioridad media en ámbar.")
    ),

    tags$div(style = "margin: 34px 0 18px;",
      tags$span(class = "kicker", style = "margin-bottom:6px;", "DIAGNÓSTICO AUTOMÁTICO"),
      tags$h3(class = "panel-title", style = "font-size:30px;", "Acciones sugeridas para la facultad")
    ),
    uiOutput(ns("recomendaciones")),

    tags$div(style = "margin: 18px 0 18px;",
      tags$span(class = "kicker", style = "margin-bottom:6px;", "ALERTA TEMPRANA"),
      tags$h3(class = "panel-title", style = "font-size:30px;", "Semáforo de riesgo por estudiante (orientativo)")
    ),
    tags$div(class = "kpi-grid-3",
      uiOutput(ns("alto")),
      uiOutput(ns("medio")),
      uiOutput(ns("bajo"))
    ),

    ember_panel(
      kicker = "DETALLE INDIVIDUAL",
      title = "Perfil orientativo por código de estudiante",
      scroll_hint(),
      tags$div(class = "dt-responsive-wrap", DTOutput(ns("tablaRiesgo"))),
      tags$span(class = "ember-note",
                "Puntaje (+1 por factor): menos de 3 h de estudio, asistencia menor al 80 %, ",
                "preparación previa regular o mala, y falta de base previa como dificultad. ",
                "Nivel: Bajo (0–1), Medio (2), Alto (3–4). Es una orientación, no un diagnóstico.")
    ),

    section_next_cue("sec-datos", "Continuar a Ver Datos")
  )
}

generar_recomendaciones <- function(d, u) {
  n <- nrow(d)
  pct <- function(x) round(100 * sum(x) / n, 1)
  items <- list()
  agregar <- function(titulo, evidencia, accion, alta) {
    items[[length(items) + 1]] <<- tags$div(
      class = paste("rec-card ember-card", if (alta) "rec-alta" else "rec-media"),
      tags$div(class = "rec-head",
        tags$h4(class = "rec-title", titulo),
        tags$span(class = paste("rec-badge", if (alta) "rec-badge-alta" else "rec-badge-media"),
                  if (alta) "Prioridad Alta" else "Prioridad Media")
      ),
      tags$p(tags$strong("Evidencia: "), evidencia),
      tags$p(tags$strong("Acción sugerida: "), accion)
    )
  }

  # 1) Materia con más aplazos
  tp <- frec(d, "MateriaReprobada"); tp <- tp[names(tp) != "Ninguna"]
  if (sum(tp) > 0) {
    top <- names(which.max(tp))
    p <- pct(d$MateriaReprobada == top)
    agregar(paste("Reforzamiento en", top),
            sprintf("%s %% (%d de %d estudiantes) reporta esta materia como la reprobada.", p, max(tp), n),
            "Organizar tutorías o cursos de nivelación y revisar el plan de apoyo para esta asignatura.",
            p >= u)
  }
  # 2) Horas de estudio
  p <- pct(d$HorasEstudio == "Menos de 3")
  if (p >= u) agregar("Hábitos de estudio",
    sprintf("%s %% de los estudiantes dedica menos de 3 horas semanales al estudio.", p),
    "Ofrecer talleres de organización del tiempo y técnicas de estudio; promover grupos de estudio.",
    p >= u + 20)
  # 3) Asistencia
  p <- pct(d$Asistencia %in% c("Menos de 60 %", "60 % a 79 %"))
  if (p >= u) agregar("Asistencia a clases",
    sprintf("%s %% de los estudiantes tuvo una asistencia menor al 80 %%.", p),
    "Implementar seguimiento y alertas tempranas de inasistencia, y orientación a los estudiantes afectados.",
    p >= u + 20)
  # 4) Preparación previa
  p <- pct(d$Preparacion %in% c("Regular", "Mala"))
  if (p >= u) agregar("Preparación previa",
    sprintf("%s %% de los estudiantes considera su preparación previa regular o mala.", p),
    "Plantear un curso de nivelación en matemática y lógica al inicio del semestre y evaluar una prueba diagnóstica al ingreso.",
    p >= u + 20)
  # 5) Rendimiento
  p <- pct(d$NotaFinal == "Menos de 51")
  if (p >= u) agregar("Rendimiento académico",
    sprintf("%s %% de los estudiantes obtuvo una nota promedio menor a 51.", p),
    "Reforzar el acompañamiento académico durante el semestre y la retroalimentación de las evaluaciones.",
    p >= u + 20)
  # 6) Principal dificultad señalada
  td <- frec(d, "Dificultad")
  topd <- names(which.max(td))
  p <- pct(d$Dificultad == topd)
  accion <- switch(topd,
    "Falta de base previa" = "Reforzar contenidos base con cursos de nivelación y material de repaso.",
    "Poco tiempo de estudio" = "Promover la planificación del tiempo y reducir la sobrecarga fuera de clases.",
    "Complejidad de los contenidos" = "Ofrecer tutorías con ejercicios guiados y materiales graduados por nivel.",
    "Metodología de enseñanza" = "Recoger retroalimentación estudiantil y promover metodologías activas en las asignaturas iniciales.",
    "Revisar con los estudiantes las dificultades mencionadas como «Otra» para identificar acciones específicas.")
  agregar(paste("Dificultad más señalada:", topd),
          sprintf("%s %% de los estudiantes la indicó como su principal dificultad.", p),
          accion, p >= u)
  items
}

mod_apoyo_server <- function(id, datos) {
  moduleServer(id, function(input, output, session) {

    riesgo <- reactive(calcular_riesgo(datos()))

    output$recomendaciones <- renderUI({
      d <- datos()
      if (nrow(d) == 0)
        return(ember_panel(tags$p(class = "ember-note", "Registre datos para generar recomendaciones automáticas.")))
      tags$div(class = "rec-grid", generar_recomendaciones(d, input$umbral))
    })

    contar <- function(nivel) { r <- riesgo(); if (is.null(r)) 0 else sum(r$Nivel == nivel) }
    caja <- function(nivel, tono, sub) {
      renderUI({
        r <- riesgo(); n <- contar(nivel)
        pct <- if (is.null(r)) "" else paste0(" (", round(100 * n / nrow(r), 1), " %)")
        kpi_card(paste0(n, pct), paste("Riesgo", tolower(nivel)),
                 icono = "circle", tono = tono, sub = sub)
      })
    }
    output$alto  <- caja("Alto",  "crimson", "3 a 4 factores presentes")
    output$medio <- caja("Medio", "amber",   "2 factores presentes")
    output$bajo  <- caja("Bajo",  "sage",    "0 a 1 factor presente")

    output$tablaRiesgo <- renderDT({
      r <- riesgo()
      validate(need(!is.null(r), "No existen registros."))
      colnames(r) <- c("Código", "Materia reprobada", "Puntaje", "Nivel", "Apoyo sugerido")
      tabla <- datatable(r, rownames = FALSE, filter = "top",
                         options = list(pageLength = 10, autoWidth = FALSE, language = DT_ESPANOL,
                                        dom = '<"dt-top"lf><"dt-scroll"t><"dt-bot"ip>',
                                        order = list(list(2, "desc"))))
      tabla <- formatStyle(tabla, "Nivel", fontWeight = "bold",
        backgroundColor = styleEqual(
          c("Alto", "Medio", "Bajo"),
          c("rgba(217, 83, 79, 0.24)", "rgba(224, 147, 65, 0.24)", "rgba(109, 194, 140, 0.20)")
        ),
        color = styleEqual(
          c("Alto", "Medio", "Bajo"),
          c("#ff9c96", "#f5c37a", "#9ce0b5")
        )
      )
      tabla
    })
  })
}
