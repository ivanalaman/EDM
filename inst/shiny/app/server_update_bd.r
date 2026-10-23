observeEvent(input$atubanco,{
  withProgress(message = tr("mgbase"), min=1,max=30, {
   Sys.sleep(1)

 whereEDM <- find.package('EDM')
 wheredata <- paste(whereEDM,
  '/questionbank/',
  sep="")

 download.file("https://github.com/ivanalaman/questionbankEDM/archive/master.zip",
  destfile= paste(tempdir(),
   '/master.zip',
   sep=''),
  method='auto')

 unzip(paste(tempdir(),
   '/master.zip',
   sep=''),
  exdir = tempdir())

 afiless <- list.dirss(paste(tempdir(),
   '/questionbankEDM-master',
   sep=''),
  full.names = TRUE)

 bfiless <- afiless[afiless!=paste(tempdir(),
  '/questionbankEDM-master/inst',
  sep='')]

 cfiless <- paste0(bfiless,'/.')

 # lendo o cadastro dos bancos (país | nome | sigla)
 info_banco1 <- suppressWarnings(readLines(paste(tempdir(),
   '/questionbankEDM-master/CADASTRO.md',
   sep='')))
 info_banco2 <- info_banco1[-c(1:6)]

 sepinfor <- sapply(info_banco2,function(x)strsplit(x,'\\|'))
 tabinfor <- do.call('rbind',sepinfor)
 rownames(tabinfor) <- NULL
 tabinforlimpo <- tabinfor[,-c(1,5:6)]
 tabinforlimpo1 <- apply(tabinforlimpo,2,function(x)gsub("^\\s","",x))
 tabinforlimpo2 <- apply(tabinforlimpo1,2,function(x)gsub("(\\s)*$","",x))

 ### condição: ou o usuário criou um banco de questões ou não!
 if(file.exists(paste(whereEDM,
    '/aux_files/.who.txt',
    sep=''))){

  who1 <- readLines(paste(whereEDM,
    '/aux_files/.who.txt',
    sep=''),warn=FALSE)

  #o banco do próprio usuário não é sobrescrito pela versão do repositório
  rmfileintemp <- paste0(tempdir(),'/questionbankEDM-master/questionbank/',
  who1)

  unlink(rmfileintemp,
         recursive = TRUE)

  efiless <- list.dirss(paste0(tempdir(),
  '/questionbankEDM-master/questionbank/'),
  full.names = TRUE)

  file.copy(from= efiless,
   to = wheredata,
   overwrite = TRUE,
   recursive = TRUE,
   copy.mode = TRUE)

 } else {

   file.copy(from= cfiless,
   to = wheredata,
   recursive=TRUE,
   copy.mode=TRUE)

 }

 #             ++++++++++++++ Gravando o nome do professor de cada banco baixado ++++++++++++++++ #
 for(i in seq_len(nrow(tabinforlimpo2))){
  pathbank <- file.path(wheredata,tabinforlimpo2[i,1],tabinforlimpo2[i,3])
  if(dir.exists(pathbank) && !file.exists(file.path(pathbank,'owner.txt'))){
   write_bank_owner(pathbank, tabinforlimpo2[i,2])
  }
 }

 showModal(modalDialog(
   title =  uiOutput("tirefreshapp"),
    uiOutput("merefreshapp"),
   footer = tagList(
      actionButton('closecreatebdup',"Ok!")
      ),
   size='m'))

 })
}
)
