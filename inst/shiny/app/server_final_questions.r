 questions <- reactive({

  que <- unlist(lapply(checked_banks('checkquestion'), function(id){
   rows <- input[[paste0('questions_',id,'_rows_selected')]]
   bank_data[[id]]()[rows,6]
  }))

  to_utf8(que)
 })
