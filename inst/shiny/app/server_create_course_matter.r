 output$discip1 <- renderUI({

  radioButtons('input.dirs',
   label = tr("ncountry"),
   choices = setNames(as.list(tolower(dirs())),dirs()),
   selected = 'austria')

 }) 

 subdirs <- reactive({

  subdirs <- list.dirss(paste(qbank_dir,'/',
    input$input.dirs,
    sep=''))
  subdirs

 })

 output$discip2 <- renderUI({

  tagList(
   radioButtons('input.subdirs',
    label = tr("esbdados"),
    choices = subdirs()),
   textInput('yourdisci', 
    label = tr("condisc"),
    value = 'calculo_I', width = '100%')
  )
 }) 

 observeEvent(input$gerard, {

  auxdisc <- paste(qbank_dir,'/',
   input$input.dirs,
   '/',
   input$input.subdirs,
   '/',
   input$yourdisci,
   sep='') 

  dir.create(auxdisc, recursive=T) 

  showModal(modalDialog(
    title = tr("tirefreshapp"),
    tr("merefreshapp"),
    msg_path(auxdisc, "path_course"),
    footer = tagList(
     actionButton('closecreatecc',"Ok!")
     ),
    size='m'
    )) 

 })

 subsubdirs <- reactive({

  subsubdirs <- list.dirss(paste(qbank_dir,'/',
    input$input.dirs, # country
    '/',
    input$input.subdirs,# peaple
    sep=''))
  req(subsubdirs) #protecao quando o objeto for NULL ou algo parecido
 })

 #+++++++++++++ Gerar assunto +++++++++++++++++++

 output$assunt <- renderUI({

  tagList(
   radioButtons('input.subsubdirs',
    label = tr("esdisc"),
    choices = subsubdirs()),
   textInput('yourass', 
    label = tr("conass"),
    value = 'probability', width = '100%') 
  )
 })

 ####################################################

 observeEvent(input$gerara, {

  output$alert_as <- renderUI({ sidebarPanel(print("OK!"))})   
  auxass <- paste(qbank_dir,'/',
   input$input.dirs,
   '/',
   input$input.subdirs,
   '/',
   input$input.subsubdirs,
   '/',
   input$yourass,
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

  showModal(modalDialog(
    title = tr("tirefreshapp"),
    tr("merefreshapp"),
    msg_path(auxass, "path_subject"),
    footer = tagList(
     actionButton('closecreatecm',"Ok!")
     ),
    size='m'
    )) 
 })
