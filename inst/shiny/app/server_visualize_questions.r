# O id do botão é button_<sigla>_<linha> (ver server_banks.r)
selectedRow <- reactive({
 aux <- strsplit(input$select_button, "_")[[1]]
 list(id = aux[2], row = as.numeric(aux[3]))
})

see_questions <- reactive({

 que <- bank_data[[selectedRow()$id]]()[selectedRow()$row,6]

 to_utf8(que)
})
