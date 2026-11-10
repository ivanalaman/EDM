# Configurações > Atualizar aplicativo
bslib::nav_panel(L("menu_updateapp"), value = "updateapp", icon = icon("circle-up"),
 div(class = "edm-page edm-narrow edm-text",
  h3(L("menu_updateapp")),
  uiOutput("up_appfile"),
  actionButton("upp_app", L("gdatb"), icon = icon("rotate"), class = "btn-primary")
 ))
