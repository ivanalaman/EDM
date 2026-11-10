# Banco de questões > Atualizar bancos (GitHub)
bslib::nav_panel(L("menu_updatebank"), value = "updatebank", icon = icon("cloud-arrow-down"),
 div(class = "edm-page edm-narrow edm-text",
  h3(L("menu_updatebank")),
  uiOutput("up_file"),
  actionButton("atubanco", L("gdatb"), icon = icon("rotate"), class = "btn-primary")
 ))
