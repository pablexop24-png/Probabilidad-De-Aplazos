# =====================================================================
# utils_ui.R
# Componentes visuales reutilizables para el tema editorial oscuro
# con acentos ámbar/naranja (diseño de una sola hoja).
# =====================================================================

# Encabezado editorial de cada sección (kicker ámbar + título serif)
section_header <- function(kicker, titulo_normal, titulo_italica = NULL,
                           subtitulo = NULL, align = c("center", "left")) {
  align <- match.arg(align)
  tags$div(
    class = paste0("sec-head sec-head-", align, " reveal"),
    tags$span(class = "kicker", kicker),
    tags$h2(class = "sec-title",
      titulo_normal,
      if (!is.null(titulo_italica)) tagList(" ", tags$em(titulo_italica))
    ),
    if (!is.null(subtitulo)) tags$p(class = "sec-sub", subtitulo)
  )
}

# Tarjeta KPI minimalista oscura (reemplaza valueBox de shinydashboard)
kpi_card <- function(valor, etiqueta, icono = NULL, tono = c("amber", "crimson", "sage", "neutral"),
                     sub = NULL) {
  tono <- match.arg(tono)
  tags$div(
    class = paste("kpi-card ember-card", paste0("kpi-", tono)),
    tags$div(class = "kpi-top",
      tags$span(class = "kpi-label", etiqueta),
      if (!is.null(icono)) tags$span(class = "kpi-icon", icon(icono))
    ),
    tags$div(class = "kpi-value", valor),
    if (!is.null(sub)) tags$div(class = "kpi-sub", sub)
  )
}

# Panel / tarjeta editorial oscura
ember_panel <- function(..., title = NULL, kicker = NULL, class = "", header_right = NULL) {
  tags$div(
    class = paste("ember-panel ember-card", class),
    if (!is.null(title) || !is.null(kicker)) {
      tags$div(class = "ember-panel-head",
        tags$div(
          if (!is.null(kicker)) tags$span(class = "panel-kicker", kicker),
          if (!is.null(title)) tags$h3(class = "panel-title", title)
        ),
        if (!is.null(header_right)) tags$div(class = "panel-head-right", header_right)
      )
    },
    tags$div(class = "ember-panel-body", ...)
  )
}

# Aviso que solo aparece en pantallas angostas (CSS .scroll-hint)
scroll_hint <- function() {
  tags$p(class = "scroll-hint", icon("arrows-alt-h"), " Desliza la tabla para ver todas las columnas")
}

# Pie sutil de sección para invitar a seguir bajando al próximo apartado
section_next_cue <- function(target_id, label) {
  tags$div(
    class = "sec-next-wrap",
    tags$a(
      href = paste0("#", target_id),
      class = "sec-next-link smooth-scroll",
      tags$span(class = "sec-next-label", label),
      tags$span(class = "sec-next-arrow", icon("arrow-down"))
    )
  )
}
