# =====================================================================
# riesgo.R
# Cálculo del nivel de riesgo académico por estudiante (semáforo).
# Es una ORIENTACIÓN basada en las respuestas de la encuesta, no una
# evaluación diagnóstica del nivel real de preparación.
#   +1 punto: menos de 3 horas de estudio
#   +1 punto: asistencia menor al 80 %
#   +1 punto: preparación previa regular o mala
#   +1 punto: "Falta de base previa" como principal dificultad
#   Nivel: Bajo (0-1), Medio (2), Alto (3-4)
# =====================================================================

calcular_riesgo <- function(d) {
  if (is.null(d) || nrow(d) == 0) return(NULL)
  f1 <- d$HorasEstudio == "Menos de 3"
  f2 <- d$Asistencia %in% c("Menos de 60 %", "60 % a 79 %")
  f3 <- d$Preparacion %in% c("Regular", "Mala")
  f4 <- d$Dificultad == "Falta de base previa"
  puntaje <- as.integer(f1) + as.integer(f2) + as.integer(f3) + as.integer(f4)
  nivel <- ifelse(puntaje >= 3, "Alto", ifelse(puntaje == 2, "Medio", "Bajo"))
  apoyo <- vapply(seq_len(nrow(d)), function(i) {
    a <- c(
      if (f1[i]) "Taller de técnicas de estudio y gestión del tiempo",
      if (f2[i]) "Seguimiento y alerta temprana de asistencia",
      if (f3[i] || f4[i]) "Nivelación en contenidos base (matemática y lógica)"
    )
    if (length(a) == 0) "Mantener hábitos actuales" else paste(a, collapse = "; ")
  }, character(1))
  data.frame(
    Codigo = d$Codigo,
    MateriaReprobada = d$MateriaReprobada,
    Puntaje = puntaje,
    Nivel = factor(nivel, levels = c("Alto", "Medio", "Bajo")),
    ApoyoSugerido = apoyo,
    stringsAsFactors = FALSE
  )
}
