#+++++++ Checando a versão no repositório +++++++#

observeEvent(input$upp_app,{

 #Lendo o DESCRIPTION cru (raw); a página "blob" do GitHub é HTML/React e não serve para extrair a versão
 versionnew <- tryCatch({
  repos <- readLines("https://raw.githubusercontent.com/ivanalaman/EDM/master/DESCRIPTION",warn=FALSE)
  package_version(sub("^Version:\\s*","",grep("^Version:",repos,value=TRUE)[1]))
 }, error = function(e) NULL)

 #+++++++ Checando a versão instalada ++++++++++#
 versionold <- packageVersion("EDM")

 if(is.null(versionnew)){
  #Sem internet ou repositório indisponível
  showModal(modalDialog(
    title = "",
    if(input$language == "br") "Não foi possível consultar a versão no GitHub. Verifique sua conexão com a internet." else "Could not check the version on GitHub. Check your internet connection.",
    footer = tagList(
     modalButton("Ok!")
    )
    ))
 }else if(versionold >= versionnew){
  #Dispara um pop-up
  showModal(modalDialog(
    title = "",
    uiOutput("mversaoatu"),
    footer = tagList(
     modalButton("Ok!")
    )
    ))
 }else{
  #Dispara um pop-up dizendo a versão atual e a versão disponível e perguntando se gostaria de atualizar a atual versão

  showModal(modalDialog(
    title = "",
    uiOutput("matualiapp"),
    footer = tagList(
     modalButton(uiOutput("bnao")),
     actionButton("ok",uiOutput("bsim"))
    )
    ))
 }
})

observeEvent(input$ok, {

 withProgress(message = tr("mgatuaapp"), min=1,max=30,{
  Sys.sleep(1)
  #Agora começa-se o procedimento de atualização
  pathlibraries <- .libPaths()[1]
  setwd(pathlibraries)#Este comando foi necessário, pois ao atualizar o app o diretório do pacote é substituído, gerando um erro do tipo getwd() failed: No such file or directory.

  pathEDM <- find.package("EDM")#encontrando o diretório do EDM
  pathqbank <- file.path(pathEDM,"questionbank")#fazendo o caminho do banco de questões
  pathwidgets <- file.path(pathEDM,"aux_files")#fazendo o caminho para os widgets com o intuito de garantir que o banco de questões do usuário seja reconhecido após a atualização

  #O backup vai para um diretório permanente (e não para o tempdir()), para que o banco de questões do usuário não se perca caso algo dê errado
  pathbackup <- file.path(Sys.getenv("HOME"),"EDM",paste0("backup_",format(Sys.time(),"%Y%m%d_%H%M%S")))
  dir.create(pathbackup,recursive=TRUE,showWarnings=FALSE)
  copysecure <- file.copy(from=pathqbank,to=pathbackup,recursive=TRUE)#copiando o banco de questões do usuário para um local seguro
  copysecurewid <- file.copy(from=pathwidgets,to=pathbackup,recursive=TRUE)#copiando o widgets antigo do usuário para um local seguro

  if(!copysecure || !copysecurewid){
   showModal(modalDialog(
     title = "",
     if(input$language == "br") paste("Não foi possível fazer o backup do banco de questões em",pathbackup,". A atualização foi cancelada.") else paste("Could not back up the question bank to",pathbackup,". The update was cancelled."),
     footer = modalButton("OK!"),
     size='m'))
  }else{

  #O pacote não é removido antes: se a instalação falhar, o R mantém a versão antiga
  res <- try(remotes::install_github("ivanalaman/EDM",upgrade="never",force=TRUE),silent=TRUE) #instalando nova versão!

  if(inherits(res,"try-error")){
   showModal(modalDialog(
     title = "",
     if(input$language == "br") paste0("A atualização falhou: ",attr(res,"condition")$message,". Seu banco de questões não foi alterado; há um backup em ",pathbackup,".") else paste0("The update failed: ",attr(res,"condition")$message,". Your question bank was not changed; there is a backup in ",pathbackup,"."),
     footer = modalButton("OK!"),
     size='m'))
  }else{

  file.copy(from=file.path(pathbackup,"questionbank"),to=pathEDM,recursive=TRUE)#copiando o banco de questões do usuário de volta para o pacote
  file.copy(from=file.path(pathbackup,"aux_files","widgets"),to=file.path(pathEDM,"aux_files"),recursive=TRUE,overwrite=TRUE)#copiando o widgets do usuário de volta para o pacote
  suppressWarnings(file.copy(from=file.path(pathbackup,"aux_files",".who.txt"),to=file.path(pathEDM,"aux_files")))#copiando o arquivo que grava a informação o último banco de dados que foi criado pelo usuário

  showModal(modalDialog(
    title = "",
    tr("mreiniciar"),
    footer = actionButton("closeupdateapp","OK!"),
    size='m'))
  }
  }
 })
})

observeEvent(input$closeupdateapp,{
 stopApp()
})
