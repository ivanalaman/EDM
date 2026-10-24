#++++++++++++++ Prova offline (HTML autônomo) ++++++++++++++#
# Gera um arquivo .html por versão da prova, que o aluno faz sem internet:
# questões e figuras embutidas, fórmulas em MathML, respostas salvas no navegador,
# nota na hora ao CONCLUIR e um código de verificação (texto e QR Code).
# O gabarito vai junto, ofuscado, para a nota imediata; a nota oficial deve ser
# recorrigida pelo professor com o arquivo <nome>_gabarito_<id>.json, que NÃO vai para o aluno.

offline_template_dir <- normalizePath('../../template/offline', winslash='/')

# questão discursiva: string sem resposta fixa ("nil" nos exemplos do exams, "Aberta" no gerador do EDM)
offline_is_essay <- function(m){
 identical(m$stringtype, "essay") ||
  (m$type == "string" && trimws(gsub('"', '', as.character(m$solution)[1])) %in% c("", "nil", "Aberta"))
}

# chave de correção de uma parte (ou da questão inteira, se não for cloze)
offline_key <- function(type, solution, tol){
 switch(type,
  schoice = list(t = "s", c = which(as.logical(solution))[1] - 1L),
  mchoice = list(t = "m", c = as.list(as.logical(solution))),
  num     = list(t = "n", c = as.numeric(solution)[1], tol = if(length(tol) == 0 || is.na(tol)) 0 else as.numeric(tol)),
  string  = list(t = "t", c = as.character(solution)[1]),
  stop("tipo de questão não suportado na prova offline: ", type))
}

offline_question <- function(q){
 m <- q$metainfo
 html <- enc2utf8(paste(q$question, collapse = "\n"))
 items <- enc2utf8(as.character(q$questionlist))
 points <- if(is.null(m$points) || all(is.na(m$points))) 1 else sum(m$points, na.rm = TRUE)

 if(m$type %in% c("schoice", "mchoice")){
  return(list(public = list(type = m$type, html = html, items = as.list(items), points = points),
   key = offline_key(m$type, m$solution)))
 }
 if(m$type == "string" && offline_is_essay(m)){
  return(list(public = list(type = "essay", html = html, points = points), key = list(t = "e")))
 }
 if(m$type %in% c("num", "string")){
  return(list(public = list(type = m$type, html = html, points = points),
   key = offline_key(m$type, m$solution, m$tolerance)))
 }
 if(m$type == "cloze"){
  # campos ##ANSWERi## no enunciado viram lacunas; senão cada parte usa itens da answerlist
  tags <- gregexpr("##ANSWER[0-9]+##", html)[[1]]
  has_tags <- tags[1] > 0
  html <- gsub("##ANSWER[0-9]+##", '<span class="edm-blank"></span>', html)
  pos <- 0
  parts <- keys <- list()
  for(j in seq_along(m$clozetype)){
   type <- m$clozetype[j]
   sol <- m$solution[[j]]
   if(type %in% c("schoice", "mchoice")){
    k <- length(sol)
    parts[[j]] <- list(type = type, items = as.list(items[pos + seq_len(k)]))
    pos <- pos + k
   } else {
    parts[[j]] <- list(type = type, label = if(!has_tags && pos < length(items)) items[pos + 1] else NULL)
    pos <- pos + 1
   }
   keys[[j]] <- offline_key(type, sol, m$tolerance[j])
  }
  return(list(public = list(type = "cloze", html = html, parts = parts, points = points),
   key = list(t = "c", p = keys)))
 }
 stop("tipo de questão não suportado na prova offline: ", m$type)
}

# gabarito ofuscado (XOR com "id:versão" + base64); o JavaScript da prova faz o inverso
offline_obfuscate <- function(key, id, version){
 b <- charToRaw(enc2utf8(as.character(jsonlite::toJSON(key, auto_unbox = TRUE, digits = NA, null = "null"))))
 mask <- charToRaw(paste0(id, ":", version))
 x <- as.raw(bitwXor(as.integer(b), as.integer(mask[(seq_along(b) - 1L) %% length(mask) + 1L])))
 jsonlite::base64_enc(x)
}

offline_fill <- function(template, values){
 for(nm in names(values)){
  parts <- strsplit(template, paste0("{{", nm, "}}"), fixed = TRUE)[[1]]
  template <- paste(parts, collapse = values[[nm]])#paste é literal: não interpreta barras invertidas
 }
 template
}

read_utf8 <- function(file) paste(readLines(file, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
html_escape <- function(x) gsub(">", "&gt;", gsub("<", "&lt;", gsub("&", "&amp;", x, fixed = TRUE), fixed = TRUE), fixed = TRUE)

exams2offline <- function(file, n = 1, dir, name = "prova", header = list(), lang = "br", encoding = "UTF-8"){
 exm <- exams::xexams(file, n = n,
  driver = list(sweave = list(quiet = TRUE, encoding = encoding, png = TRUE, pdf = FALSE),
   read = NULL,
   transform = exams::make_exercise_transform_html(converter = "ttm", base64 = TRUE),
   write = NULL),
  dir = tempfile("edm_offline"), encoding = encoding)

 id <- paste(sample(c(0:9, letters[1:6]), 10, replace = TRUE), collapse = "")
 tpl <- read_utf8(file.path(offline_template_dir, "prova.html"))
 css <- read_utf8(file.path(offline_template_dir, "offline.css"))
 js  <- read_utf8(file.path(offline_template_dir, "offline.js"))
 qr  <- read_utf8(file.path(offline_template_dir, "qrcode.js"))
 title <- if(is.null(header$title) || !nzchar(header$title)) "Prova" else header$title

 dir.create(dir, recursive = TRUE, showWarnings = FALSE)
 files <- character(0)
 versions <- list()
 for(i in seq_along(exm)){
  qs <- unname(lapply(exm[[i]], offline_question))#sem nomes: vira lista (array) no JSON
  keys <- lapply(qs, `[[`, "key")
  exam <- c(list(id = id, version = i, title = title), header[setdiff(names(header), "title")])
  data <- list(lang = lang, exam = exam, questions = lapply(qs, `[[`, "public"), key = offline_obfuscate(keys, id, i))
  json <- as.character(jsonlite::toJSON(data, auto_unbox = TRUE, digits = NA, null = "null"))
  json <- gsub("</", "<\\/", json, fixed = TRUE)#não fechar o <script> antes da hora
  html <- offline_fill(tpl, list(LANG = if(lang == "br") "pt-BR" else "en", TITLE = html_escape(title),
   CSS = css, QRCODE = qr, JS = js, DATA = json))
  out <- file.path(dir, paste0(name, i, ".html"))
  con <- file(out, "wb"); writeBin(charToRaw(enc2utf8(html)), con); close(con)
  files <- c(files, out)
  versions[[i]] <- list(version = i,
   questions = lapply(seq_along(exm[[i]]), function(j)
    list(file = exm[[i]][[j]]$metainfo$file, points = qs[[j]]$public$points, key = keys[[j]])))
 }

 gab <- file.path(dir, paste0(name, "_gabarito_", id, ".json"))
 writeLines(as.character(jsonlite::toJSON(list(edm = "offline-1", id = id, created = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
  header = c(list(title = title), header[setdiff(names(header), "title")]), versions = versions),
  auto_unbox = TRUE, digits = NA, null = "null", pretty = TRUE)), gab, useBytes = TRUE)
 invisible(list(id = id, files = files, key_file = gab))
}

# FNV-1a de 32 bits, igual ao fnv1a() do offline.js. O texto é base64url (só ASCII).
# A multiplicação por 16777619 = 2^24 + 403 é feita em partes para ficar exata em double.
offline_fnv1a <- function(s){
 h <- 2166136261
 for(ch in utf8ToInt(s)){
  low <- h %% 256
  h <- h - low + bitwXor(as.integer(low), ch)
  h <- ((h %% 256) * 2^24 + h * 403) %% 2^32
 }
 sprintf("%04x%04x", as.integer(h %/% 65536), as.integer(h %% 65536))
}

# Lê um código de verificação "EDM1.<base64url>.<checksum>" gerado pela prova
offline_decode <- function(code){
 code <- gsub("\\s+", "", code)
 p <- strsplit(code, ".", fixed = TRUE)[[1]]
 if(length(p) != 3 || p[1] != "EDM1") stop("código inválido")
 if(offline_fnv1a(p[2]) != p[3]) stop("código corrompido (dígito verificador não confere)")
 b64 <- chartr("-_", "+/", p[2])
 b64 <- paste0(b64, strrep("=", (4 - nchar(b64) %% 4) %% 4))
 jsonlite::fromJSON(rawToChar(jsonlite::base64_dec(b64)), simplifyVector = FALSE)
}
