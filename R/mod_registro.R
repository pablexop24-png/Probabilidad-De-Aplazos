# =====================================================================
# mod_registro.R  -  Módulo 2: REGISTRAR DATOS
#  a) Encuesta anónima (7 preguntas) enmarcada al estilo editorial
#     oscuro con acento ámbar; guarda directo en data/base_datos.xlsx.
#  b) Gestión de la base: importar Excel (reemplazar o agregar),
#     quitar todos los datos, restaurar la muestra y exportar.
# =====================================================================

mod_registro_ui <- function(id) {
  ns <- NS(id)
  tags$div(class = "section-container",
    section_header(
      kicker = "PARTICIPACIÓN ANÓNIMA",
      titulo_normal = "Registrar",
      titulo_italica = "Datos",
      subtitulo = "No se solicita nombre ni registro universitario. Cada respuesta recibe un código correlativo (E001, E002, ...) y actualiza todo el sistema al instante."
    ),

    # ----- TARJETA PRINCIPAL DE LA ENCUESTA -----
    tags$div(class = "survey-card reveal",
      tags$div(class = "survey-grid",
        tags$div(
          lapply(names(OPC)[1:4], function(v)
            radioButtons(ns(v), PREGUNTAS[[v]], choices = OPC[[v]], selected = character(0)))
        ),
        tags$div(
          lapply(names(OPC)[5:7], function(v)
            radioButtons(ns(v), PREGUNTAS[[v]], choices = OPC[[v]], selected = character(0)))
        )
      ),
      tags$div(class = "survey-submit-bar",
        actionButton(ns("guardar"), "Enviar respuesta", icon = icon("paper-plane"),
                     class = "btn-ember-solid"),
        actionButton(ns("limpiarForm"), "Limpiar formulario", icon = icon("eraser")),
        uiOutput(ns("ultimo"))
      )
    ),

    # ----- GESTIÓN DE LA BASE DE DATOS (EXCEL) -----
    ember_panel(
      kicker = "ADMINISTRACIÓN DE DATOS",
      title = "Gestión de la base de datos (Excel)",
      tags$div(class = "db-manage-grid",
        tags$div(class = "db-col",
          tags$h4(icon("file-import"), "Poner datos (importar)"),
          radioButtons(ns("modoImport"), "Al importar:",
                       c("Reemplazar la base actual" = "reemplazar",
                         "Agregar a la base actual"  = "agregar")),
          fileInput(ns("archivoExcel"), "Archivo Excel (.xlsx)", accept = ".xlsx",
                    buttonLabel = "Examinar...", placeholder = "Ningún archivo"),
          tags$span(class = "ember-note",
                    "Compatible con ", tags$code("data/encuesta100.xlsx"),
                    " o cualquier Excel con las columnas de la encuesta.")
        ),
        tags$div(class = "db-col",
          tags$h4(icon("database"), "Quitar / restaurar"),
          actionButton(ns("eliminarUltimo"), "Eliminar último registro",
                       icon = icon("undo"), width = "100%"),
          tags$div(style = "height:12px;"),
          actionButton(ns("vaciar"), "Quitar todos los datos",
                       icon = icon("trash"), class = "btn-ember-danger", width = "100%"),
          tags$div(style = "height:12px;"),
          actionButton(ns("restaurar"), "Restaurar datos de muestra (100)",
                       icon = icon("sync"), class = "btn-ember-solid", width = "100%"),
          tags$span(class = "ember-note",
                    "Quitar todos los datos deja la base vacía para demostrar la carga desde cero; la muestra original nunca se borra.")
        ),
        tags$div(class = "db-col",
          tags$h4(icon("file-export"), "Sacar datos (exportar)"),
          downloadButton(ns("descargarExcel"), "Exportar a Excel (.xlsx)", style = "width:100%;"),
          tags$div(style = "height:12px;"),
          downloadButton(ns("descargarCSV"), "Exportar a CSV (.csv)", style = "width:100%;"),
          tags$div(style = "margin-top:20px;", uiOutput(ns("resumenBD")))
        )
      )
    )
  )
}

mod_registro_server <- function(id, bd) {
  moduleServer(id, function(input, output, session) {

    limpiar_formulario <- function() {
      for (v in names(OPC)) updateRadioButtons(session, v, selected = character(0))
    }

    # ----- Guardar nueva encuesta -----
    ultimo_codigo <- reactiveVal(NULL)
    observeEvent(input$guardar, {
      faltan <- names(OPC)[!vapply(names(OPC), function(v) length(input[[v]]) == 1, logical(1))]
      if (length(faltan) > 0) {
        showNotification(paste0("Debe responder las 7 preguntas. Faltan: ",
                                paste(NOMBRES[faltan], collapse = ", "), "."),
                         type = "error", duration = 8)
        return()
      }
      nuevo <- data.frame(Codigo = NA_character_, stringsAsFactors = FALSE)
      for (v in names(OPC)) nuevo[[v]] <- input[[v]]
      cod <- tryCatch(bd$agregar(nuevo), error = function(e) {
        showNotification(paste("No se pudo guardar (¿el Excel está abierto en otro programa?):",
                               conditionMessage(e)), type = "error", duration = 12)
        NULL
      })
      if (is.null(cod)) return()
      ultimo_codigo(cod)
      limpiar_formulario()
      showNotification(paste("¡Gracias! Respuesta", cod, "guardada en la base de datos."),
                       type = "message")
    })

    observeEvent(input$limpiarForm, limpiar_formulario())

    output$ultimo <- renderUI({
      req(ultimo_codigo())
      tags$div(class = "ember-alert ember-alert-sage", style = "margin:0;",
               icon("check-circle"), " Respuesta guardada con el código ",
               tags$strong(ultimo_codigo()), ".")
    })

    # ----- Eliminar último registro -----
    observeEvent(input$eliminarUltimo, {
      cod <- bd$eliminar_ultimo()
      if (is.null(cod)) showNotification("No existen registros.", type = "warning")
      else showNotification(paste("Se eliminó el registro", cod, "."), type = "warning")
    })

    # ----- Quitar todos los datos (con confirmación) -----
    observeEvent(input$vaciar, {
      if (nrow(bd$datos()) == 0) {
        showNotification("La base ya está vacía.", type = "warning"); return()
      }
      showModal(modalDialog(
        title = "Quitar todos los datos",
        paste0("Se eliminarán los ", nrow(bd$datos()), " registros de la base de datos. ",
               "Los datos de muestra (encuesta100.xlsx) NO se borran y puede restaurarlos luego."),
        footer = tagList(modalButton("Cancelar"),
                         actionButton(session$ns("confirmarVaciar"), "Sí, quitar todo",
                                      class = "btn-ember-danger"))
      ))
    })
    observeEvent(input$confirmarVaciar, {
      removeModal()
      bd$vaciar()
      showNotification("Se quitaron todos los datos. La base está vacía.", type = "warning")
    })

    # ----- Restaurar datos de muestra -----
    observeEvent(input$restaurar, {
      showModal(modalDialog(
        title = "Restaurar datos de muestra",
        "La base de datos actual se reemplazará por las 100 encuestas de data/encuesta100.xlsx. ",
        "Las respuestas registradas desde la app se perderán (expórtelas antes si las necesita).",
        footer = tagList(modalButton("Cancelar"),
                         actionButton(session$ns("confirmarRestaurar"), "Restaurar",
                                      class = "btn-ember-solid"))
      ))
    })
    observeEvent(input$confirmarRestaurar, {
      removeModal()
      n <- bd$restaurar()
      showNotification(paste("Se restauraron", n, "registros de muestra."), type = "message")
    })

    # ----- Importar archivo Excel -----
    observeEvent(input$archivoExcel, {
      req(input$archivoExcel)
      r <- tryCatch(leer_excel_robusto(input$archivoExcel$datapath),
                    error = function(e) list(datos = NULL, avisos = character(),
                                             error = paste("Error inesperado:", conditionMessage(e))))
      if (is.null(r$datos)) {
        showNotification(r$error, type = "error", duration = 12)
        return()
      }
      total <- bd$importar(r$datos, input$modoImport)
      accion <- if (input$modoImport == "reemplazar") "La base fue reemplazada" else "Se agregaron a la base"
      showNotification(paste0(accion, ": ", nrow(r$datos), " registros importados de «",
                              input$archivoExcel$name, "». Total en la base: ", total, ". ",
                              paste(r$avisos, collapse = " ")),
                       type = if (length(r$avisos) > 1) "warning" else "message", duration = 10)
    })

    # ----- Exportar -----
    output$descargarExcel <- downloadHandler(
      filename = function() paste0("encuesta_aplazos_", Sys.Date(), ".xlsx"),
      content = function(file) writexl::write_xlsx(
        list(Datos = bd$datos(), Opciones = opciones_df()), file)
    )
    output$descargarCSV <- downloadHandler(
      filename = function() paste0("encuesta_aplazos_", Sys.Date(), ".csv"),
      content = function(file) write.csv(bd$datos(), file, row.names = FALSE,
                                         fileEncoding = "UTF-8")
    )

    output$resumenBD <- renderUI({
      d <- bd$datos()
      tags$div(class = "db-pill-bar", style = "flex-direction:column;align-items:flex-start;gap:6px;",
        tags$span(tags$strong("Registros actuales: "), tags$span(style = "color:#ef9f4c;font-weight:700;", nrow(d))),
        tags$span("Archivo: ", tags$code(RUTA_BD))
      )
    })
  })
}
