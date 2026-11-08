getid <- reactive({

  function(i) paste('Av',
   gsub(' ','0',
    format(i, width=2)),sep='')
 })

sup_inputs <- function() file.path(sup_dir,c("aval.tex",
  "unid.tex",
  "disc.tex",
  "carg.tex",
  "anol.tex",
  "nome.tex"))

# Quando a geração falha: compila questão por questão (com barra de progresso) e
# mostra qual arquivo tem problema, o erro real e como resolver (ver diagnostico.r)
show_generation_error <- function(title, que, compile_one, err, tdir = NULL){
 lang_br <- identical(input$language, "br")
 setProgress(message = if(lang_br) "Procurando a questão com problema..." else "Looking for the question with the problem...")
 problems <- with_qbank(diagnose_questions(que, compile_one, lang_br,
  progress = function(i, n) setProgress(value = 30 * i / n, detail = paste0(i, "/", n))))
 overall <- if(!is.null(tdir)) latex_log_error(tdir) else NULL
 if(is.null(overall)) overall <- clean_error(attr(err, "condition")$message)
 showModal(modalDialog(
   title = uiOutput("tirefreshapp"),
   error_report_ui(title, problems, overall, lang_br),
   footer = modalButton("OK!"),
   size = 'l',
   easyClose = TRUE
   ))
}

saved_modal <- function(...){
 showModal(modalDialog(
   title = uiOutput("tirefreshapp"),
   p(paste0(tr("meresavedfiles"),' ',normalizePath(exams_dir))),
   ...,
   footer = modalButton("OK!"),
   size='m'
   ))
}

#expdf <- eventReactive(input$downloadPDF,{
observeEvent(input$downloadPDF,{
 withProgress(message = tr("mgerfiles"),min=0,max=30,{
  Sys.sleep(1)

  lang_br <- identical(input$language, "br")
  title <- if(lang_br) "Não foi possível gerar o PDF." else "Could not generate the PDF."
  latex <- latex_problem(lang_br)

  if(!is.null(latex)){
   showModal(modalDialog(
     title = uiOutput("tirefreshapp"),
     p(strong(title)), p(latex),
     footer = modalButton("OK!"),
     size='m'
     ))
  }else{

  que <- rel_qbank(questions())
  tdir <- tempfile("edm_pdf"); dir.create(tdir)#pasta temporária conhecida: o .log do LaTeX fica nela

  res <- try(with_qbank(exams2pdf(que,
    n = input$numquestion,
    template = file.path(template_dir,c('avaliacao.tex',
     'solucao.tex')),
    header = list(ID=getid(),Date=Sys.Date()),
    name = c('av','av.gab'),
    dir = exams_dir,
    tdir = tdir,
    inputs = sup_inputs(),
    encoding = "UTF-8")),silent = TRUE)

  if(inherits(res, "try-error")){
   show_generation_error(title, que,
    function(f, td) exams2pdf(f, n = 1, dir = tempfile("edm_out"), tdir = td,
     template = file.path(template_dir, 'avaliacao.tex'), inputs = sup_inputs(), encoding = "UTF-8"),
    res, tdir)
  }else{
   saved_modal()
  }
  unlink(tdir, recursive = TRUE)
  }
  })
})

observeEvent(input$downloadXML,{
 withProgress(message = tr("mgerfiles"),min=0,max=30,{
  Sys.sleep(1)

  lang_br <- identical(input$language, "br")
  que <- rel_qbank(questions())

  res <- try(with_qbank(exams2moodle(que,
   n = input$numquestion,
   dir = exams_dir,
   encoding = "UTF-8")),silent = TRUE)

  if(inherits(res, "try-error")){
   show_generation_error(if(lang_br) "Não foi possível gerar o arquivo XML." else "Could not generate the XML file.", que,
    function(f, td) exams2moodle(f, n = 1, dir = tempfile("edm_out"), tdir = td, encoding = "UTF-8"),
    res)
  }else{
   saved_modal()
  }
   })
 })

#+++++++++++++ Prova offline: um .html por versão + gabarito para o professor ++++++++++++++#
observeEvent(input$downloadOffline,{
 withProgress(message = tr("mgerfiles"),min=0,max=30,{
  Sys.sleep(1)

  que <- rel_qbank(questions())
  br <- identical(input$language, "br")

  res <- try(with_qbank(exams2offline(que,
   n = input$numquestion,
   dir = exams_dir,
   name = if(br) "prova" else "exam",
   lang = if(br) "br" else "en",
   header = list(title = read_sup('aval.tex', ''),
    unit = read_sup('unid.tex', ''),
    discipline = read_sup('disc.tex', ''),
    workload = read_sup('carg.tex', ''),
    period = read_sup('anol.tex', ''),
    teacher = read_sup('nome.tex', '')))),silent = TRUE)

  if(inherits(res,"try-error")){
   show_generation_error(if(br) "Não foi possível gerar a prova offline." else "Could not generate the offline exam.", que,
    function(f, td) exams2offline(f, n = 1, dir = tempfile("edm_out")),
    res)
  }else{
   saved_modal(
     p(paste(basename(res$files), collapse = ", ")),
     p(strong(if(br) paste0("Não envie aos alunos o arquivo ", basename(res$key_file), ": ele contém o gabarito e serve para você recorrigir as provas.")
      else paste0("Do not send ", basename(res$key_file), " to the students: it contains the answer key, used to regrade the exams."))))
  }
 })
 })

 output$downloadQuestions <- downloadHandler(
  filename = function() {
   paste("questions", "zip", sep=".")
  },
  content = function(file) {
   fs <- NULL
   for (i in 1:length(questions())) {
    fs[i] <- questions()[i]
   }
   zip(zipfile=file, files=fs)
  },
  contentType = "application/zip"
 )

observeEvent(input$select_button, {
               #print(see_questions()[[selectedRow]])
               #+++++++++++++ Visualizing questions ++++++++++++++#
               source("server_visualize_questions.r",local = TRUE)$value

               que <- rel_qbank(see_questions())

               res <- try(with_qbank(exams2html(que,
                                     encoding = 'UTF-8')),silent=TRUE)

               if("try-error"%in% class(res)){
                 msg <- attr(res,"condition")$message
                 hint <- error_hint(msg, identical(input$language, "br"))
                 showModal(modalDialog(
                                       title = uiOutput("tirefreshapp"),
                                       p(paste0(tr("merrorhtml1"), msg)),
                                       if(!is.null(hint)) p(strong(if(identical(input$language, "br")) "Como resolver: " else "How to fix: "), hint),
                                       footer = modalButton("OK!"),
                                       size='m'
                                       ))
               }
 })

