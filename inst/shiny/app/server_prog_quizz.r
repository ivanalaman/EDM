#++++++++++++++ Funções comuns aos tipos de questão +++++++++++++++#

# texto curto que não está no translation.bin
trl <- function(br, en) if(identical(input$language, "br")) br else en

or_default <- function(x, default) if(is.null(x)) default else x

# Valor atual de um campo de texto, preservado quando a interface é redesenhada (botões "+"/lixeira, idioma).
# Se o campo ainda tem o texto de exemplo (em qualquer idioma), usa o exemplo no idioma atual.
keep <- function(id, key = NULL, default = ""){
 v <- isolate(input[[id]])
 examples <- if(is.null(key)) default else c(translation[[key]]$br, translation[[key]]$en)
 if(is.null(v) || v %in% examples) { if(is.null(key)) default else tr(key) } else v
}
keepv <- function(id, default) or_default(isolate(input[[id]]), default)

# Código R que recria x: o deparse trata aspas e barras invertidas (ex.: $\mu$)
rcode <- function(x) paste(deparse(x, width.cutoff = 500L), collapse = "\n")

fig_tex <- function(flag, path){
 if(!identical(as.character(flag), "1")) return("")
 paste0('\n\n\\begin{figure}[H]\n\\centering\n\\includegraphics{', gsub("\\", "/", path, fixed = TRUE), '}\n\\end{figure}')
}

# Lista de alternativas escrita por um bloco R (results=tex) com o answerlist() do exams.
# Não usar \Sexpr{questions[i]}: o Sweave remove as barras invertidas do resultado (\mu vira mu).
tex_answerlist <- function(code) paste0('\n<<echo=FALSE, results=tex>>=\nanswerlist(', code, ')\n@\n')

rnw_chunk <- function(questions, solutions, shuffle = TRUE){
 paste0('<<echo=FALSE,results=hide>>=\nquestions <- ', rcode(questions),
  '\nsolutions <- ', rcode(solutions),
  if(shuffle) '\no <- sample(seq_along(questions))\nquestions <- questions[o]\nsolutions <- solutions[o]' else '',
  '\n@\n')
}

rnw <- function(question, solution, meta, chunk = ''){
 paste0(chunk,
  '\n\\begin{question}\n', question, '\n\\end{question}\n',
  '\n\\begin{solution}\n', solution, '\n\\end{solution}\n',
  '\n%% META-INFORMATION\n', paste0('%% ', meta, collapse = '\n'), '\n')
}

values <- function(prefix, n, default = "") vapply(seq_len(n), function(i) as.character(or_default(input[[paste0(prefix, i)]], default)), character(1))
checks <- function(prefix, n) vapply(seq_len(n), function(i) isTRUE(input[[paste0(prefix, i)]]), logical(1))
nums <- function(prefix, n) vapply(seq_len(n), function(i) as.numeric(or_default(input[[paste0(prefix, i)]], NA)), numeric(1))

# Linha "alternativa | resposta"
alt_row <- function(id, value, answer){
 fluidRow(
  column(8, textInput(id, NULL, value, width = '100%')),
  column(4, answer)
 )
}

check_fig <- function(flag, path){
 if(identical(as.character(flag), "1") && !nzchar(trimws(or_default(path, ""))))
  trl("Informe o caminho da figura.", "Enter the path of the figure.")
}
check_filled <- function(x, what){
 if(any(!nzchar(trimws(x)))) trl(paste0("Preencha todas as ", what, "."), paste0("Fill in all ", what, "."))
}

# Habilita o botão de download só quando a questão é válida; mostra o motivo abaixo dele
validated_download <- function(id, problems, capture){
 observe(shinyjs::toggleState(id, length(problems()) == 0))
 output[[paste0("msg_", id)]] <- renderUI({
  p <- problems()
  if(length(p) > 0) helpText(style = "color:#a94442", HTML(paste(p, collapse = "<br>")))
 })
 output[[id]] <- downloadHandler(
  filename = function() "myfile.Rnw",
  content = function(file) {
   con <- file(file, encoding = "UTF-8")
   on.exit(close(con))
   writeLines(capture(), con)
  }
 )
}

bsimm <- reactive({
 res <- list('sim' = 1, 'nao' = 2)
 names(res) <- c(tr('bsim'),tr('bnao'))
 res
})

fig_radio <- function(id, label){
 radioButtons(id,
  label = h4(uiOutput(label)),
  choices = bsimm(),
  selected = keepv(id, 2))
}

#++++++++++++++ Questão do tipo dissertativa texto +++++++++++++++#

output$textAtextoUI <- renderUI({
 textAreaInput("titlequestiontext",
  label=h4(uiOutput("tquestaoaa")),
  width="300px",
  height="30px",
  value = keep("titlequestiontext", "questexto"))
})

output$textAtextorespUI <- renderUI({
 textAreaInput("solutionqtext",
  label=h4(uiOutput("tquestaoas")),
  width="300px",
  value = keep("solutionqtext", "resptexto"))
})

output$radiotextUI <- renderUI(fig_radio("figtext", "tfigura"))

captureqtext <- reactive({
 rnw(question = paste0(input$titlequestiontext, fig_tex(input$figtext, input$figureqtext)),
  solution = input$solutionqtext,
  meta = c('\\extype{string}', '\\exsolution{"Aberta"}'))
})

validated_download("download_qtext",
 reactive(c(check_fig(input$figtext, input$figureqtext))),
 captureqtext)

#++++++++++++++ Questão do tipo dissertativa numérica +++++++++++++++#

output$textAnumUI <- renderUI({
 textAreaInput("titlequestionnum",
  label=h4(uiOutput("tquestaoaa1")),
  width="300px",
  height="100px",
  value = keep("titlequestionnum", "quesnum"))
})

output$textAnumrespUI <- renderUI({
 textAreaInput("resolutionqnum",
  label=h4(uiOutput("tquestaoas1")),
  value = keep("resolutionqnum", "resolnum"))
})

output$radionumUI <- renderUI(fig_radio("fignum", "tfigura1"))

captureqnum <- reactive({
 rnw(question = paste0(input$titlequestionnum, fig_tex(input$fignum, input$figureqnum)),
  solution = input$resolutionqnum,
  meta = c('\\extype{num}',
   paste0('\\exsolution{', input$solutionqnum, '}'),
   paste0('\\extol{', input$tolqnum, '}')))
})

validated_download("download_qnum",
 reactive(c(check_fig(input$fignum, input$figureqnum),
  if(is.na(or_default(input$solutionqnum, NA)) || is.na(or_default(input$tolqnum, NA)))
   trl("Informe a resposta e a tolerância.", "Enter the answer and the tolerance."))),
 captureqnum)

#+++++++++ Questão do tipo única escolha +++++++++++++#

nunica <- 5

output$textAunicaUI <- renderUI({
 textAreaInput("titlequestionunic",
  label=h4(uiOutput("tquestaoaa2")),
  width="300px",
  height="100px",
  value = keep("titlequestionunic", "quesunica"))
})

output$altunicaUI <- renderUI({
 keys <- c("alta","altb","altc","altd","alte")
 lapply(seq_len(nunica), function(i){
  alt_row(paste0("alt_unica_", i),
   keep(paste0("alt_unica_", i), keys[i]),
   checkboxInput(paste0("ans_unica_", i), trl("correta", "correct"), keepv(paste0("ans_unica_", i), i == 2)))
 })
})

output$radiounicaUI <- renderUI(fig_radio("figuni", "tfigura2"))

capturequnica <- reactive({
 rnw(chunk = rnw_chunk(values("alt_unica_", nunica), checks("ans_unica_", nunica)),
  question = paste0(input$titlequestionunic, fig_tex(input$figuni, input$figurequnic),
   '\n', tex_answerlist('questions')),
  solution = tex_answerlist('mchoice2text(solutions)'),
  meta = c('\\extype{schoice}', '\\exsolution{\\Sexpr{mchoice2string(solutions, single = TRUE)}}'))
})

validated_download("download_qunica",
 reactive(c(check_fig(input$figuni, input$figurequnic),
  check_filled(values("alt_unica_", nunica), trl("alternativas", "alternatives")),
  if(sum(checks("ans_unica_", nunica)) != 1)
   trl("Marque exatamente uma alternativa correta.", "Mark exactly one correct alternative."))),
 capturequnica)

#+++++++++ Questão do tipo múltipla escolha ++++++++++#

output$textAmultUI <- renderUI({
 textAreaInput("titlequestionmult",
  label=h4(uiOutput("tquestaoaa3")),
  width="300px",
  height="100px",
  value = keep("titlequestionmult", "quesmult"))
})

output$radiomultiUI <- renderUI(fig_radio("figmul", "tfigura3"))

countermesc <- reactiveValues(n = 3)

observeEvent(input$add_btnqm, {countermesc$n <- countermesc$n + 1})
observeEvent(input$rm_btnqm, {
 if (countermesc$n > 3) countermesc$n <- countermesc$n - 1
})

output$qmultipleUI <- renderUI({
 keys <- c("altmulta","altmultb","altmultc")
 lapply(seq_len(countermesc$n), function(i){
  alt_row(paste0("alt_mult_", i),
   if(i <= 3) keep(paste0("alt_mult_", i), keys[i]) else keep(paste0("alt_mult_", i)),
   checkboxInput(paste0("ans_mult_", i), trl("correta", "correct"), keepv(paste0("ans_mult_", i), i %in% 2:3)))
 })
})

captureqmesc <- reactive({
 n <- countermesc$n
 rnw(chunk = rnw_chunk(values("alt_mult_", n), checks("ans_mult_", n)),
  question = paste0(input$titlequestionmult, fig_tex(input$figmul, input$figureqmul),
   '\n', tex_answerlist('questions')),
  solution = tex_answerlist('mchoice2text(solutions)'),
  meta = c('\\extype{mchoice}', '\\exsolution{\\Sexpr{mchoice2string(solutions, single = FALSE)}}'))
})

validated_download("download_qmesc",
 reactive(c(check_fig(input$figmul, input$figureqmul),
  check_filled(values("alt_mult_", countermesc$n), trl("alternativas", "alternatives")))),
 captureqmesc)

#+++++++ Questão do tipo associativa +++++++++

output$textAassoUI <- renderUI({
 textAreaInput("titlequestionass",
  label=h4(uiOutput("tquestaoaa4")),
  width="300px",
  height="100px",
  value = keep("titlequestionass", "quesasso"))
})

output$radioassoUI <- renderUI(fig_radio("figass", "tfigura4"))

counterqasscondi <- reactiveValues(n = 2)

observeEvent(input$add_btnqacond, {counterqasscondi$n <- counterqasscondi$n + 1})
observeEvent(input$rm_btnqacond, {
 if (counterqasscondi$n > 2) counterqasscondi$n <- counterqasscondi$n - 1
})

output$qasscondiUI <- renderUI({
 keys <- c("condassod","condassoc")
 lapply(seq_len(counterqasscondi$n), function(i){
  textInput(paste0("condi", i), NULL,
   if(i <= 2) keep(paste0("condi", i), keys[i]) else keep(paste0("condi", i)),
   width = '100%')
 })
})

counterqassalt <- reactiveValues(n = 2)

observeEvent(input$add_btnqaalt, {counterqassalt$n <- counterqassalt$n + 1})
observeEvent(input$rm_btnqaaltresp, {
 if(counterqassalt$n > 2) counterqassalt$n <- counterqassalt$n - 1
})

output$qassaltUI <- renderUI({
 keys <- c("assa","assb")
 lapply(seq_len(counterqassalt$n), function(i){
  alt_row(paste0("alt_ass_", i),
   if(i <= 2) keep(paste0("alt_ass_", i), keys[i]) else keep(paste0("alt_ass_", i)),
   numericInput(paste0("ans_ass_", i), NULL, keepv(paste0("ans_ass_", i), c(2, 1, 1)[min(i, 3)]), min = 1, step = 1, width = '100%'))
 })
})

captureqassalt <- reactive({
 n <- counterqassalt$n
 nc <- counterqasscondi$n
 rnw(chunk = rnw_chunk(values("alt_ass_", n), nums("ans_ass_", n)),
  question = paste0(input$titlequestionass, fig_tex(input$figass, input$figureqass),
   '\n\n\\begin{enumerate}\n', paste0('\\item ', values("condi", nc), collapse = '\n'), '\n\\end{enumerate}',
   '\n', tex_answerlist('questions')),
  solution = tex_answerlist('solutions'),
  meta = c('\\extype{cloze}',
   '\\exsolution{\\Sexpr{paste(solutions, collapse = "|")}}',
   paste0('\\exclozetype{', paste(rep('num', n), collapse = '|'), '}')))
})

validated_download("download_qass",
 reactive({
  ans <- nums("ans_ass_", counterqassalt$n)
  c(check_fig(input$figass, input$figureqass),
   check_filled(values("condi", counterqasscondi$n), trl("condições", "conditions")),
   check_filled(values("alt_ass_", counterqassalt$n), trl("alternativas", "alternatives")),
   if(any(is.na(ans)) || any(!ans %in% seq_len(counterqasscondi$n)))
    trl(paste0("Cada resposta deve ser o número de uma condição (1 a ", counterqasscondi$n, ")."),
     paste0("Each answer must be the number of a condition (1 to ", counterqasscondi$n, ").")))
 }),
 captureqassalt)

#+++++++++++ Questão do tipo mista +++++++++++++#

output$textAmistaUI <- renderUI({
 textAreaInput("titlequestionmist",
  label=h4(uiOutput("tquestaoaa5")),
  width="300px",
  height="100px",
  value = keep("titlequestionmist", "quesmista"))
})

output$radiomistaUI <- renderUI(fig_radio("figmist", "tfigura5"))

counterqmist <- reactiveValues(n = 2)

observeEvent(input$add_btnqmist, {counterqmist$n <- counterqmist$n + 1})
observeEvent(input$rm_btnqmistresp, {
 if (counterqmist$n > 2) counterqmist$n <- counterqmist$n - 1
})

output$qmistUI <- renderUI({
 keys <- c("altmista","altmistb")
 lapply(seq_len(counterqmist$n), function(i){
  alt_row(paste0("alt_mist_", i),
   if(i <= 2) keep(paste0("alt_mist_", i), keys[i]) else keep(paste0("alt_mist_", i)),
   textInput(paste0("ans_mist_", i), NULL,
    if(i == 1) keep("ans_mist_1", "respmista") else keep(paste0("ans_mist_", i), default = if(i == 2) "6" else ""),
    width = '100%'))
 })
})

captureqmisto <- reactive({
 n <- counterqmist$n
 sols <- values("ans_mist_", n)
 # resposta que é número vira "num", o resto "string"
 type <- ifelse(is.na(suppressWarnings(as.numeric(sols))), "string", "num")
 # sem embaralhar: a ordem precisa casar com o \exclozetype
 rnw(chunk = rnw_chunk(values("alt_mist_", n), sols, shuffle = FALSE),
  question = paste0(input$titlequestionmist, fig_tex(input$figmist, input$figureqmist),
   '\n', tex_answerlist('questions')),
  solution = tex_answerlist('solutions'),
  meta = c('\\extype{cloze}',
   '\\exsolution{\\Sexpr{paste(solutions, collapse = "|")}}',
   paste0('\\exclozetype{', paste(type, collapse = '|'), '}')))
})

validated_download("download_qmist",
 reactive(c(check_fig(input$figmist, input$figureqmist),
  check_filled(values("alt_mist_", counterqmist$n), trl("alternativas", "alternatives")),
  check_filled(values("ans_mist_", counterqmist$n), trl("respostas", "answers")))),
 captureqmisto)
