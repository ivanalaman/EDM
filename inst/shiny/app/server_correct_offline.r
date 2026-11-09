#+++++++++++++ Corrigir prova offline ++++++++++++++#
# O professor cola os códigos de verificação dos alunos (ou carrega os .txt / o CSV do leitor
# de QR Code); cada código é recorrigido com o gabarito da prova (<nome>_gabarito_<id>.json).

Lc <- function(pt, en) if(identical(input$language, "br")) pt else en

output$tcorrigir <- renderText(Lc("Corrigir prova offline", "Grade offline exams"))

# gabaritos guardados em EDM/provas (o id da prova vem dentro de cada código)
corr_key_files <- function() list.files(exams_dir, pattern = "_gabarito_[0-9a-f]+\\.json$", full.names = TRUE)

output$corr_panel <- renderUI({
 found <- corr_key_files()
 wellPanel(style = "overflow-wrap:anywhere",#caminhos longos quebram a linha em vez de sair do painel
  h4(Lc("1. Gabaritos", "1. Answer keys")),
  if(length(found) > 0)
   helpText(Lc(paste0(length(found), " gabarito(s) encontrado(s) em ", normalizePath(exams_dir), ". O gabarito certo é escolhido pelo número da prova que vem no código."),
    paste0(length(found), " answer key(s) found in ", normalizePath(exams_dir), ". The right key is chosen by the exam number inside each code.")))
  else helpText(Lc(paste0("Nenhum gabarito em ", normalizePath(exams_dir), ". Carregue o arquivo prova_gabarito_<número>.json abaixo."),
   paste0("No answer key in ", normalizePath(exams_dir), ". Load the exam_gabarito_<number>.json file below."))),
  fileInput("corr_keys_upload", Lc("Outros gabaritos (.json), se estiverem em outra pasta:", "Other answer keys (.json), if stored elsewhere:"),
   multiple = TRUE, accept = ".json", buttonLabel = Lc("Procurar...", "Browse..."), placeholder = ""),
  h4(Lc("2. Códigos dos alunos", "2. Students' codes")),
  textAreaInput("corr_codes", Lc("Cole os códigos (um por linha, ou o conteúdo do CSV do leitor de QR Code):", "Paste the codes (one per line, or the content of the QR reader's CSV):"),
   value = or_default(isolate(input$corr_codes), ""), rows = 8, width = "100%", placeholder = "EDM1...."),
  fileInput("corr_code_files", Lc("ou carregue arquivos de resposta (.txt) / CSV do leitor de QR Code:", "or load answer files (.txt) / QR reader CSV:"),
   multiple = TRUE, accept = c(".txt", ".csv"), buttonLabel = Lc("Procurar...", "Browse..."), placeholder = ""),
  actionButton("corr_run", Lc("Corrigir", "Grade"), icon = icon("check"), class = "btn-primary")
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
 r <- offline_grade(ci$codes, ci$keys, identical(input$language, "br"), corr_manual())
 r$n_found <- length(ci$codes)
 r
})

output$corr_summary <- renderUI({
 r <- corr_result()
 if(r$n_found == 0)
  return(div(class = "alert alert-warning", Lc("Nenhum código encontrado. Os códigos começam com EDM1.", "No code found. Codes start with EDM1.")))
 sit <- r$grades[[ncol(r$grades)]]
 n_warn <- sum(nzchar(sit))
 n_pend <- sum(r$grades[[7]], na.rm = TRUE)#coluna "Discursivas pendentes"
 tagList(
  p(strong(Lc(paste0(nrow(r$grades), " aluno(s) corrigido(s)"), paste0(nrow(r$grades), " student(s) graded"))),
   if(r$n_found > r$n_codes) Lc(paste0(" (", r$n_found - r$n_codes, " código(s) repetido(s) ignorado(s))"), paste0(" (", r$n_found - r$n_codes, " repeated code(s) ignored)"))),
  if(n_warn > 0) div(class = "alert alert-danger", Lc(paste0(n_warn, " linha(s) pedem atenção: veja a coluna Situação."), paste0(n_warn, " row(s) need attention: see the Status column."))),
  if(n_pend > 0) div(class = "alert alert-info", Lc(paste0(n_pend, " questão(ões) discursiva(s) ainda sem nota: dê a nota na tabela de respostas em texto, mais abaixo."),
   paste0(n_pend, " essay question(s) still ungraded: grade them in the text answers table below."))),
  helpText(Lc("Nota de 0 a 10 recalculada com o gabarito e com as notas que você deu. Discursivas ainda sem nota (D) não entram. Q1, Q2...: fração de acerto em cada questão.",
   "Grade from 0 to 10 recomputed with the answer key and the grades you gave. Essays not yet graded (D) are not included. Q1, Q2...: fraction correct in each question.")),
  downloadButton("corr_download_grades", Lc("Baixar notas (Excel/CSV)", "Download grades (Excel/CSV)")),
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
   c(5, 6), digits = 2, dec.mark = Lc(",", ".")),
  sit, target = "row", backgroundColor = DT::styleEqual("", "transparent", default = "#fdecea"))
})

output$corr_texts_title <- renderUI({
 r <- corr_result()
 req(nrow(r$texts) > 0)
 tagList(br(),
  h4(Lc("Respostas dos alunos, questão por questão", "Students' answers, question by question")),
  helpText(Lc("Uma linha por questão (nas questões mistas, uma por lacuna). Para dar ou ajustar a nota, clique duas vezes na célula da coluna \"Nota do professor\" e digite um valor de 0 a 1 (1 = questão ou lacuna inteira, 0,5 = metade). Apague o valor para voltar à correção automática. As notas são salvas sozinhas e a tabela de notas é recalculada. Use a busca para filtrar por aluno ou questão.",
   "One row per question (in mixed questions, one per blank). To give or adjust a grade, double-click the cell in the \"Teacher's grade\" column and type a value from 0 to 1 (1 = whole question or blank, 0.5 = half). Clear the value to go back to the automatic grade. Grades are saved automatically and the grades table is recomputed. Use the search box to filter by student or question.")),
  downloadButton("corr_download_texts", Lc("Baixar respostas (Excel/CSV)", "Download answers (Excel/CSV)")),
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
  showNotification(Lc("Digite um valor de 0 a 1 (por exemplo 0,5).", "Type a value from 0 to 1 (e.g. 0.5)."), type = "error")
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
 filename = function() paste0(Lc("notas_", "grades_"), format(Sys.Date(), "%Y%m%d"), ".csv"),
 content = function(file) write_csv_excel(corr_result()$grades, file, identical(input$language, "br"))
)

output$corr_download_texts <- downloadHandler(
 filename = function() paste0(Lc("respostas_", "answers_"), format(Sys.Date(), "%Y%m%d"), ".csv"),
 content = function(file) write_csv_excel(corr_result()$texts, file, identical(input$language, "br"))
)
