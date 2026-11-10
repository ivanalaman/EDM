# Banco de questões > Remover banco
bslib::nav_panel(L("menu_removebank"), value = "removebank", icon = icon("trash-can"),
 div(class = "edm-page edm-narrow",
  h3(L("menu_removebank")),
  bslib::card(
   bslib::card_header(L("card_removebank")),
   uiOutput("removee")),
  actionButton("removerb", L("rebanco"), icon = icon("trash-can"), class = "btn-danger")
 ))
