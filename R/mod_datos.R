# =====================================================================
# mod_datos.R  -  Módulo 3: VER DATOS
# Tabla interactiva en tema oscuro con buscador por código, filtros
# por columna y paginación.
# =====================================================================

mod_datos_ui <- function(id) {
  ns <- NS(id)
  tags$div(class = "section-container",
    section_header(
      kicker = "BASE DE REGISTROS",
      titulo_normal = "Explorar",
      titulo_italica = "Datos",
      subtitulo = "Consulte, filtre por categoría o busque por código cada encuesta almacenada en la base de datos."
    ),

    ember_panel(
      kicker = "TABLA INTERACTIVA",
      title = "Registros de la encuesta",
      fluidRow(
        column(4, textInput(ns("buscar"), "Buscar por código (ejemplo: E012)",
                            placeholder = "E012...")),
        column(8, tags$div(style = "padding-top:28px;",
          tags$span(class = "ember-note", style = "margin-top:0;",
                    "Use también los filtros superiores de cada columna y el buscador general.")
        ))
      ),
      scroll_hint(),
      tags$div(class = "dt-responsive-wrap", DTOutput(ns("tabla")))
    ),

    section_next_cue("sec-registro", "Ir a Registrar Datos / Encuesta")
  )
}

mod_datos_server <- function(id, datos) {
  moduleServer(id, function(input, output, session) {
    output$tabla <- renderDT({
      d <- datos()
      b <- tolower(trimws(input$buscar))
      if (nzchar(b)) d <- d[grepl(b, tolower(d$Codigo), fixed = TRUE), , drop = FALSE]
      for (v in names(OPC)) d[[v]] <- factor(d[[v]], levels = OPC[[v]])
      colnames(d) <- c("Código", unname(NOMBRES[names(OPC)]))
      datatable(d, rownames = FALSE, filter = "top",
                options = list(pageLength = 10, lengthMenu = c(5, 10, 20, 50, 100),
                               autoWidth = FALSE, language = DT_ESPANOL,
                               dom = '<"dt-top"lf><"dt-scroll"t><"dt-bot"ip>'))
    })
  })
}
