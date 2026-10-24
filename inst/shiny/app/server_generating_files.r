getid <- reactive({

  function(i) paste('Av', 
   gsub(' ','0',
    format(i, width=2)),sep='')
 })

#expdf <- eventReactive(input$downloadPDF,{
observeEvent(input$downloadPDF,{ 
 withProgress(message = tr("mgerfiles"),min=0,max=30,{
  Sys.sleep(1)

 que <- rel_qbank(questions())

 res <- try(with_qbank(exams2pdf(que,
   n = input$numquestion,
   template = file.path(template_dir,c('avaliacao.tex',
    'solucao.tex')),
   header = list(ID=getid(),Date=Sys.Date()),
   name = c('av','av.gab'),
   dir = exams_dir,
   inputs = file.path(sup_dir,c("aval.tex",
     "unid.tex",
     "disc.tex",
     "carg.tex",
     "anol.tex",
     "nome.tex")),
   encoding = "UTF-8")),silent = TRUE)

  if("try-error"%in% class(res)){
   showModal(modalDialog(
     title = uiOutput("tirefreshapp"),
     paste0(tr("merrorpdf1"),attr(res,"condition")[[1]],".",tr("merrorpdf2")),
     footer = modalButton("OK!"),
     size='m'
     )) 
  }else{
  showModal(modalDialog(
    title = uiOutput("tirefreshapp"),
    paste0(tr("meresavedfiles"),' ',normalizePath(exams_dir)),
    footer = modalButton("OK!"),
    size='m'
    )) 
  }
  })
})

observeEvent(input$downloadXML,{ 
 withProgress(min=0,max=30,{
  Sys.sleep(1)

  que <- rel_qbank(questions())

  with_qbank(exams2moodle(que,
   n = input$numquestion,
   dir = exams_dir,
   encoding = "UTF-8"))

  showModal(modalDialog(
    title = uiOutput("tirefreshapp"),
    paste0(tr("meresavedfiles"),' ',normalizePath(exams_dir)),
    footer = modalButton("OK!"),
    size='m'
    )) 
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
                 showModal(modalDialog(
                                       title = uiOutput("tirefreshapp"),
                                       paste0(tr("merrorhtml1"),attr(res,"condition")[[1]],".",tr("merrorpdf2")),
                                       footer = modalButton("OK!"),
                                       size='m'
                                       )) 
               }
 })


