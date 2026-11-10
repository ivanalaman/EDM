# Montar prova: cabeçalho, questões e geração dos arquivos
bslib::nav_panel(L("menu_exam"), value = "exam", icon = icon("file-lines"),
 div(class = "edm-page",
  bslib::layout_columns(col_widths = bslib::breakpoints(sm = 12, lg = c(4, 8)),
   bslib::card(
    bslib::card_header(L("card_header")),
    uiOutput("headexamsUI")),
   bslib::card(
    bslib::card_header(L("card_questions")),
    numericInput("numquestion", L("templ8"), value = 1, min = 1, width = "340px"),
    tags$label(class = "control-label", L("esbanqu")),
    uiOutput("framebd"),
    bslib::card_footer(class = "edm-actions",
     actionButton("downloadPDF", L("botpdf"), icon = icon("file-pdf"), class = "btn-primary"),
     actionButton("downloadXML", L("botxml"), icon = icon("file-code")),
     actionButton("downloadOffline", L("botoffline"), icon = icon("laptop")),
     downloadButton("downloadQuestions", L("botzip"))))
  )
 ))
