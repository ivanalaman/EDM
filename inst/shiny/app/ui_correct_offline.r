# Corrigir prova offline
bslib::nav_panel(L("corr_tab"), value = "grade", icon = icon("list-check"),
 div(class = "edm-page",
  bslib::layout_columns(col_widths = bslib::breakpoints(sm = 12, lg = c(4, 8)),
   bslib::card(uiOutput("corr_panel")),
   div(
    uiOutput("corr_summary"),
    DT::dataTableOutput("corr_grades"),
    uiOutput("corr_texts_title"),
    DT::dataTableOutput("corr_texts")))
 ))
