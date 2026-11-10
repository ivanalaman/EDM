#+++++++++++++ Corrigir prova offline ++++++++++++++#
# O professor cola os códigos de verificação dos alunos (ou carrega os .txt / o CSV do leitor
# de QR Code); cada código é recorrigido com o gabarito da prova (<nome>_gabarito_<id>.json).

output$tcorrigir <- renderText(tr("corr_tab"))

# gabaritos guardados em EDM/provas (o id da prova vem dentro de cada código)
corr_key_files <- function() list.files(exams_dir, pattern = "_gabarito_[0-9a-f]+\\.json$", full.names = TRUE)

output$corr_panel <- renderUI({
 found <- corr_key_files()
 wellPanel(style = "overflow-wrap:anywhere",#caminhos longos quebram a linha em vez de sair do painel
  h4(tr("corr_keys")),
  if(length(found) > 0) helpText(tr("corr_keys_found", length(found), normalizePath(exams_dir)))
  else helpText(tr("corr_keys_none", normalizePath(exams_dir), tr("_exam_file"))),
  fileInput("corr_keys_upload", tr("corr_keys_upload"),
   multiple = TRUE, accept = ".json", buttonLabel = tr("corr_browse"), placeholder = ""),
  h4(tr("corr_codes")),
  textAreaInput("corr_codes", tr("corr_paste"),
   value = or_default(isolate(input$corr_codes), ""), rows = 8, width = "100%", placeholder = "EDM1...."),
  fileInput("corr_code_files", tr("corr_files"),
   multiple = TRUE, accept = c(".txt", ".csv"), buttonLabel = tr("corr_browse"), placeholder = ""),
  actionButton("corr_run", tr("corr_run"), icon = icon("check"), class = "btn-primary")
 )
})

# Códigos e gabaritos lidos ao clicar em "Corrigir"
corr_input <- eventReactive(input$corr_run, {
 read_any <- function(p) paste(readLines(p, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
 text <- c(or_default(input$corr_codes, ""), vapply(or_default(input$corr_code_files$datapath, character(0)), read_any, ""))
 codes <- offline_find_codes(paste(text, collapse = "\n"))
 keys <- offline_load_keys(c(corr_key_files(), or_default(input$corr_keys_upload$datapath, character(0))))
 list(codes = codes, keys = keys)
})

# Notas dadas pelo professor; ficam em EDM/provas/correcao_<prova>.json para não se perderem
corr_manual <- reactiveVal(list())
observeEvent(corr_input(), {
 corr_manual(offline_load_manual(exams_dir, names(corr_input()$keys)))
})

corr_result <- reactive({
 ci <- corr_input()
 r <- offline_grade(ci$codes, ci$keys, input$language, corr_manual())
 r$n_found <- length(ci$codes)
 r
})

output$corr_summary <- renderUI({
 r <- corr_result()
 if(r$n_found == 0)
  return(div(class = "alert alert-warning", tr("corr_nocode")))
 sit <- r$grades[[ncol(r$grades)]]
 n_warn <- sum(nzchar(sit))
 n_pend <- sum(r$grades[[7]], na.rm = TRUE)#coluna "Discursivas pendentes"
 tagList(
  p(strong(tr("corr_n", nrow(r$grades))),
   if(r$n_found > r$n_codes) tr("corr_repeated", r$n_found - r$n_codes)),
  if(n_warn > 0) div(class = "alert alert-danger", tr("corr_warn", n_warn)),
  if(n_pend > 0) div(class = "alert alert-info", tr("corr_pending", n_pend)),
  helpText(tr("corr_help")),
  downloadButton("corr_download_grades", tr("corr_dl_grades")),
  br(), br()
 )
})

output$corr_grades <- DT::renderDataTable({
 r <- corr_result()
 req(nrow(r$grades) > 0)
 g <- r$grades
 sit <- names(g)[ncol(g)]
 DT::formatStyle(
  DT::formatRound(DT::datatable(g, rownames = FALSE, options = list(pageLength = 50, scrollX = TRUE)),
   c(5, 6), digits = 2, dec.mark = tr("_decimal")),
  sit, target = "row", backgroundColor = DT::styleEqual("", "transparent", default = "#fdecea"))
})

output$corr_texts_title <- renderUI({
 r <- corr_result()
 req(nrow(r$texts) > 0)
 tagList(br(),
  h4(tr("corr_texts_title")),
  helpText(tr("corr_texts_help")),
  downloadButton("corr_download_texts", tr("corr_dl_texts")),
  br(), br())
})

# Desenhada só ao clicar em "Corrigir"; as notas digitadas atualizam a tabela sem redesenhá-la
# (assim a página e a ordenação não voltam ao início a cada nota)
output$corr_texts <- DT::renderDataTable({
 corr_input()
 r <- isolate(corr_result())
 req(nrow(r$texts) > 0)
 nc <- ncol(r$texts)
 DT::datatable(r$texts, rownames = FALSE,
  editable = list(target = "cell", disable = list(columns = seq_len(nc - 1) - 1)),
  options = list(pageLength = 25, scrollX = TRUE))
})

corr_texts_proxy <- DT::dataTableProxy("corr_texts")

observeEvent(input$corr_texts_cell_edit, {
 e <- input$corr_texts_cell_edit
 r <- corr_result()
 key <- r$text_keys[e$row, ]
 v <- trimws(as.character(e$value))
 num <- offline_number(v)
 if(nzchar(v) && (is.na(num) || num < 0 || num > 1)){
  showNotification(tr("corr_bad_value"), type = "error")
 } else {
  man <- corr_manual()
  vals <- man[[key$prova]]
  if(is.null(vals)) vals <- numeric(0)
  if(nzchar(v)) vals[key$chave] <- num else vals <- vals[names(vals) != key$chave]
  man[[key$prova]] <- vals
  corr_manual(man)
  offline_save_manual(exams_dir, key$prova, vals)
 }
 DT::replaceData(corr_texts_proxy, corr_result()$texts, resetPaging = FALSE, rownames = FALSE)
})

output$corr_download_grades <- downloadHandler(
 filename = function() paste0(tr("corr_file_grades"), format(Sys.Date(), "%Y%m%d"), ".csv"),
 content = function(file) write_csv_excel(corr_result()$grades, file, input$language)
)

output$corr_download_texts <- downloadHandler(
 filename = function() paste0(tr("corr_file_texts"), format(Sys.Date(), "%Y%m%d"), ".csv"),
 content = function(file) write_csv_excel(corr_result()$texts, file, input$language)
)
