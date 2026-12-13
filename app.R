# =====================================================================
#  Análisis Estadístico de las Materias con Mayor Frecuencia de Aplazo
#  en Estudiantes de Primer Semestre de la FICCT - UAGRM
#  Probabilidad y Estadística I
#
#  app.R  -  Punto de entrada de la aplicación Shiny (diseño de una
#            sola hoja con barra de navegación superior fija).
# =====================================================================

library(shiny)
library(DT)
library(readxl)
library(writexl)

# ----- Cargar la lógica, componentes UI y los 7 módulos (carpeta R/) -----
for (archivo in c("catalogos.R", "utils_estadistica.R", "utils_ui.R",
                  "leer_excel.R", "riesgo.R", "base_datos.R",
                  "mod_inicio.R", "mod_registro.R", "mod_datos.R",
                  "mod_estadisticas.R", "mod_graficos.R",
                  "mod_relacion.R", "mod_apoyo.R")) {
  source(file.path("R", archivo), encoding = "UTF-8", local = TRUE)
}

# =====================================================================
# INTERFAZ DE USUARIO (Una sola hoja continua + Top Navbar)
# =====================================================================
SECCIONES <- list(
  list(id = "sec-inicio",       label = "Inicio"),
  list(id = "sec-estadisticas", label = "Estadísticas"),
  list(id = "sec-graficos",     label = "Gráficos"),
  list(id = "sec-relacion",     label = "Relación"),
  list(id = "sec-apoyo",        label = "Plan de apoyo"),
  list(id = "sec-datos",        label = "Ver datos"),
  list(id = "sec-registro",     label = "Registrar datos")
)

ui <- fluidPage(
  title = "Análisis de Aplazos · FICCT - UAGRM",
  class = "page-root",

  tags$head(
    tags$meta(name = "viewport", content = "width=device-width, initial-scale=1"),
    tags$link(rel = "preconnect", href = "https://fonts.googleapis.com"),
    tags$link(rel = "preconnect", href = "https://fonts.gstatic.com", crossorigin = NA),
    tags$link(
      rel = "stylesheet",
      href = "https://fonts.googleapis.com/css2?family=Cormorant+Garamond:ital,wght@0,400;0,500;0,600;1,400;1,500&family=JetBrains+Mono:wght@400;500&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap"
    ),
    tags$link(rel = "stylesheet", type = "text/css", href = "styles.css"),
    tags$script(src = "app.js", defer = NA)
  ),

  # ----- BARRA DE NAVEGACIÓN SUPERIOR FIJA -----
  tags$header(id = "topNav", class = "top-nav",
    tags$div(class = "top-nav-inner",
      tags$a(href = "#sec-inicio", class = "nav-brand",
        tags$span(class = "brand-ember"),
        "FICCT · UAGRM"
      ),
      tags$ul(id = "navLinks", class = "nav-links",
        lapply(SECCIONES[1:6], function(s) {
          tags$li(tags$a(href = paste0("#", s$id), s$label))
        })
      ),
      tags$div(style = "display:flex;align-items:center;gap:10px;",
        tags$a(href = "#sec-registro", class = "nav-cta", `aria-label` = "Registrar datos",
               icon("edit"), tags$span(class = "cta-text", " Registrar Datos")),
        tags$button(id = "navToggle", class = "nav-toggle", type = "button",
                    `aria-label` = "Menú", icon("bars"))
      )
    ),
    tags$div(class = "scroll-progress-track",
      tags$div(id = "scrollProgress", class = "scroll-progress-bar")
    )
  ),

  # ----- PUNTOS LATERALES DE NAVEGACIÓN (scroll spy) -----
  tags$aside(class = "section-dots", `aria-label` = "Navegación por secciones",
    lapply(SECCIONES, function(s) {
      tags$a(href = paste0("#", s$id), class = "sec-dot", `data-label` = s$label)
    })
  ),

  # ----- BOTÓN FLOTANTE DINÁMICO "SIGUIENTE APARTADO" -----
  tags$a(id = "floatNextBtn", href = "#sec-estadisticas", class = "float-next-btn",
    tags$span(id = "floatNextLabel", "Siguiente · Estadísticas"),
    tags$i(id = "floatNextIcon", class = "fa fa-arrow-down")
  ),

  # ----- CUERPO CONTINUO DE UNA SOLA HOJA (7 MÓDULOS) -----
  tags$main(
    tags$section(id = "sec-inicio", class = "page-section section-hero-wrap",
                 `data-title` = "Inicio",
      mod_inicio_ui("inicio")
    ),
    tags$section(id = "sec-estadisticas", class = "page-section section-alt",
                 `data-title` = "Estadísticas",
      mod_estadisticas_ui("estadisticas")
    ),
    tags$section(id = "sec-graficos", class = "page-section section-dark",
                 `data-title` = "Gráficos",
      mod_graficos_ui("graficos")
    ),
    tags$section(id = "sec-relacion", class = "page-section section-alt",
                 `data-title` = "Relación",
      mod_relacion_ui("relacion")
    ),
    tags$section(id = "sec-apoyo", class = "page-section section-dark",
                 `data-title` = "Plan de apoyo",
      mod_apoyo_ui("apoyo")
    ),
    tags$section(id = "sec-datos", class = "page-section section-alt",
                 `data-title` = "Ver datos",
      mod_datos_ui("datos")
    ),
    tags$section(id = "sec-registro", class = "page-section section-register",
                 `data-title` = "Registrar datos",
      mod_registro_ui("registro")
    )
  ),

  # ----- PIE DE PÁGINA EDITORIAL -----
  tags$footer(class = "site-footer",
    tags$div(class = "section-container",
      tags$div(class = "footer-grid",
        tags$div(
          tags$div(class = "footer-brand", "FICCT · UAGRM"),
          tags$p(style = "font-size:13px;max-width:290px;",
                 "Sistema de registro y análisis estadístico de aplazos en estudiantes de primer semestre."),
          tags$span(class = "kicker", style = "margin-bottom:0;", "Probabilidad y Estadística I")
        ),
        tags$div(
          tags$h5(class = "footer-heading", "Explorar"),
          tags$ul(class = "footer-links",
            lapply(SECCIONES[1:4], function(s) tags$li(tags$a(href = paste0("#", s$id), s$label)))
          )
        ),
        tags$div(
          tags$h5(class = "footer-heading", "Gestión"),
          tags$ul(class = "footer-links",
            lapply(SECCIONES[5:7], function(s) tags$li(tags$a(href = paste0("#", s$id), s$label)))
          )
        ),
        tags$div(
          tags$h5(class = "footer-heading", "Institución"),
          tags$ul(class = "footer-links",
            tags$li("Facultad de Ingeniería en Ciencias de la Computación y Telecomunicaciones"),
            tags$li("Santa Cruz de la Sierra, Bolivia"),
            tags$li("Base Excel: data/base_datos.xlsx")
          )
        )
      ),
      tags$div(class = "footer-bottom",
        tags$span("© 2026 · Proyecto de Probabilidad y Estadística I · UAGRM"),
        tags$span("Desarrollado en R + Shiny")
      )
    )
  )
)

# =====================================================================
# SERVIDOR (Backend intacto)
# =====================================================================
server <- function(input, output, session) {
  bd <- crear_bd(session)

  mod_inicio_server("inicio", bd$datos)
  mod_registro_server("registro", bd)
  mod_datos_server("datos", bd$datos)
  mod_estadisticas_server("estadisticas", bd$datos)
  mod_graficos_server("graficos", bd$datos)
  mod_relacion_server("relacion", bd$datos)
  mod_apoyo_server("apoyo", bd$datos)
}

shinyApp(ui, server)
