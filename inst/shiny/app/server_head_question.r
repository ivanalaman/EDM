# Lê o cabeçalho salvo em sup_dir; usa o valor padrão se o arquivo não existir ou estiver vazio
read_sup <- function(file, default){
 aux <- tryCatch(readLines(file.path(sup_dir,file), warn=FALSE, encoding='UTF-8'),
  error = function(e) character(0))
 aux <- paste(aux, collapse='\n')
 if(nchar(aux) == 0) default else aux
}

output$headexamsUI <- renderUI({
 tagList(
  textInput('textaval',tr("templ2"),value=read_sup('aval.tex',tr("headaval")), width="100%"),
  textInput('textunid',tr("templ3"),value=read_sup('unid.tex',tr("headunid")), width="100%"),
  textInput('textdisc',tr("templ4"),value=read_sup('disc.tex',tr("headdisc")), width="100%"),
  textInput('textcarg',tr("templ5"),value=read_sup('carg.tex',tr("headchor")), width="100%"),
  textInput('textanol',tr("templ6"),value=read_sup('anol.tex','2020/2'), width="100%"),
  textInput('textname',tr("templ7"),value=read_sup('nome.tex','Achim Zeileis'), width="100%")
 )
})

# Grava cada campo no seu arquivo. Enquanto o campo ainda não existe (NULL) nada é gravado,
# para não apagar o cabeçalho salvo antes de a interface carregar.
write_sup <- function(value, file){
 if(is.null(value)) return(invisible())
 con <- file(file.path(sup_dir,file),
  encoding='UTF-8')
 cat(value,
  file=con)
 close(con)
}

observe({

 write_sup(input$textaval, 'aval.tex') # + Nome da avaliação
 write_sup(input$textunid, 'unid.tex') # + Nome da unidade
 write_sup(input$textdisc, 'disc.tex') # + Nome da disciplina
 write_sup(input$textcarg, 'carg.tex') # + Carga horária
 write_sup(input$textanol, 'anol.tex') # + Período letivo
 write_sup(input$textname, 'nome.tex') # + Nome

})
