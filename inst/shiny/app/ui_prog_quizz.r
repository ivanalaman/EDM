# Banco de questões > Escrever questões: assistente ou modelos em LaTeX
bslib::nav_panel(L("menu_write"), value = "write", icon = icon("pen-to-square"),
 div(class = "edm-page",
  h3(L("menu_write")),
  bslib::navset_pill(id = "write_mode",
   source("ui_prog_quizz_interativo.r", local = TRUE)$value,
   source("ui_prog_quizz_fonte.r", local = TRUE)$value
  )))
