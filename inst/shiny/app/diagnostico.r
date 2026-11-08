#++++++++++++++ Diagnóstico de erros ao gerar provas ++++++++++++++#
# Quando a geração falha, o exams devolve mensagens genéricas ("LaTeX failed to compile")
# sem dizer qual questão causou o erro. Estas funções:
#  - verificam antes se o LaTeX (pdflatex) existe;
#  - leem o erro real no .log do LaTeX;
#  - compilam questão por questão para apontar o arquivo com problema;
#  - traduzem os erros mais comuns em instruções de como resolver.

# NULL se o pdflatex está disponível; senão, um texto explicando o que verificar
latex_problem <- function(lang_br = TRUE){
 if(nzchar(Sys.which("pdflatex"))) return(NULL)
 dirs <- grep("tex", strsplit(Sys.getenv("PATH"), .Platform$path.sep)[[1]], value = TRUE, ignore.case = TRUE)
 dirs <- unique(dirs[nzchar(dirs)])
 missing <- dirs[!dir.exists(dirs)]
 if(length(missing) > 0){
  if(lang_br) paste0("O LaTeX (pdflatex) não foi encontrado. O PATH do Windows aponta para ",
   paste(missing, collapse = " e "), ", mas essa pasta não existe neste momento. ",
   "Se o LaTeX está instalado num disco externo ou em outra partição, verifique se o disco está conectado e reinicie o aplicativo.")
  else paste0("LaTeX (pdflatex) was not found. The PATH points to ", paste(missing, collapse = " and "),
   ", but that folder does not exist right now. If LaTeX is installed on an external drive or another partition, ",
   "check that it is connected and restart the app.")
 } else {
  if(lang_br) "O LaTeX (pdflatex) não foi encontrado neste computador. Instale um LaTeX (por exemplo, no console do R: tinytex::install_tinytex(), ou o MiKTeX/TeX Live) e reinicie o aplicativo."
  else "LaTeX (pdflatex) was not found on this computer. Install a LaTeX distribution (e.g. in the R console: tinytex::install_tinytex(), or MiKTeX/TeX Live) and restart the app."
 }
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

# Dica de como resolver, a partir do texto do erro (R ou LaTeX)
error_hint <- function(msg, lang_br = TRUE){
 m <- paste(msg, collapse = " ")
 pick <- function(pt, en) if(lang_br) pt else en
 grab <- function(re) sub(re, "\\1", regmatches(m, regexpr(re, m, perl = TRUE)), perl = TRUE)
 if(grepl("sem definir um mirror|without setting a mirror", m))
  return(pick("A questão tenta instalar um pacote (install.packages) durante a geração. Instale o pacote uma vez no console do R e retire o install.packages da questão.",
   "The question tries to install a package (install.packages) while generating. Install the package once in the R console and remove install.packages from the question."))
 if(grepl("(não há nenhum pacote chamado|there is no package called) .([^ ]+).", m)){
  p <- gsub("[^A-Za-z0-9.]", "", grab("(?:pacote chamado|package called) .([A-Za-z0-9.]+)."))
  return(pick(paste0("Instale o pacote no console do R: install.packages(\"", p, "\")"),
   paste0("Install the package in the R console: install.packages(\"", p, "\")")))
 }
 if(grepl("(objeto|object) '[^']+' (não encontrado|not found)", m)){
  o <- grab("(?:objeto|object) '([^']+)'")
  return(pick(paste0("A questão usa '", o, "', que não é criado nela (talvez fosse criado por outra questão). Defina '", o, "' no bloco R da própria questão."),
   paste0("The question uses '", o, "', which it does not create (maybe another question did). Define '", o, "' in the question's own R chunk.")))
 }
 if(grepl("multibyte|invalid input|caractere multibyte", m))
  return(pick("O arquivo não está em UTF-8. Abra-o no editor e salve com a codificação UTF-8.",
   "The file is not UTF-8. Open it in the editor and save it with UTF-8 encoding."))
 if(grepl("Undefined control sequence", m))
  return(pick("Comando LaTeX desconhecido: confira a grafia do comando que aparece na linha do erro (ou falta um pacote LaTeX no modelo da prova).",
   "Unknown LaTeX command: check the spelling of the command shown in the error line (or a LaTeX package is missing in the exam template)."))
 if(grepl("Missing \\$ inserted", m))
  return(pick("Símbolo matemático (_, ^, \\alpha, ...) fora do modo matemático: coloque-o entre $...$.",
   "Math symbol (_, ^, \\alpha, ...) outside math mode: put it between $...$."))
 if(grepl("File `[^']+' not found", m))
  return(pick(paste0("Arquivo não encontrado: ", grab("File `([^']+)' not found"), ". Se for uma figura, confira o caminho; se for um pacote LaTeX (.sty), instale-o."),
   paste0("File not found: ", grab("File `([^']+)' not found"), ". If it is a figure, check the path; if it is a LaTeX package (.sty), install it.")))
 if(grepl("Missing \\} inserted|Extra \\}|Runaway argument", m))
  return(pick("Chaves { } desbalanceadas na questão.", "Unbalanced braces { } in the question."))
 if(grepl("Misplaced alignment tab character", m))
  return(pick("Caractere & fora de uma tabela: escreva \\& para mostrar o símbolo.", "& character outside a table: write \\& to print it."))
 if(grepl("Unicode character", m))
  return(pick("Caractere especial que o LaTeX não reconhece: troque-o ou use o comando LaTeX equivalente.",
   "Special character that LaTeX does not support: replace it or use the equivalent LaTeX command."))
 NULL
}

# Mensagem do exams em uma linha, sem o prefixo "chunk N" do Sweave
clean_error <- function(x) sub("^chunk [0-9]+ ", "", trimws(gsub("\\s+", " ", paste(x, collapse = " "))))

# Compila cada questão sozinha e devolve as que falham, com o erro e a dica.
# compile_one(file, tdir) deve gerar a questão (n = 1) usando tdir como pasta temporária.
diagnose_questions <- function(files, compile_one, lang_br = TRUE, progress = NULL){
 out <- list()
 for(i in seq_along(files)){
  if(!is.null(progress)) progress(i, length(files))
  td <- tempfile("edm_diag"); dir.create(td)
  err <- tryCatch({ suppressWarnings(capture.output(compile_one(files[i], td))); NULL },
   error = function(e) conditionMessage(e))
  if(!is.null(err)){
   detail <- latex_log_error(td)
   msg <- if(!is.null(detail)) detail else clean_error(err)
   out[[length(out) + 1]] <- list(file = files[i], error = msg, hint = error_hint(c(err, msg), lang_br))
  }
  unlink(td, recursive = TRUE)
 }
 out
}

# Conteúdo da janela de erro
error_report_ui <- function(title, problems, overall = NULL, lang_br = TRUE, max_show = 10){
 items <- lapply(head(problems, max_show), function(p){
  div(style = "margin-bottom:12px;padding:8px 10px;border-left:4px solid #b42318;background:#fdecea",
   strong(if(lang_br) "Questão: " else "Question: "), code(p$file), br(),
   tags$pre(style = "white-space:pre-wrap;margin:6px 0;font-size:12px", paste(p$error, collapse = "\n")),
   if(!is.null(p$hint)) tagList(strong(if(lang_br) "Como resolver: " else "How to fix: "), p$hint))
 })
 tagList(
  p(strong(title)),
  if(length(problems) > 0) p(if(lang_br) paste0(length(problems), " questão(ões) com problema:") else paste0(length(problems), " question(s) with problems:")),
  items,
  if(length(problems) > max_show) p(if(lang_br) paste0("... e mais ", length(problems) - max_show, ".") else paste0("... and ", length(problems) - max_show, " more.")),
  if(length(problems) == 0 && !is.null(overall)) tagList(
   p(if(lang_br) "Cada questão compila sozinha; o erro aparece só na prova completa (cabeçalho ou combinação das questões):"
     else "Each question compiles alone; the error only appears in the full exam (header or combination of questions):"),
   tags$pre(style = "white-space:pre-wrap;font-size:12px", paste(overall, collapse = "\n")),
   { h <- error_hint(overall, lang_br); if(!is.null(h)) tagList(strong(if(lang_br) "Como resolver: " else "How to fix: "), h) })
 )
}
