removable <- banks[banks$sigla != 'ACZ',]#o banco padrão não pode ser removido

output$removee <- renderUI({

 if(nrow(removable) == 0) {
  helpText(h2(tr("mrbanco")))
 } else {
  do.call(tagList, lapply(seq_len(nrow(removable)), function(i){
   checkboxInput(paste0('checkquestionr',removable$id[i]),
    label=removable$owner[i],
    value = FALSE)
  }))
 }
})

observe({
 shinyjs::toggleState("removerb", nrow(removable) != 0)
})

observeEvent(input$removerb, {

 withProgress(message = tr("mgbase"), min=1,max=30, {
  Sys.sleep(1)

  aux_rem <- removable[removable$id %in% checked_banks('checkquestionr',removable$id),]

  unlink(aux_rem$path,
   recursive = TRUE)

  #Checando se alguma pasta de país ficou vazia para deletá-la
  check1 <- unique(dirname(aux_rem$path))
  posrmd <- lengths(lapply(check1,list.files)) == 0
  unlink(check1[posrmd],recursive=TRUE)

  #O arquivo .who.txt só é apagado se o banco removido for o do próprio usuário
  who <- '../../aux_files/.who.txt'
  if(file.exists(who) &&
     readLines(who,n=1,warn=FALSE) %in% paste(aux_rem$country,aux_rem$sigla,sep='/')){

   file.remove(who)

  }

  showModal(modalDialog(
    title = uiOutput("tirefreshapp"),
    uiOutput("merefreshapp"),
    footer = tagList(
     actionButton('closeremovebd',"Ok!")
     ),
    size='m'
    ))

 })
})
