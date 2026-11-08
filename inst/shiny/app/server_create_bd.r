dirs <- reactive({

 dirs <- list.dirss(qbank_dir)
 dirs

})

sdirs <- reactive({

 sdr <- list.dirss(list.dirss(qbank_dir,
   full.names=TRUE))
 sdr

})

dcountry <- reactive({

 dcountry <- read.table('../../aux_files/other/countries.txt',h=TRUE)
 dcountry

})

output$ccountry <- renderUI({

 listcountry <- unique(as.character(dcountry()$country))

 selectInput('countries',
  label=h4(uiOutput("ncountry")),
  listcountry)

})

observeEvent(input$gerarb, {

 namedir <- toupper(input$text)

 if(namedir %in% toupper(sdirs())) {

  shinyjs::info(tr("jtbase"))#a sigla já existe: só avisa, sem fechar o app

 } else {

  withProgress(message = tr("mgbase"), min=1,max=30, {
   Sys.sleep(1)

   #a pasta do banco é sempre criada com a sigla em maiúsculas
   pathbank <- paste(qbank_dir,'/',
    input$countries,
    '/',
    namedir,
    sep='')

   auxass <- paste(pathbank,
    '/',
    input$ydiscp,
    '/',
    input$yassun,
    sep='')

   subsub <- c(tr("pdisc"),tr("pobj"))
   subsubsub <- c(tr("pnifa"),tr("pnme"),tr("pndif"))

   aux1 <- paste(auxass,
    '/',
    subsub,
    sep='')

   aux2 <- sapply(aux1,
    function(x)paste(x,
     subsubsub,
     sep='/'))

   lapply(aux2,function(x)sapply(x,function(y)dir.create(y,recursive=T)))

   namecou <- input$countries

   #             ++++++++++++++ Gravando o nome do professor no banco ++++++++++++++++ #

   write_bank_owner(pathbank, input$yourname)

   cat(tr("mdelete"),
    file=paste(aux2[1,1],
     '/teste1.Rnw',sep=''))
   cat(tr("mdelete"),
    file=paste(aux2[1,2],
     '/teste2.Rnw',sep=''))
   cat(tr("mdelete"),
    file=paste(aux2[2,1],
     '/teste3.Rnw',sep=''))
   cat(tr("mdelete"),
    file=paste(aux2[2,2],
     '/teste4.Rnw',sep=''))
   cat(tr("mdelete"),
    file=paste(aux2[3,1],
     '/teste5.Rnw',sep=''))
   cat(tr("mdelete"),
    file=paste(aux2[3,2],
     '/teste6.Rnw',sep=''))

   # +++++++++++++ Escrevendo um arquivo oculto que conterará o nome do banco criado +++++++++++++ #
   cat(paste(namecou,
     '/',
     namedir,
     sep=''),
    file=who_file,
    sep='\n')

   showModal(modalDialog(
     title = uiOutput("tirefreshapp"),
     uiOutput("merefreshapp"),
     msg_path(pathbank, "Banco de questões criado em:", "Question bank created at:"),
     footer = tagList(
      actionButton('closecreatebd',"Ok!")
      ),
     size='m'
     ))

  })
 }
})
