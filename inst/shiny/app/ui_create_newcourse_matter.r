# Banco de questões > Nova disciplina ou assunto
bslib::nav_panel(L("menu_newcourse"), value = "newcourse", icon = icon("folder-plus"),
 div(class = "edm-page",
  h3(L("criardisc")),
  bslib::layout_column_wrap(width = "320px",
   bslib::card(
    bslib::card_header(L("card_newcourse")),
    uiOutput("discip1"),
    uiOutput("discip2"),
    bslib::card_footer(actionButton("gerard", L("gdisc"), icon = icon("plus"), class = "btn-primary"))),
   bslib::card(
    bslib::card_header(L("card_newsubject")),
    uiOutput("assunt"),
    bslib::card_footer(actionButton("gerara", L("gassu"), icon = icon("plus"), class = "btn-primary")))
  )
 ))
