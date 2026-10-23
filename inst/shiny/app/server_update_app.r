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

  #Os bancos de questões ficam em edm_dir (fora do pacote), então a reinstalação não os afeta.
  #O pacote não é removido antes: se a instalação falhar, o R mantém a versão antiga
  res <- try(remotes::install_github("ivanalaman/EDM",upgrade="never",force=TRUE),silent=TRUE) #instalando nova versão!

  if(inherits(res,"try-error")){
   showModal(modalDialog(
     title = "",
     if(input$language == "br") paste0("A atualização falhou: ",attr(res,"condition")$message,". Seus bancos de questões em ",edm_dir," não foram alterados.") else paste0("The update failed: ",attr(res,"condition")$message,". Your question banks in ",edm_dir," were not changed."),
     footer = modalButton("OK!"),
     size='m'))
  }else{

  showModal(modalDialog(
    title = "",
    tr("mreiniciar"),
    footer = actionButton("closeupdateapp","OK!"),
    size='m'))
  }
 })
})

observeEvent(input$closeupdateapp,{
 stopApp()
})
