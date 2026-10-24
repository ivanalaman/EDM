local({

 # campo do caminho da figura, visível só quando "Figura? Sim"
 fig_path <- function(radio, id, label){
  conditionalPanel(
   condition = paste0("input.", radio, " == 1"),
   textAreaInput(id,
    label=h4(uiOutput(label)),
    width="300px",
    height="30px",
    value = "",
    placeholder = "C:/.../figuras/minhafigura.png"))
 }

 # botões para incluir/remover linhas
 add_rm <- function(add, rm){
  div(style = "margin-bottom:10px",
   actionButton(add, label="", icon=icon('plus'), width='60px'),
   actionButton(rm, label="", icon=icon('trash-alt'), width='60px'))
 }

 # botão de salvar + mensagem do que falta para a questão ficar válida
 save_button <- function(id, label){
  tagList(
   downloadButton(id, label=uiOutput(label)),
   uiOutput(paste0("msg_", id)))
 }

 tabPanel(uiOutput("minterativo"),
  fluidRow(
   column(width = 4,
    wellPanel(
     h3(uiOutput("qdissertexto")),
     uiOutput("textAtextoUI"),
     uiOutput("radiotextUI"),
     fig_path("figtext", "figureqtext", "tpathfig"),
     uiOutput("textAtextorespUI"),
     save_button("download_qtext", "bsalvar")
     )),
   column(width = 4,
    wellPanel(
     h3(uiOutput("qdissernum")),
     uiOutput("textAnumUI"),
     uiOutput("radionumUI"),
     fig_path("fignum", "figureqnum", "tpathfig1"),
     uiOutput("textAnumrespUI"),
     numericInput("solutionqnum",
      label=h4(uiOutput("trespnum")),
      value = 3),
     numericInput("tolqnum",
      label=h4(uiOutput("ttol")),
      value = 0.01),
     save_button("download_qnum", "bsalvar1")
     )),
   column(width = 4,
    wellPanel(
     h3(uiOutput("qunicaesc")),
     uiOutput("textAunicaUI"),
     uiOutput("radiounicaUI"),
     fig_path("figuni", "figurequnic", "tpathfig2"),
     h4(uiOutput("talternativa")),
     uiOutput("altunicaUI"),
     save_button("download_qunica", "bsalvar2")
     ))
   ),
  fluidRow(
   column(width=4,
    wellPanel(
     h3(uiOutput("qmultesc")),
     uiOutput("textAmultUI"),
     uiOutput("radiomultiUI"),
     fig_path("figmul", "figureqmul", "tpathfig3"),
     h4(uiOutput("talternativa2")),
     add_rm("add_btnqm", "rm_btnqm"),
     uiOutput("qmultipleUI"),
     save_button("download_qmesc", "bsalvar3")
     )),
   column(width=4,
    wellPanel(
     h3(uiOutput("qassocia")),
     uiOutput("textAassoUI"),
     uiOutput("radioassoUI"),
     fig_path("figass", "figureqass", "tpathfig4"),
     h4(uiOutput("tcondicao")),
     add_rm("add_btnqacond", "rm_btnqacond"),
     uiOutput("qasscondiUI"),
     h4(uiOutput("talternativa3")),
     helpText(uiOutput("tresposta3")),
     add_rm("add_btnqaalt", "rm_btnqaaltresp"),
     uiOutput("qassaltUI"),
     save_button("download_qass", "bsalvar4")
     )),
   column(width=4,
    wellPanel(
     h3(uiOutput("qmista")),
     uiOutput("textAmistaUI"),
     uiOutput("radiomistaUI"),
     fig_path("figmist", "figureqmist", "tpathfig5"),
     h4(uiOutput("talternativa4")),
     helpText(uiOutput("tresposta4")),
     add_rm("add_btnqmist", "rm_btnqmistresp"),
     uiOutput("qmistUI"),
     save_button("download_qmist", "bsalvar5")
     ))
  )
 )
})
