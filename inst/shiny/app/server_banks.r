#+++++++++++++ Bancos de questões montados a partir das pastas +++++++++++++#
# Substitui os arquivos gerados widgets.r, question_teacher.r e remove_widgets.r.
# A lista é lida no início da sessão; após criar/remover/atualizar bancos o app faz session$reload().

banks <- list_banks()

shinyInput <- function(FUN, len, id, ...) {
 inputs <- character(len)
 for (i in seq_len(len)) {
  inputs[i] <- as.character(FUN(paste0(id, i), ...))
 }
 inputs
}

#+++++++++++++ Tabela de questões de cada banco +++++++++++++#
bank_data <- lapply(seq_len(nrow(banks)), function(i){
 path <- banks$path[i]
 id <- banks$id[i]
 reactive({
  aux_1 <- list.files(path,
   pattern='\\.Rnw$',
   recursive=T)
  # arquivo, disciplina, assunto, tipo e nível
  dados <- matrix(as.character(unlist(lapply(strsplit(aux_1,'\\/'),
     function(p) c(p[length(p)],p[1:4])))),
   ncol=5, byrow=TRUE)

  dad <- data.frame(dados[,1],
   dados[,2:5,drop=FALSE],
   file.path(path,aux_1),
   Visualizar = shinyInput(actionButton,
    length(aux_1),
    paste0('button_',id,'_'),
    icon=icon('glasses'),
    label = "",
    class = "btn-sm btn-outline-secondary",
    onclick = 'Shiny.setInputValue(\"select_button\", this.id, {priority: \"event\"})',
    onmousedown = 'event.stopPropagation()' ),#o botão não marca/desmarca a linha (a tabela seleciona no mousedown)
   stringsAsFactors=FALSE)

  names(dad) <- c(tr("narqui"),tr("disci"),tr("assun"),tr("ntipo"),tr("nnivel"),'',tr("visu"))
  dad
 })
})
names(bank_data) <- banks$id

lapply(banks$id, function(id){
 output[[paste0('questions_',id)]] <- DT::renderDataTable({
  DT::datatable(
   bank_data[[id]]()[,-6],
   rownames = TRUE,
   escape = FALSE,
   options = dt_options()
  )
 },server=FALSE)
})

#+++++++++++++ Frame Exams Data Base +++++++++++++#
output$framebd <- renderUI({
 do.call(tagList, lapply(seq_len(nrow(banks)), function(i){
  id <- banks$id[i]
  tagList(
   checkboxInput(paste0('checkquestion',id),
    label=banks$owner[i],
    value = FALSE),
   conditionalPanel(
    condition = paste0('input.checkquestion',id),
    DT::dataTableOutput(paste0('questions_',id))
   )
  )
 }))
})

# siglas (minúsculas) dos bancos marcados com o checkbox de prefixo 'prefix'
checked_banks <- function(prefix, ids=banks$id){
 ids[vapply(ids, function(id) isTRUE(input[[paste0(prefix,id)]]), logical(1))]
}
