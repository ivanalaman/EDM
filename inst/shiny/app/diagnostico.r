#++++++++++++++ Diagnóstico de erros ao gerar provas ++++++++++++++#
# Quando a geração falha, o exams devolve mensagens genéricas ("LaTeX failed to compile")
# sem dizer qual questão causou o erro. Estas funções:
#  - verificam antes se o LaTeX (pdflatex) existe;
#  - leem o erro real no .log do LaTeX;
#  - compilam questão por questão para apontar o arquivo com problema;
#  - traduzem os erros mais comuns em instruções de como resolver.
# lang: código do idioma (coluna de translation.csv)

# NULL se o pdflatex está disponível; senão, um texto explicando o que verificar
latex_problem <- function(lang = "en"){
 if(nzchar(Sys.which("pdflatex"))) return(NULL)
 dirs <- grep("tex", strsplit(Sys.getenv("PATH"), .Platform$path.sep)[[1]], value = TRUE, ignore.case = TRUE)
 dirs <- unique(dirs[nzchar(dirs)])
 missing <- dirs[!dir.exists(dirs)]
 if(length(missing) > 0) txt("diag_latex_path", lang, missing)
 else txt("diag_latex_missing", lang)
}

# Erro do LaTeX lido do .log: da linha "! ..." até a linha "l.<n> ..." onde ele parou
latex_log_error <- function(dir){
 logs <- list.files(dir, pattern = "\\.log$", recursive = TRUE, full.names = TRUE)
 for(f in logs){
  l <- readLines(f, warn = FALSE)
  j <- grep("^! ", l)[1]
  if(is.na(j)) next
  k <- grep("^l\\.[0-9]+", l)
  k <- k[k >= j][1]
  return(trimws(l[j:(if(is.na(k)) min(j + 2, length(l)) else k)]))
 }
 NULL
}

# Dica de como resolver, a partir do texto do erro (R ou LaTeX).
# As mensagens do R podem vir em português ou inglês, conforme o idioma do R.
error_hint <- function(msg, lang = "en"){
 m <- paste(msg, collapse = " ")
 grab <- function(re) sub(re, "\\1", regmatches(m, regexpr(re, m, perl = TRUE)), perl = TRUE)
 if(grepl("sem definir um mirror|without setting a mirror", m))
  return(txt("diag_install", lang))
 if(grepl("(não há nenhum pacote chamado|there is no package called) .([^ ]+).", m))
  return(txt("diag_package", lang, gsub("[^A-Za-z0-9.]", "", grab("(?:pacote chamado|package called) .([A-Za-z0-9.]+)."))))
 if(grepl("(objeto|object) '[^']+' (não encontrado|not found)", m))
  return(txt("diag_object", lang, grab("(?:objeto|object) '([^']+)'")))
 if(grepl("multibyte|invalid input|caractere multibyte", m))
  return(txt("diag_utf8", lang))
 if(grepl("Undefined control sequence", m))
  return(txt("diag_undefined", lang))
 if(grepl("Missing \\$ inserted", m))
  return(txt("diag_dollar", lang))
 if(grepl("File `[^']+' not found", m))
  return(txt("diag_file", lang, grab("File `([^']+)' not found")))
 if(grepl("Missing \\} inserted|Extra \\}|Runaway argument", m))
  return(txt("diag_braces", lang))
 if(grepl("Misplaced alignment tab character", m))
  return(txt("diag_amp", lang))
 if(grepl("Unicode character", m))
  return(txt("diag_unicode", lang))
 NULL
}

# Mensagem do exams em uma linha, sem o prefixo "chunk N" do Sweave
clean_error <- function(x) sub("^chunk [0-9]+ ", "", trimws(gsub("\\s+", " ", paste(x, collapse = " "))))

# Compila cada questão sozinha e devolve as que falham, com o erro e a dica.
# compile_one(file, tdir) deve gerar a questão (n = 1) usando tdir como pasta temporária.
diagnose_questions <- function(files, compile_one, lang = "en", progress = NULL){
 out <- list()
 for(i in seq_along(files)){
  if(!is.null(progress)) progress(i, length(files))
  td <- tempfile("edm_diag"); dir.create(td)
  err <- tryCatch({ suppressWarnings(capture.output(compile_one(files[i], td))); NULL },
   error = function(e) conditionMessage(e))
  if(!is.null(err)){
   detail <- latex_log_error(td)
   msg <- if(!is.null(detail)) detail else clean_error(err)
   out[[length(out) + 1]] <- list(file = files[i], error = msg, hint = error_hint(c(err, msg), lang))
  }
  unlink(td, recursive = TRUE)
 }
 out
}

# Conteúdo da janela de erro
error_report_ui <- function(title, problems, overall = NULL, lang = "en", max_show = 10){
 items <- lapply(head(problems, max_show), function(p){
  div(style = "margin-bottom:12px;padding:8px 10px;border-left:4px solid #b42318;background:#fdecea",
   strong(txt("diag_question", lang)), code(p$file), br(),
   tags$pre(style = "white-space:pre-wrap;margin:6px 0;font-size:12px", paste(p$error, collapse = "\n")),
   if(!is.null(p$hint)) tagList(strong(txt("diag_howfix", lang)), p$hint))
 })
 tagList(
  p(strong(title)),
  if(length(problems) > 0) p(txt("diag_n", lang, length(problems))),
  items,
  if(length(problems) > max_show) p(txt("diag_more", lang, length(problems) - max_show)),
  if(length(problems) == 0 && !is.null(overall)) tagList(
   p(txt("diag_overall", lang)),
   tags$pre(style = "white-space:pre-wrap;font-size:12px", paste(overall, collapse = "\n")),
   { h <- error_hint(overall, lang); if(!is.null(h)) tagList(strong(txt("diag_howfix", lang)), h) })
 )
}
