# Assistente: um formulário por tipo de questão; o servidor monta o .Rnw (server_prog_quizz.r)
local({

 # campo do caminho da figura, visível só quando "Figura? Sim"
 fig_path <- function(radio, id){
  conditionalPanel(
   condition = paste0("input.", radio, " == 1"),
   textInput(id,
    label = L("tpathfig"),
    width = "100%",
    value = "",
    placeholder = "C:/.../figuras/minhafigura.png"))
 }

 # botões para incluir/remover linhas
 add_rm <- function(add, rm){
  div(class = "mb-2",
   actionButton(add, label = NULL, icon = icon("plus"), class = "btn-sm"),
   actionButton(rm, label = NULL, icon = icon("trash-can"), class = "btn-sm"))
 }

 # botão de salvar + mensagem do que falta para a questão ficar válida
 save_button <- function(id){
  div(class = "mt-3",
   downloadButton(id, label = L("bsalvar"), class = "btn-primary"),
   uiOutput(paste0("msg_", id)))
 }

 form <- function(title, ...) bslib::nav_panel(L(title), div(class = "edm-form", ...))

 bslib::nav_panel(L("minterativo"), value = "guided", icon = icon("wand-magic-sparkles"),
  bslib::navset_card_underline(
   form("tquestaoa",
    uiOutput("textAtextoUI"),
    uiOutput("radiotextUI"),
    fig_path("figtext", "figureqtext"),
    uiOutput("textAtextorespUI"),
    save_button("download_qtext")),
   form("tquestaon",
    uiOutput("textAnumUI"),
    uiOutput("radionumUI"),
    fig_path("fignum", "figureqnum"),
    uiOutput("textAnumrespUI"),
    numericInput("solutionqnum", label = L("trespnum"), value = 3),
    numericInput("tolqnum", label = L("ttol"), value = 0.01),
    save_button("download_qnum")),
   form("tquestaos",
    uiOutput("textAunicaUI"),
    uiOutput("radiounicaUI"),
    fig_path("figuni", "figurequnic"),
    tags$label(class = "control-label", L("talternativa")),
    uiOutput("altunicaUI"),
    save_button("download_qunica")),
   form("tquestaom",
    uiOutput("textAmultUI"),
    uiOutput("radiomultiUI"),
    fig_path("figmul", "figureqmul"),
    tags$label(class = "control-label", L("talternativa")),
    add_rm("add_btnqm", "rm_btnqm"),
    uiOutput("qmultipleUI"),
    save_button("download_qmesc")),
   form("associacao",
    uiOutput("textAassoUI"),
    uiOutput("radioassoUI"),
    fig_path("figass", "figureqass"),
    tags$label(class = "control-label", L("tcondicao")),
    add_rm("add_btnqacond", "rm_btnqacond"),
    uiOutput("qasscondiUI"),
    tags$label(class = "control-label", L("talternativa")),
    helpText(L("tresposta")),
    add_rm("add_btnqaalt", "rm_btnqaaltresp"),
    uiOutput("qassaltUI"),
    save_button("download_qass")),
   form("mista",
    uiOutput("textAmistaUI"),
    uiOutput("radiomistaUI"),
    fig_path("figmist", "figureqmist"),
    tags$label(class = "control-label", L("talternativa")),
    helpText(L("tresposta")),
    add_rm("add_btnqmist", "rm_btnqmistresp"),
    uiOutput("qmistUI"),
    save_button("download_qmist"))
  ))
})
