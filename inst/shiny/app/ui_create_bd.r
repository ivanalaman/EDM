# Banco de questões > Criar banco
bslib::nav_panel(L("menu_newbank"), value = "newbank", icon = icon("user-plus"),
 div(class = "edm-page",
  h3(L("menu_newbank")),
  bslib::layout_column_wrap(width = "320px",
   bslib::card(
    bslib::card_header(L("card_owner")),
    uiOutput("ccountry"),
    textInput("yourname", L("compname"), value = "Achim Zeileis", width = "100%"),
    textInput("text", L("escsigla"), value = "ACZ", width = "100%")),
   bslib::card(
    bslib::card_header(L("card_first")),
    textInput("ydiscp", L("ndiscp"), value = "estatistica_computacional", width = "100%"),
    textInput("yassun", L("nassun"), value = "geracao_numeros_uniformes", width = "100%"))
  ),
  actionButton("gerarb", L("gbanco"), icon = icon("plus"), class = "btn-primary")
 ))
